suppressPackageStartupMessages({
  library(readxl)
  library(dplyr)
  library(tidyr)
})

command::cmd_assign(
  .input = "data/detailedestimates2012on2021and2023las.xlsx",
  .out = "out/clean/mig_2012.csv"
)

## Read -----------------------------------------------------------------------

# Use 2023 local authority boundaries. The estimates refer to the year ending
# June 2012, with age measured at 30 June (see the workbook's User information).
# outla is the origin; inla is the destination. Values are unrounded estimates.
mig <- read_xlsx(
  path = .input,
  sheet = "2012 on 2023 LAs",
  col_types = c(rep("text", 3), rep("numeric", 111)),
  .name_repair = "check_unique"
)

# This source has single-year ages 0:108 and 111, with no 109 or 110 column.
# Preserve this coverage: do not fill gaps or turn 111 into an open age group.
age_columns <- paste0("Age_", c(0:108, 111))
stopifnot(
  identical(names(mig), c("outla", "inla", "sex", "Year", age_columns)),
  nrow(mig) > 0L,
  !anyNA(mig),
  all(nchar(mig$outla) == 9L),
  all(nchar(mig$inla) == 9L),
  all(mig$sex %in% c("F", "M")),
  all(mig$Year == 2012),
  !anyDuplicated(mig[c("outla", "inla", "sex", "Year")])
)
source_totals <- colSums(mig[age_columns])
source_rows <- nrow(mig)

## Clean ----------------------------------------------------------------------

# Standardize the 110 column labels before expanding to the long table.
ages <- agetime::age_standard(sub("^Age_", "", age_columns))
agetime::age_assert(ages, no_overlap = TRUE, no_total = TRUE, no_na = TRUE)
stopifnot(!anyDuplicated(ages))
names(mig)[match(age_columns, names(mig))] <- ages

mig <- mig |>
  rename(time = Year) |>
  mutate(time = as.integer(time),
         sex = if_else(sex == "F", "Female", "Male")) |>
  pivot_longer(all_of(ages), names_to = "age", values_to = "value") |>
  select(outla, inla, age, sex, time, value)

# Retain every source cell, including zeros, and all available flows.
# Unique source keys and age labels above imply unique keys after pivoting.
clean_totals <- mig |>
  group_by(age) |>
  summarise(value = sum(value), .groups = "drop")
stopifnot(
  nrow(mig) == source_rows * length(ages),
  all(is.finite(mig$value)),
  all(mig$value >= 0),
  isTRUE(all.equal(unname(source_totals),
                   clean_totals$value[match(ages, clean_totals$age)],
                   tolerance = 1e-12))
)

## Write ----------------------------------------------------------------------

dir.create(dirname(.out), recursive = TRUE, showWarnings = FALSE)
readr::write_csv(mig, .out)
