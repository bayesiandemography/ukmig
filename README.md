# ukmig

This project builds, maintains, and extends a DuckDB database, `ukmig`, containing
cleaned source data for reuse across multiple analytical projects. New releases
may add years, revise earlier estimates, or introduce additional sources.

See [data/README.md](data/README.md) for source provenance, file coverage,
publisher links, and outstanding metadata for the original inputs.

The project's scope ends at a validated, documented database. Each research
project has a small companion extraction project, maintained separately from
both `ukmig` and the core research project. Only the companion accesses `ukmig`;
it supplies a versioned ZIP containing a CSV and a README to the research project.
See [the extraction handoff](docs/extraction-handoff.md) for the layout and workflow.

Standalone cleaning scripts cover migration for 2012–2024, population estimates
from MYEB1, births from MYEB2, and the England region lookup. The database builder
loads these cleaned inputs into `out/ukmig.duckdb`.

## Build the database

The project uses `renv` to record R and package versions in `renv.lock`.
From the project root, restore the recorded packages once before building:

```r
renv::restore()
```

The project `.Rprofile` activates `renv` for R sessions and `Rscript` commands.
The lockfile records R 4.6.1; `renv` installs packages, not R itself.
`agetime` is pinned to a GitHub commit, so restoring it does not require a
sibling checkout. Other dependencies, including `command`, come from CRAN.
After an intentional dependency change, run `renv::snapshot()` and commit the
updated lockfile. Keep the project library and generated database out of Git.
`renv`'s inferred `dbplyr` dependency is excluded: database queries use DBI
directly, and dplyr is used only for in-memory data.

```sh
make
```

The default target is `out/ukmig.duckdb`. `src/build_ukmig.R` declares all 16
cleaned CSV inputs and the database output through `command::cmd_assign()`;
Make tracks these files and the builder as explicit dependencies. No Excel files
are read by the database builder. Changed CSV inputs cause a full database rebuild.
The builder requires the R packages `DBI`, `duckdb`, `readr`, and `command`.

## Build the cleaned CSVs

From the project root, run:

```sh
make csv
```

This builds `out/clean/mig_2012.csv` through `out/clean/mig_2024.csv`,
`out/clean/mye.csv`, `out/clean/births.csv`, and `out/clean/region_lookup.csv`.
Each output has its own standalone script and explicit
Makefile rule. The default sequential build limits peak memory use. The scripts
require `readxl`, `dplyr`, `tidyr`, `readr`, `command`, and an installed `agetime`
providing `age_standard()`, `age_assert()`, and `age_set_open_right()`.

To build an individual output, use its path as the target, for example:

```sh
make out/clean/mig_2024.csv
make out/clean/mye.csv
make out/clean/births.csv
make out/clean/region_lookup.csv
```

Migration scripts retain the source age coverage, including gaps in older years
and `100+` in 2022–2024. Each script documents its own interpretation. The 2022
and 2023 workbooks contain revised estimates published on 30 July 2025.

`src/clean_mye.R` reads population counts from MYEB1. Births are handled
separately by `src/clean_births.R`; other components of change remain deferred.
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

Use `make csv` to run only the cleaning steps, or `make` to build the database too.

## Births and their purpose

The ONS **Mid-2011 to mid-2024 detailed time series** workbook already preserved
in `data/` provides population in MYEB1 and births in MYEB2. No new download is
required. `src/clean_births.R` produces `out/clean/births.csv`, with columns
`ladcode23`, `laname23`, `country`, `sex`, `time`, and `value`. The database loads
this into a separate `births` table, retaining England and Wales and both sexes.
It contains 8,268 rows: 318 local authorities × 2 sexes × 13 years.

`time` is the ending year: `2012` means births from 1 July 2011 to 30 June 2012.
Values are birth counts by sex of child and mother's usual residence, on the
same 2023 local authority geography used by population. Notes cell B18 defines
the period. Nonzero births occur only on source age-zero rows; the cleaner
checks the other age rows are zero before dropping them. The births table has
no age column: the source row does not describe mother's age or infant survival.
Source counts and zeros are retained without rounding. Each local-authority/year
total, summed across sexes, is reconciled against MYEB3. The builder checks the
loaded values and their geographic alignment with the age-zero population.

Births are needed because migration ages refer to the end of the period.
Exposure for a birth cohort cannot generally be calculated by averaging the
same age group's population at the two endpoints. The youngest cohort is born
during the period and has no preceding population endpoint; birth counts supply
an additional input for estimating its exposure. These are births during the
year, not counts of infants surviving to its end, and not person-years.

`ukmig` stores the source birth counts only. The companion extraction project
owns assumptions about within-year birth timing, mortality and migration and
any resulting exposure formula. Annual counts do not resolve monthly timing.
Adding this table does not update existing research ZIPs or their exposure terms.
See [source metadata](data/README.md#births-years-ending-june-20122024) for the
ONS definitions and the distinction from unadjusted registration statistics.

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

Use the explicit CSV target above to rebuild only this cleaning step.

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
```

Separate companion extraction projects read the database and create ZIP inputs
for research projects. Research projects consume those preserved ZIPs and do not
access the database. Extraction scripts are not build targets in this project.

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

Use one cleaning script per source table, producing one cleaned CSV, plus
a cleaning script for the geography lookup. A workbook may supply several source
tables, as with population and births. Each workbook-reading script explicitly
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

Use the R package `agetime`, at the revision recorded in `renv.lock`, to
interpret and manipulate age intervals.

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

One script, `src/build_ukmig.R`, creates and populates `out/ukmig.duckdb` from the
cleaned CSVs. Workbook-cleaning scripts have no database responsibilities.

The database contains four tables:

| Table | Contents | Unique key |
| --- | --- | --- |
| `mig` | Migration CSVs for 2012–2024 combined | `outla`, `inla`, `age`, `sex`, `time` |
| `mye` | MYEB1 population counts for 2011–2024 | `ladcode23`, `age`, `sex`, `time` |
| `region_lookup` | December 2023 England LA-to-region lookup | `lad23cd` |
| `births` | MYEB2 births, years ending June 2012–2024 | `ladcode23`, `sex`, `time` |

Column types are explicit: geography codes, names, country, sex, and age labels
are `VARCHAR`; years are `INTEGER`; estimates are `DOUBLE`. Source age intervals,
geographic coverage, and zero values are preserved. No regional filtering or
age harmonization occurs during loading.

The builder reconciles row counts and totals against the CSVs and checks unique
keys. Every English LA appearing in migration or population must have a region
lookup entry; Welsh and other UK codes need not appear in this England-only
lookup. Migration uniqueness is validated during the build rather than maintained
with a large primary-key index. The smaller tables have primary-key constraints.

Rebuild the database from the cleaned inputs rather than maintain incremental
inserts and updates. Build and validate a temporary database in the output
directory, close it, and replace the previous successful database only after
success. A failed build leaves the previous database intact. Close database
clients before rebuilding; do not replace a database with an outstanding WAL.
The builder limits DuckDB memory to 2 GB and uses two threads to keep resource
use bounded; these are execution settings, not data transformations.

## Versions and downstream reproducibility

Git history preserves the cleaning code, build code and source documentation.
Original Excel inputs are preserved with Git LFS; the current lookup CSV is
tracked directly by Git. New original inputs should also be preserved with Git
LFS. A commit therefore identifies the source files and code for a database build.

`out/ukmig.duckdb` is a rebuildable working resource. Whole-database snapshots
are no longer part of the workflow. Each companion extraction project creates a
named ZIP containing `data.csv` and `README.md`; the research project preserves
that ZIP with Git LFS and explicitly selects it as its input. New extracts get
new filenames; updating an analysis is an explicit research-project change.

The ZIP's README records the `ukmig` commit used to build the database, the
extraction-code commit, extraction settings, and the CSV's definitions. Build
from committed inputs and code before producing an extract; merely recording
the current commit does not establish which code built an existing database.
After changing checkouts, regenerate cleaned outputs as well as the database;
Make timestamps alone cannot establish their provenance.

This system needs no release manifests, metadata tables, checksums, row-level
versioning or schema versions. The basic database structure is assumed stable;
a radical change can become a new project. Reproducing a research analysis needs
only its supplied ZIP and analysis code. Regenerating that ZIP additionally needs
the companion project and `ukmig`.

## Validation and audit trail

Validation runs before a script writes its output and stops processing on
failure. Checks should cover expected columns and years, key uniqueness,
recognized codes and labels, missing values, and reconciliation of totals where
appropriate. Checks must respect genuine differences between sources.

The basic audit trail consists of original inputs preserved by Git/Git LFS,
version-controlled source-specific scripts and source notes, explicit Makefile
dependencies, and inspectable cleaned CSVs. Source-specific exclusions or
corrections must be visible in the code.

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

## Downstream example: England-regions dataset

The England-regions dataset will be built by a companion extraction project
outside this repository. That companion will own:

- Selection of the relevant geography and mapping local authorities to regions.
- Decisions about including within-region flows and flows across England's
  boundary.
- Harmonization of age groups across migration and population data.
- Alignment of reference periods and joins between migration and population.
- Regional aggregation and validation of the final dataset.

The precise output structure, flow coverage, target age classification, and
time alignment remain to be settled. These choices must not restrict the source
detail retained for other projects.
