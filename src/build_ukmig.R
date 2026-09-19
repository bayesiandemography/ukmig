suppressPackageStartupMessages({
  library(DBI)
  library(duckdb)
})

command::cmd_assign(
  .mig2012 = "out/clean/mig_2012.csv",
  .mig2013 = "out/clean/mig_2013.csv",
  .mig2014 = "out/clean/mig_2014.csv",
  .mig2015 = "out/clean/mig_2015.csv",
  .mig2016 = "out/clean/mig_2016.csv",
  .mig2017 = "out/clean/mig_2017.csv",
  .mig2018 = "out/clean/mig_2018.csv",
  .mig2019 = "out/clean/mig_2019.csv",
  .mig2020 = "out/clean/mig_2020.csv",
  .mig2021 = "out/clean/mig_2021.csv",
  .mig2022 = "out/clean/mig_2022.csv",
  .mig2023 = "out/clean/mig_2023.csv",
  .mig2024 = "out/clean/mig_2024.csv",
  .mye = "out/clean/mye.csv",
  .lookup = "out/clean/region_lookup.csv",
  .births = "out/clean/births.csv",
  .out = "out/ukmig.duckdb"
)

migration_files <- c(.mig2012, .mig2013, .mig2014, .mig2015, .mig2016,
                     .mig2017, .mig2018, .mig2019, .mig2020, .mig2021,
                     .mig2022, .mig2023, .mig2024)
stopifnot(all(file.exists(c(migration_files, .mye, .lookup, .births))))
if (file.exists(paste0(.out, ".wal"))) {
  stop("Close and checkpoint the existing database before replacing it: ", .out)
}

## Build in a temporary file ---------------------------------------------------

# Keep the temporary file on the same filesystem for the final rename.
dir.create(dirname(.out), recursive = TRUE, showWarnings = FALSE)
temporary <- tempfile(".ukmig-", tmpdir = dirname(.out), fileext = ".duckdb")
con <- NULL
validated <- FALSE
tryCatch({
  con <- dbConnect(duckdb(), dbdir = temporary,
                   config = list(memory_limit = "2GB", threads = "2"))

  dbExecute(con, "CREATE TABLE mig (
    outla VARCHAR NOT NULL, inla VARCHAR NOT NULL, age VARCHAR NOT NULL,
    sex VARCHAR NOT NULL CHECK (sex IN ('Female', 'Male')),
    time INTEGER NOT NULL,
    value DOUBLE NOT NULL CHECK (isfinite(value) AND value >= 0)
  )")
  dbExecute(con, "CREATE TABLE mye (
    ladcode23 VARCHAR NOT NULL, laname23 VARCHAR NOT NULL,
    country VARCHAR NOT NULL CHECK (country IN ('E', 'W')),
    age VARCHAR NOT NULL,
    sex VARCHAR NOT NULL CHECK (sex IN ('Female', 'Male')),
    time INTEGER NOT NULL,
    value DOUBLE NOT NULL CHECK (isfinite(value) AND value >= 0),
    PRIMARY KEY (ladcode23, age, sex, time)
  )")
  dbExecute(con, "CREATE TABLE births (
    ladcode23 VARCHAR NOT NULL, laname23 VARCHAR NOT NULL,
    country VARCHAR NOT NULL CHECK (country IN ('E', 'W')),
    sex VARCHAR NOT NULL CHECK (sex IN ('Female', 'Male')),
    time INTEGER NOT NULL,
    value DOUBLE NOT NULL CHECK (isfinite(value) AND value >= 0),
    PRIMARY KEY (ladcode23, sex, time)
  )")
  dbExecute(con, "CREATE TABLE region_lookup (
    lad23cd VARCHAR PRIMARY KEY, lad23nm VARCHAR NOT NULL,
    rgn23cd VARCHAR NOT NULL, region VARCHAR NOT NULL
  )")

  ## Migration ----------------------------------------------------------------

  # Load one year at a time. The input view has explicit types and is temporary;
  # only the four source tables are stored in the finished database.
  for (i in seq_along(migration_files)) {
    year <- 2011L + i
    path <- migration_files[i]
    header <- readr::read_csv(path, n_max = 0, col_types = "ccccid")
    stopifnot(identical(names(header), c("outla", "inla", "age", "sex", "time", "value")))
    dbExecute(con, sprintf("CREATE OR REPLACE TEMP VIEW input_mig AS
      SELECT * FROM read_csv(%s, header = true, auto_detect = false,
        nullstr = 'NA', columns = {
          'outla':'VARCHAR', 'inla':'VARCHAR', 'age':'VARCHAR',
          'sex':'VARCHAR', 'time':'INTEGER', 'value':'DOUBLE'})",
      dbQuoteString(con, path)))

    source_totals <- dbGetQuery(con, "SELECT time, age, sex, COUNT(*) AS n,
      SUM(value) AS value FROM input_mig GROUP BY time, age, sex
      ORDER BY time, age, sex")
    stopifnot(nrow(source_totals) > 0L, !anyNA(source_totals),
              all(source_totals$time == year))
    dbExecute(con, "INSERT INTO mig SELECT * FROM input_mig")
    loaded_totals <- dbGetQuery(con, "SELECT time, age, sex, COUNT(*) AS n,
      SUM(value) AS value FROM mig WHERE time = ? GROUP BY time, age, sex
      ORDER BY time, age, sex", params = list(year))
    stopifnot(identical(source_totals[1:4], loaded_totals[1:4]),
              isTRUE(all.equal(source_totals$value, loaded_totals$value,
                               tolerance = 1e-10)))

    # Count distinct ages within each flow to detect duplicate full keys without
    # constructing a permanent index over hundreds of millions of records.
    duplicates <- dbGetQuery(con, "SELECT outla, inla, sex, time FROM mig
      WHERE time = ? GROUP BY outla, inla, sex, time
      HAVING COUNT(*) <> COUNT(DISTINCT age) LIMIT 1", params = list(year))
    stopifnot(nrow(duplicates) == 0L)
    message("Validated migration ", year, ": ", sum(loaded_totals$n), " rows")
  }

  ## Population and lookup ----------------------------------------------------

  # These smaller CSVs fit comfortably in R. Append into the explicit schemas
  # above, then compare every stored value with its source value.
  population <- readr::read_csv(.mye, col_types = "cccccid")
  readr::stop_for_problems(population)
  stopifnot(identical(names(population),
                     c("ladcode23", "laname23", "country", "age", "sex", "time", "value")),
            nrow(population) > 0L, !anyNA(population),
            setequal(population$time, 2011:2024))
  population <- population[order(population$ladcode23, population$age,
                                 population$sex, population$time, method = "radix"), ]
  dbAppendTable(con, "mye", population)
  loaded <- dbGetQuery(con, "SELECT * FROM mye ORDER BY ladcode23, age, sex, time")
  stopifnot(identical(as.list(population), as.list(loaded)))
  message("Validated population: ", nrow(loaded), " rows")
  rm(population, loaded)

  lookup <- readr::read_csv(.lookup, col_types = "cccc")
  readr::stop_for_problems(lookup)
  stopifnot(identical(names(lookup), c("lad23cd", "lad23nm", "rgn23cd", "region")),
            nrow(lookup) > 0L, !anyNA(lookup))
  lookup <- lookup[order(lookup$lad23cd, method = "radix"), ]
  dbAppendTable(con, "region_lookup", lookup)
  loaded <- dbGetQuery(con, "SELECT * FROM region_lookup ORDER BY lad23cd")
  stopifnot(identical(as.list(lookup), as.list(loaded)))
  message("Validated region lookup: ", nrow(loaded), " rows")

  ## Births -------------------------------------------------------------------

  births <- readr::read_csv(.births, col_types = "ccccid")
  readr::stop_for_problems(births)
  stopifnot(identical(names(births),
                     c("ladcode23", "laname23", "country", "sex", "time", "value")),
            nrow(births) == 318L * 2L * 13L, !anyNA(births),
            setequal(births$time, 2012:2024))
  births <- births[order(births$ladcode23, births$sex, births$time, method = "radix"), ]
  dbAppendTable(con, "births", births)
  loaded <- dbGetQuery(con, "SELECT * FROM births ORDER BY ladcode23, sex, time")
  stopifnot(identical(as.list(births), as.list(loaded)))
  # Births and endpoint population must agree on LA, sex, year and geography.
  unmatched_births <- dbGetQuery(con, "SELECT b.ladcode23 FROM births AS b
    ANTI JOIN mye AS p ON b.ladcode23 = p.ladcode23 AND b.sex = p.sex
      AND b.time = p.time AND p.age = '0'
      AND b.laname23 = p.laname23 AND b.country = p.country")
  stopifnot(nrow(unmatched_births) == 0L)
  message("Validated births: ", nrow(loaded), " rows")
  rm(births, loaded)

  ## Geography coverage -------------------------------------------------------

  # This is an England-only lookup. Retain Welsh and other UK codes in the data
  # without requiring them to match a region. Every English code must match.
  unmatched <- dbGetQuery(con, "WITH english_codes AS (
      SELECT DISTINCT outla AS code FROM mig WHERE starts_with(outla, 'E')
      UNION SELECT DISTINCT inla FROM mig WHERE starts_with(inla, 'E')
      UNION SELECT DISTINCT ladcode23 FROM mye WHERE starts_with(ladcode23, 'E')
      UNION SELECT DISTINCT ladcode23 FROM births WHERE starts_with(ladcode23, 'E')
    )
    SELECT code FROM english_codes
    ANTI JOIN region_lookup ON code = lad23cd ORDER BY code")
  if (nrow(unmatched) > 0L) {
    stop("English LA codes missing from region lookup: ",
         paste(unmatched$code, collapse = ", "))
  }
  dbExecute(con, "CHECKPOINT")
  validated <- TRUE
}, finally = {
  if (!is.null(con) && dbIsValid(con)) {
    dbDisconnect(con, shutdown = TRUE)
  }
  # On failure, remove only this build's temporary files, preserving .out.
  if (!validated) {
    unlink(c(temporary, paste0(temporary, ".wal")))
    unlink(paste0(temporary, ".tmp"), recursive = TRUE)
  }
})

## Publish --------------------------------------------------------------------

# Recheck for a WAL in case a client opened the old database during the build.
if (file.exists(paste0(.out, ".wal"))) {
  stop("Existing database has a WAL; validated replacement retained at ", temporary)
}
if (!file.rename(temporary, .out)) {
  stop("Could not replace ", .out, "; validated database retained at ", temporary)
}
message("Created ", .out)
