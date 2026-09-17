# ukmig

This project will build a DuckDB database, `ukmig`, containing cleaned versions
of the input data for reuse across multiple projects. An England-regions dataset
will be one downstream use of the database.

This document records the agreed processing design. Standalone cleaning scripts
now cover migration for 2012–2024, population estimates from MYEB1, and the
England region lookup. Database
construction and the regional dataset still use the old pipeline.

## Build the cleaned CSVs

From the project root, run:

```sh
make csv
```

This builds `out/clean/mig_2012.csv` through `out/clean/mig_2024.csv`,
`out/clean/mye.csv`, and `out/clean/region_lookup.csv`.
Each output has its own standalone script and explicit
Makefile rule. The default sequential build limits peak memory use. The scripts
require `readxl`, `dplyr`, `tidyr`, `readr`, `command`, and an installed `agetime`
providing `age_standard()`, `age_assert()`, and `age_set_open_right()`.

To build an individual output, use its path as the target, for example:

```sh
make out/clean/mig_2024.csv
make out/clean/mye.csv
make out/clean/region_lookup.csv
```

Migration scripts retain the source age coverage, including gaps in older years
and `100+` in 2022–2024. Each script documents its own interpretation. The 2022
and 2023 workbooks contain revised estimates published on 30 July 2025.

`src/clean_mye.R` reads only MYEB1; MYEB2 and MYEB3 are deliberately deferred.
Its output columns are `ladcode23`, `laname23`, `country`, `age`, `sex`, `time`,
and `value`. It retains England and Wales, years 2011–2024, and ages `0`–`89`
and `90+`. Geography codes, names, country, age, and sex are text; `time` is an
integer year and `value` is numeric. The conversion of source age 90 to `90+`
is documented beside the transformation. Totals are reconciled for each year.

`src/clean_region_lookup.R` reads the December 2023 England lookup CSV and
produces `lad23cd`, `lad23nm`, `rgn23cd`, and `region`, all as text. It preserves
all 296 local authorities and their assignments to nine regions. Validation
checks unique LA codes, complete fields, and a one-to-one correspondence between
region codes and names. Source-specific edits are documented in the script.

CSV ingestion into DuckDB remains to implement. The default `make` target still
invokes the old database pipeline; use `make csv` for the new cleaning steps.

## Build the 2012 migration CSV

From the project root, run:

```sh
make out/clean/mig_2012.csv
```

This runs `src/clean_mig_2012.R`, using `readxl`, `dplyr`, `tidyr`, `readr`,
`command`, and an installed version of `agetime` providing `age_standard()` and
`age_assert()`. The script also accepts positional input and output paths through
`command::cmd_assign()`.

The CSV has columns `outla`, `inla`, `age`, `sex`, `time`, and `value`. Geography
codes and age labels are text; `time` is an integer year and `value` is a numeric,
unrounded migration estimate. When reading the CSV, specify these types explicitly
so single-year age labels remain text.

The source is the `2012 on 2023 LAs` sheet of
`data/detailedestimates2012on2021and2023las.xlsx`. It uses 2023 local authority
boundaries. As described in the workbook's User information sheet, the period
ends in June 2012 and ages are measured at 30 June. `outla` identifies the origin
and `inla` the destination. The source covers internal migration involving England
or Wales, including cross-border flows with Scotland and Northern Ireland;
it excludes international moves, within-LA moves, and moves solely within
Scotland and/or Northern Ireland.

The script retains all source flows and zeros. It preserves ages 0–108 and 111;
the missing 109 and 110 columns are not filled, and 111 is not reinterpreted as
an open-ended age group. It checks the source structure and keys, age labels,
values, row count, and totals by age before writing its sole output.

The default `make` target still runs the old database pipeline during this
transition. Use the explicit CSV target above for the new processing step.

## Build the 2013 migration CSV

```sh
make out/clean/mig_2013.csv
```

This runs `src/clean_mig_2013.R`, producing the same columns as the 2012 CSV
with the same package requirements and command-line interface. It reads the
`2013 on 2023 LAs` sheet of
`data/detailedestimates2013on2021and2023las.xlsx`, preserving single-year ages
0–108, all source flows, zeros, and unrounded estimates. Source interpretation
and validation are recorded in the script.

## Priorities

- Extensibility: adding a source should not require changing a general ingestion
  framework.
- Simplicity: source-specific processing should be explicit and easy to follow.
- An audit trail: it should be possible to trace database contents back to the
  original files and the transformations applied to them.

Some repetition is acceptable when it improves readability. Disk usage is not
a major constraint.

## Processing pipeline

```text
Original workbooks and lookup files in data/
    -> Source-specific cleaning scripts
    -> Clean intermediate CSV files
    -> One database-building script
    -> out/ukmig.duckdb
    -> Project-specific processing
    -> England-regions dataset (and other future datasets)
```

The intermediate CSVs are cleaned source tables, rather than worksheet dumps or
data already tailored to the England-regions analysis. They allow the database
to be rebuilt without rereading Excel.

Original input files remain unchanged. Cleaning standardizes names, types,
codes, labels, and missing-value conventions while preserving source detail.
Geographic filtering, analytical exclusions, and aggregation belong in the
downstream dataset builds. Source coverage, geography vintage, and reference
periods should be documented explicitly.

## Script conventions

Each processing script is standalone, creates one output, and declares its
inputs, options, and output through `command::cmd_assign()`. Scripts communicate
through files. Do not use `source()`.

Start with one cleaning script per workbook, producing one cleaned CSV, plus
a cleaning script for the geography lookup. Each workbook script explicitly
specifies its filename, sheet, column types, skipped rows, transformations, and
validation checks. Differences between years remain visible in their scripts.

Do not introduce a general Excel ingestion function or a manifest-driven
framework at this stage. Repeated, readable transformations are acceptable.
No project-level helper functions are needed initially.

If a shared processing step becomes necessary, implement it as a standalone
script with its own single file output. Introduce such steps only when they
justify the additional pipeline complexity. Package functions, including those
from `agetime`, can be called directly.

Makefile rules will explicitly connect each output to its input files, script,
and any configuration affecting its contents. Each cleaned CSV should be
independently rebuildable.

## Age representation

Use the R package `agetime`, developed in the sibling directory `../agetime`,
to interpret and manipulate age intervals.

- Store age as a single text column using `agetime` interval labels, such as
  `"0"`, `"5-9"`, and `"100+"`.
- Do not store separate lower and upper age bounds.
- Preserve each source's age intervals, including its open-ended group.
- During cleaning, remove spreadsheet-specific prefixes such as `Age_` and use
  `age_standard()` to standardize the labels without pooling age groups.
- Use `age_diagnose()` or `age_assert()` for checks appropriate to each source.
- Do not use the superseded `age_to_one()` function.

Read each workbook's explanatory notes as well as its data labels before
interpreting ages. A numeric label alone does not always describe the interval:

- Migration workbooks for 2012–2021 contain single-year age columns, with no
  groups labelled or documented as open-ended. Preserve the supplied ages;
  do not infer an open interval from the largest age present.
- Migration workbooks for 2022–2024 explicitly contain `Age_100+`. Preserve this
  interval as `"100+"` in the cleaned data.
- The population workbook `myebtablesenglandwales20112024.xlsx` uses numeric
  age 90 to mean ages 90 and above, as stated in its Notes sheet, cell B14.
  Use `age_set_open_right()` to represent this group as `"90+"`. This interprets
  the source interval correctly; it does not harmonize or pool source groups.
  `age_standard()` alone would leave `"90"` as a single-year interval.

Age reference points also matter: migration age is measured at 30 June rather
than at the move, and population age is measured at the mid-year reference point.
Record these definitions in the relevant ingestion scripts because the CSV
labels alone do not convey them.

Age harmonization belongs to each downstream project. For example, the
England-regions build can use `age_coarsen_to()` to map source labels to a chosen
target classification, then sum values within the resulting groups. Source
intervals must fit wholly inside their target intervals. The database build has
no common age-cutoff setting.

## Database construction

One script will create and populate `out/ukmig.duckdb` from the cleaned CSVs.
Workbook-cleaning scripts will have no database responsibilities.

The database builder will define column types explicitly, including text types
for geography codes and age labels, and validate the loaded tables. The initial
tables will cover migration, population estimates, and the regional lookup.

The planned approach is to rebuild the database from the cleaned inputs rather
than maintain incremental inserts and updates. Build and validate a temporary
database, close it, and replace the previous successful database only after the
build succeeds.

## Validation and audit trail

Validation runs before a script writes its output and stops processing on
failure. Checks should cover expected columns and years, key uniqueness,
recognized codes and labels, missing values, and reconciliation of totals where
appropriate. Checks must respect genuine differences between sources.

The basic audit trail consists of unchanged original inputs, version-controlled
source-specific scripts, explicit Makefile dependencies, and inspectable cleaned
CSVs. Source-specific exclusions or corrections must be visible in the code.

Document minor, non-controversial source interpretations and edits in comments
beside the relevant transformations in each worksheet-specific ingestion script.
Include the reason and, where available, the explanatory sheet and cell reference.
For example, the population age conversion should cite Notes, cell B14, and
explain why source value 90 becomes `"90+"`. These edits do not require separate
metadata files or audit reports. Keep general processing decisions in this
README; source-specific details belong in the ingestion scripts.

If persistent audit reports are needed, separate scripts will create them as
their sole outputs; cleaning scripts will not also write reports. Useful report
contents include source filenames and sheets, input checksums, code and package
versions (including `agetime`), row counts, age labels, and total reconciliations.

## England-regions dataset

The England-regions dataset is one application of `ukmig`, not the definition of
the database's scope. Its build will own:

- Selection of the relevant geography and mapping local authorities to regions.
- Decisions about including within-region flows and flows across England's
  boundary.
- Harmonization of age groups across migration and population data.
- Alignment of reference periods and joins between migration and population.
- Regional aggregation and validation of the final dataset.

The precise output structure, flow coverage, target age classification, and
time alignment remain to be settled. These choices must not restrict the source
detail retained for other projects.
