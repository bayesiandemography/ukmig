suppressPackageStartupMessages({
  library(dplyr)
})

command::cmd_assign(
  .input = "data/Local_Authority_District_to_Region_(December_2023)_Lookup_in_England.csv",
  .out = "out/clean/region_lookup.csv"
)

## Read -----------------------------------------------------------------------

# December 2023 lookup for England only: one region per local authority.
# Read geography codes as text and use the source header (including its BOM).
lookup <- readr::read_csv(.input, col_types = "cccci",
                          name_repair = "check_unique")
readr::stop_for_problems(lookup)
stopifnot(
  identical(names(lookup), c("LAD23CD", "LAD23NM", "RGN23CD", "RGN23NM", "ObjectId")),
  nrow(lookup) == 296L,
  !anyNA(lookup),
  !anyDuplicated(lookup$LAD23CD),
  all(grepl("^E[0-9]{8}$", lookup$LAD23CD)),
  all(nzchar(trimws(lookup$LAD23NM))),
  all(nzchar(trimws(lookup$RGN23NM))),
  setequal(lookup$RGN23CD, sprintf("E120000%02d", 1:9))
)

# Region codes and names must correspond one-to-one.
regions <- distinct(lookup, RGN23CD, RGN23NM)
stopifnot(nrow(regions) == 9L,
          !anyDuplicated(regions$RGN23CD),
          !anyDuplicated(regions$RGN23NM))

## Clean ----------------------------------------------------------------------

# Retain LA names and region codes for reuse, as well as the two fields used
# by the existing regional query (lad23cd and region). ObjectId is the source
# row identifier, not a geography code; omit it from the cleaned lookup.
lookup <- lookup |>
  transmute(lad23cd = LAD23CD,
            lad23nm = LAD23NM,
            rgn23cd = RGN23CD,
            region = RGN23NM)

## Write ----------------------------------------------------------------------

dir.create(dirname(.out), recursive = TRUE, showWarnings = FALSE)
readr::write_csv(lookup, .out)
