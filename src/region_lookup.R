
suppressPackageStartupMessages({
  library(duckdb)
  library(readr)
  library(command)
})

cmd_assign(.lookup = "data/Local_Authority_District_to_Region_(December_2023)_Lookup_in_England.csv",
           .mig = "out/mig.duckdb")

region_lookup <- read_csv(.lookup,
                          skip = 1,
                          col_types = "c--c-",
                          col_names = c("lad23cd", "region"))

drv <- duckdb()
con <- dbConnect(drv, dbdir = .mig)

dbWriteTable(con, "region_lookup", region_lookup, overwrite = TRUE)
dbDisconnect(con)
                   



