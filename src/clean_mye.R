suppressPackageStartupMessages({
  library(readxl)
  library(dplyr)
  library(tidyr)
})

command::cmd_assign(
  .input = "data/myebtablesenglandwales20112024.xlsx",
  .out = "out/clean/mye.csv"
)

## Read -----------------------------------------------------------------------

# MYEB1 contains population estimates for England and Wales on 2023 LA
# boundaries. MYEB2 and MYEB3 (components of change) are outside this step's scope.
# The Notes sheet defines population_20xx as the estimate at 30 June of that year.
mye <- read_xlsx(
  path = .input,
  sheet = "MYEB1",
  skip = 1,
  col_types = c(rep("text", 4), rep("numeric", 15)),
  .name_repair = "check_unique"
)

population_columns <- paste0("population_", 2011:2024)
stopifnot(
  identical(names(mye), c("ladcode23", "laname23", "country", "sex", "age",
                          population_columns)),
  nrow(mye) > 0L,
  !anyNA(mye),
  all(nchar(mye$ladcode23) == 9L),
  all(nzchar(mye$laname23)),
  all(mye$country %in% c("E", "W")),
  all(substr(mye$ladcode23, 1, 1) == mye$country),
  all(mye$sex %in% c("f", "m")),
  setequal(mye$age, 0:90),
  !anyDuplicated(mye[c("ladcode23", "sex", "age")])
)
source_totals <- colSums(mye[population_columns])
source_rows <- nrow(mye)

## Clean ----------------------------------------------------------------------

# Notes, cell B14: source value 90 means ages 90 and above, not age 90 alone.
# Make this meaning explicit without pooling any source age groups.
# Ages refer to the mid-year reference point, as do the population estimates.
mye <- mye |>
  mutate(age = agetime::age_standard(as.character(age)),
         age = as.character(agetime::age_set_open_right(age, at = 90)),
         sex = if_else(sex == "f", "Female", "Male")) |>
  pivot_longer(all_of(population_columns), names_to = "time",
               names_prefix = "population_", values_to = "value") |>
  mutate(time = as.integer(time)) |>
  select(ladcode23, laname23, country, age, sex, time, value)

# Keep country codes and LA names as source information for future projects.
agetime::age_assert(unique(mye$age), no_overlap = TRUE, no_gap = TRUE,
                    no_total = TRUE, no_na = TRUE, has_open_right = TRUE)
clean_totals <- mye |>
  group_by(time) |>
  summarise(value = sum(value), .groups = "drop")
stopifnot(
  nrow(mye) == source_rows * length(population_columns),
  setequal(mye$age, c(as.character(0:89), "90+")),
  all(is.finite(mye$value)),
  all(mye$value >= 0),
  isTRUE(all.equal(unname(source_totals),
                   clean_totals$value[match(2011:2024, clean_totals$time)],
                   tolerance = 1e-12))
)

## Write ----------------------------------------------------------------------

dir.create(dirname(.out), recursive = TRUE, showWarnings = FALSE)
readr::write_csv(mye, .out)
