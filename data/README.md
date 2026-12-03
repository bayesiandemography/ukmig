# Source data

This folder holds the original inputs to `ukmig`. Keep these files unchanged;
cleaned data are written to `out/clean/`. This catalogue describes the local
files, using the source interpretations recorded in the cleaning scripts and
the publisher pages linked below. Metadata compiled on 19 September 2026.

Original download dates and exact download URLs were not recorded. The links
below identify publisher collections, not verified downloads of these exact
local copies. Publisher pages may now offer newer or revised data.

## Internal migration, 2012–2024

- **Publisher:** Office for National Statistics (ONS).
- **Source collection:** [Internal migration in England and Wales](https://www.ons.gov.uk/peoplepopulationandcommunity/populationandmigration/populationestimates/datasets/internalmigrationinenglandandwales).
- **Measure:** unrounded estimates of internal migration moves, by origin local
  authority (`outla`), destination local authority (`inla`), age and sex.
- **Reference period:** year ending June of the stated year; age at 30 June.
- **Coverage:** moves involving England or Wales, including flows to and from
  Scotland and Northern Ireland. Excludes international moves, within-local-
  authority moves, and moves solely within Scotland and/or Northern Ireland.
- **Geography used here:** 2023 local authority boundaries. The 2012–2021
  workbooks also provide 2021-boundary sheets; those are not used in this build.
- **Source notes:** the workbooks' `User information` sheets; interpretations
  are documented in `src/clean_mig_YYYY.R`.

| Year | Local filename | Worksheet used |
| --- | --- | --- |
| 2012 | `detailedestimates2012on2021and2023las.xlsx` | `2012 on 2023 LAs` |
| 2013 | `detailedestimates2013on2021and2023las.xlsx` | `2013 on 2023 LAs` |
| 2014 | `detailedestimates2014on2021and2023las.xlsx` | `2014 on 2023 LAs` |
| 2015 | `detailedestimates2015on2021and2023las.xlsx` | `2015 on 2023 LAs` |
| 2016 | `detailedestimates2016on2021and2023las.xlsx` | `2016 on 2023 LAs` |
| 2017 | `detailedestimates2017on2021and2023las.xlsx` | `2017 on 2023 LAs` |
| 2018 | `detailedestimates2018on2021and2023las.xlsx` | `2018 on 2023 LAs` |
| 2019 | `detailedestimates2019on2021and2023las.xlsx` | `2019 on 2023 LAs` |
| 2020 | `detailedestimates2020on2021and2023las.xlsx` | `2020 on 2023 LAs` |
| 2021 | `detailedestimates2021on2021and2023las.xlsx` | `2021 on 2023 LAs` |
| 2022 | `detailedestimates2022on2023las.xlsx` | `IM2022 on 2023 LAs` |
| 2023 | `detailedestimates2023on2023las.xlsx` | `IM2023 on 2023 LAs` |
| 2024 | `detailedestimates2024on2023las.xlsx` | `IM2024 on 2023 LAs` |

The 2022 and 2023 local files contain revised estimates published on 30 July
2025, as recorded in their cleaning scripts with reference to `User information`,
section 7. Release dates for the other local migration files are not recorded
here and should not be inferred from the current collection page.

Age coverage varies across 2012–2021: the supplied single-year ages and any gaps
are retained, with no inferred open-ended group. The 2022–2024 files explicitly
use ages 0–99 and `100+`. Cleaning retains all supplied flows and zero values.
Each workbook produces `out/clean/mig_YYYY.csv`, loaded into table `mig`.

## Mid-year population estimates, 2011–2024

- **Publisher:** Office for National Statistics (ONS).
- **Source collection:** [Estimates of the population for England and Wales](https://www.ons.gov.uk/peoplepopulationandcommunity/populationandmigration/populationestimates/datasets/estimatesofthepopulationforenglandandwales).
- **Edition listed on that page:** `Mid-2011 to mid-2024 detailed time series`
  (43.8 MB). Collection and edition listing checked on 19 September 2026;
  the remote workbook has not been compared byte-for-byte with the local copy.
- **Local file:** `myebtablesenglandwales20112024.xlsx`.
- **Coverage of this file:** England and Wales, by local authority, age and sex,
  on 2023 local authority boundaries.
- **Reference period:** population at 30 June in each year, 2011–2024.
- **Units:** estimated people.
- **Worksheets used:** `MYEB1` for population and `MYEB2` for births. `MYEB3`
  supplies all-sex births totals for validation; other components are not loaded.
- **Age:** single years 0–89 and ages 90 and above. Source value `90` denotes
  `90+`, according to `Notes`, cell B14; age refers to the mid-year reference point.
- **Download linked by ONS:** [myebtablesenglandwales20112024.xlsx](https://www.ons.gov.uk/file?uri=%2Fpeoplepopulationandcommunity%2Fpopulationandmigration%2Fpopulationestimates%2Fdatasets%2Festimatesofthepopulationforenglandandwales%2Fmid2011tomid2024detailedtimeseries%2Fmyebtablesenglandwales20112024.xlsx).
  The linked filename matches the local file. Retrieval timed out during
  verification, so file contents have not been compared.
- **Local release date:** not yet established.
- **Processing:** [clean_mye.R](../src/clean_mye.R) produces
  `out/clean/mye.csv`, loaded into table `mye`.

## Births, years ending June 2012–2024

- **Publisher and edition:** ONS, *Estimates of the population for England and
  Wales*, **Mid-2011 to mid-2024 detailed time series**, linked above.
- **Local file:** `myebtablesenglandwales20112024.xlsx`, already preserved with
  Git LFS. This addition uses the existing file, not a newer website edition.
- **Worksheet and fields:** `MYEB2`, `births_2012` through `births_2024`, by
  local authority and sex. Only age-zero rows contain nonzero births.
- **Period:** the twelve months ending 30 June of the indicated year (Notes,
  cell B18), starting with July 2011–June 2012 and ending with July 2023–June 2024.
- **Coverage:** 318 local authorities in England and Wales on April 2023
  boundaries, sex of child, and mother's usual residence.
- **Units:** birth counts used in the mid-year population estimates. These
  include births of infants who subsequently die; they are not the population
  aged zero at the end of the year.
- **Method:** [ONS mid-2024 methods guide, section 3: Births](https://www.ons.gov.uk/peoplepopulationandcommunity/populationandmigration/populationestimates/methodologies/populationestimatesforenglandandwalesmid2022methodsguide#births).
  ONS uses date of birth, not registration date. For population estimation, births
  in England and Wales to nonresident mothers act as a proxy for births abroad
  to residents; their local authorities are imputed using the distribution of
  known births. Thus this is the population-estimation component rather than
  simply an unadjusted resident-mother registration tabulation.
- **Validation:** check nonzero births occur only at age zero, complete LA/sex/year
  keys, nonnegative finite counts, and every LA/year total against `MYEB3`.
- **Processing:** [clean_births.R](../src/clean_births.R) produces
  `out/clean/births.csv`, loaded into table `births`. Source age is omitted because
  all births belong to the cohort born during that period; no age harmonization
  or survival adjustment is applied.
- **Purpose:** supply an input to cohort-based infant exposure calculations in
  downstream extraction projects. Those projects choose the exposure assumptions;
  `ukmig` does not convert births into person-years.

## Local authority to region lookup

- **Publisher:** Office for National Statistics (ONS), Open Geography Portal.
- **Local file:** `Local_Authority_District_to_Region_(December_2023)_Lookup_in_England.csv`.
- **Catalogue item:** [Local Authority District to Region (April 2023) Lookup in EN](https://geoportal.statistics.gov.uk/datasets/ecc34decb1e5465b96bf055b4524edbf)
  (item `ecc34decb1e5465b96bf055b4524edbf`, feature service `LAD23_RGN23_EN_LU`).
  The portal describes it as "a lookup file between local authority districts
  and regions in England as at 1st April 2023". The item was created on
  22 November 2023 and last modified on 11 August 2025.
- **Identification:** checked on 3 December 2026. The portal has no item titled
  "December 2023": its LAD-to-region lookups for that period are April 2023 and
  December 2024. The April 2023 item's 296 rows and its fields (`LAD23CD`,
  `LAD23NM`, `RGN23CD`, `RGN23NM`, `ObjectId`) are identical to the local
  file's. The local filename's "December 2023" is therefore probably an earlier
  title for the same item, but this has not been confirmed.
- **Geography vintage:** 2023 local authority districts (`LAD23`) and regions
  (`RGN23`).
- **Coverage:** 296 English local authorities, assigned to nine regions.
- **Source columns:** `LAD23CD`, `LAD23NM`, `RGN23CD`, `RGN23NM`, `ObjectId`.
  Codes and names identify local authorities and regions; `ObjectId` is a source
  row identifier and is omitted from the cleaned output.
- **Download date:** 2 March 2026.
- **Processing:** [clean_region_lookup.R](../src/clean_region_lookup.R) produces
  `out/clean/region_lookup.csv`, loaded into table `region_lookup`.

## Licence and attribution

All the original inputs are Crown copyright and are supplied by ONS under the
[Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/)
(OGL). The OGL allows the data to be copied, published, distributed and
adapted, including commercially, provided the source is acknowledged. It does
not cover logos, and it does not allow anyone to suggest that ONS endorses
their use of the data. The data are supplied "as is", without warranty.

- **Migration and population workbooks.** Their cover and notes sheets state
  that they may be re-used under the OGL, and ask for the accreditation
  "Source: Office for National Statistics licensed under the Open Government
  Licence". The 2012 migration workbook is marked © Crown copyright 2023, and
  the 2024 workbook © Crown copyright 2025.
- **Region lookup.** The catalogue item's licence points to
  [ONS geography licences](https://www.ons.gov.uk/methodology/geography/licences),
  which require only the ONS statement for lookups (excluding UPRN and postcode
  lookups). Lookups do not need the Ordnance Survey statement that boundary
  products do.

Wherever data from `ukmig` are reproduced, including in the README of each
extraction ZIP and in the data section of reports and articles, use:

> Source: Office for National Statistics licensed under the Open Government
> Licence v.3.0.

and say that the data have been adapted (cleaned and restructured) from the
originals. Each extraction ZIP should name the ONS datasets it draws on.

## Maintaining this record

When adding or replacing a source, record its publisher, dataset title, exact
download or edition URL, download date, release/revision date, local filename,
coverage, geography vintage, and applicable licence/attribution statement, and
update the licence and attribution section above.
Keep unknown details explicit rather than using filesystem timestamps as
download dates. Keep transformation details beside the relevant cleaning code.
