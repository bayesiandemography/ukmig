suppressPackageStartupMessages({
  library(readxl)
  library(dplyr)
  library(tidyr)
})

command::cmd_assign(
  .input = "data/myebtablesenglandwales20112024.xlsx",
  .out = "out/clean/births.csv"
)

## Read -----------------------------------------------------------------------

# MYEB2, Notes B18: births_20xx counts births in the twelve months to mid-year.
# ONS methods guide, section 3: 1 July to 30 June, by sex of child and mother's
# usual residence. These are births, not surviving infants at the endpoint.
# Keep 2023 LA geography and the original England-and-Wales coverage.
years <- 2012:2024
birth_columns <- paste0("births_", years)
header <- names(read_xlsx(.input, sheet = "MYEB2", skip = 1, n_max = 0,
                          .name_repair = "check_unique"))
stopifnot(identical(header[1:5], c("ladcode23", "laname23", "country", "sex", "age")),
          identical(grep("^births_", header, value = TRUE), birth_columns))
# Read only identifiers, age and births; other components are outside this step.
types <- rep("skip", length(header))
types[1:4] <- "text"
types[header %in% c("age", birth_columns)] <- "numeric"
births <- read_xlsx(.input, sheet = "MYEB2", skip = 1, col_types = types,
                    .name_repair = "check_unique")
stopifnot(!anyNA(births), nrow(births) > 0L,
          all(grepl("^[EW][0-9]{8}$", births$ladcode23)),
          all(nzchar(trimws(births$laname23))),
          all(births$country %in% c("E", "W")),
          all(substr(births$ladcode23, 1, 1) == births$country),
          all(births$sex %in% c("f", "m")), setequal(births$age, 0:90),
          !anyDuplicated(births[c("ladcode23", "sex", "age")]))

# Only age-zero rows contain births. Check before discarding the structural
# zeros at other ages. Age is neither mother's age nor a dimension of births.
stopifnot(all(as.matrix(births[births$age != 0, birth_columns]) == 0))
births <- births |> filter(age == 0)
stopifnot(nrow(births) == 318L * 2L, n_distinct(births$ladcode23) == 318L,
          all(table(births$ladcode23) == 2L))

## Clean and reconcile --------------------------------------------------------

births <- births |>
  mutate(sex = if_else(sex == "f", "Female", "Male")) |>
  pivot_longer(all_of(birth_columns), names_to = "time",
               names_prefix = "births_", values_to = "value") |>
  mutate(time = as.integer(time)) |>
  select(ladcode23, laname23, country, sex, time, value)
stopifnot(nrow(births) == 318L * 2L * length(years),
          !anyDuplicated(births[c("ladcode23", "sex", "time")]),
          all(is.finite(births$value)), all(births$value >= 0))

# MYEB3 provides independently tabulated all-sex LA totals. Compare every LA
# and year, rather than only national totals, to catch misaligned identifiers.
header <- names(read_xlsx(.input, sheet = "MYEB3", skip = 1, n_max = 0,
                          .name_repair = "check_unique"))
stopifnot("ladcode23" %in% header,
          identical(grep("^births_", header, value = TRUE), birth_columns))
types <- rep("skip", length(header))
types[header == "ladcode23"] <- "text"
types[header %in% birth_columns] <- "numeric"
summary <- read_xlsx(.input, sheet = "MYEB3", skip = 1, col_types = types,
                     .name_repair = "check_unique") |>
  pivot_longer(all_of(birth_columns), names_to = "time",
               names_prefix = "births_", values_to = "value") |>
  mutate(time = as.integer(time)) |>
  arrange(ladcode23, time)
totals <- births |>
  group_by(ladcode23, time) |>
  summarise(value = sum(value), .groups = "drop") |>
  arrange(ladcode23, time)
stopifnot(!anyNA(summary), !anyDuplicated(summary[c("ladcode23", "time")]),
          isTRUE(all.equal(totals, summary, tolerance = 1e-12)))

## Write ----------------------------------------------------------------------

dir.create(dirname(.out), recursive = TRUE, showWarnings = FALSE)
readr::write_csv(births, .out)
