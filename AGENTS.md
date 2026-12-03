# Instructions for working on ukmig

This file is for AI agents and maintainers changing the project. It holds rules
and procedures. Facts about the data and the design live in the human-readable
docs, so read the relevant one before changing anything:

| Document | Contents |
| --- | --- |
| [README.md](README.md) | Overview, build commands |
| [docs/data-dictionary.md](docs/data-dictionary.md) | Tables, columns, types, keys, time and age definitions |
| [docs/design.md](docs/design.md) | Pipeline, validation, audit trail, versioning |
| [docs/extraction-handoff.md](docs/extraction-handoff.md) | Companion extraction projects and their ZIPs |
| [data/README.md](data/README.md) | Provenance of each original input |
| `src/clean_*.R` | Source-specific interpretations, in comments |

Keep each fact in one place. When a change alters a fact recorded in one of
these documents, update that document; don't copy the fact into this file.

## Scope

- The project ends at a validated, documented database. Don't add extraction,
  regional aggregation, age harmonization, or analysis-specific derived
  variables: these belong to companion extraction projects.
- Never modify files in `data/`. Add new original inputs alongside them.
- New Excel inputs go into Git LFS (`.gitattributes` already covers `*.xlsx`).
  Other new input types need an LFS rule too, unless they are small text files.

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

## Cleaning rules

- Preserve source detail: all flows, zeros, unrounded values, source age
  intervals, and geographic coverage. Standardize names, types, codes, labels,
  and missing-value conventions only.
- Validate before writing, and stop on failure. Cover expected columns and
  years, key uniqueness, recognized codes and labels, missing values, and
  reconciliation of totals where appropriate. Respect genuine differences
  between sources.
- Cleaning scripts write only their CSV. If an audit report is needed, write a
  separate script whose sole output is the report.

## Recording source interpretations

Document minor, non-controversial source interpretations and edits in comments
beside the relevant transformations in each worksheet-specific ingestion script.
Include the reason and, where available, the explanatory sheet and cell
reference. For example, the population age conversion cites Notes, cell B14,
and explains why source value 90 becomes `"90+"`. These edits do not require
separate metadata files or audit reports.

General processing decisions go in [docs/design.md](docs/design.md); source
provenance goes in [data/README.md](data/README.md); source-specific details
stay in the scripts.

## Age

Use the R package `agetime`, at the revision recorded in `renv.lock`, to
interpret and manipulate age intervals.

- Store age as a single text column of `agetime` interval labels. Do not store
  separate lower and upper age bounds.
- Preserve each source's age intervals, including its open-ended group. Don't
  pool age groups.
- During cleaning, remove spreadsheet-specific prefixes such as `Age_` and use
  `age_standard()` to standardize the labels.
- Use `age_diagnose()` or `age_assert()` for checks appropriate to each source.
- Do not use the superseded `age_to_one()` function.
- Read each workbook's explanatory notes as well as its data labels before
  interpreting ages. Don't infer an open interval from the largest age present.
  Where the notes say the top age is open, as in the population workbook, use
  `age_set_open_right()`: `age_standard()` alone would leave `"90"` as a
  single-year interval.
- Record age reference points (for example, age at 30 June) in the script,
  because the labels alone do not convey them.

The current sources' age coverage is described in
[docs/data-dictionary.md](docs/data-dictionary.md#age).

## Database builder

- `src/build_ukmig.R` is the only script that touches the database. It reads
  cleaned CSVs only, never Excel.
- Rebuild from the cleaned inputs; don't add incremental inserts or updates.
- Keep the build-to-temporary-file-then-replace pattern, so a failed build
  leaves the previous database intact.
- Close database clients before rebuilding; do not replace a database with an
  outstanding WAL.
- Column types are explicit; see [docs/data-dictionary.md](docs/data-dictionary.md).

## Dependencies

- The project uses `renv`. After an intentional dependency change, run
  `renv::snapshot()` and commit the updated `renv.lock`.
- `agetime` is pinned to a GitHub commit. To use a newer `agetime`, install
  that commit and snapshot.
- `dbplyr` is excluded in `renv/settings.json` (`ignored.packages`): database queries use DBI directly, and
  dplyr is used only for in-memory data. Keep it that way.
- Keep the project library and `out/` out of Git.

## Adding a year of migration data

1. Add the workbook to `data/` (through Git LFS). Read its `User information`
   sheet for the reference period, geography, coverage, revisions, and age
   coverage.
2. Copy the most recent `src/clean_mig_YYYY.R` to the new year. Update the
   filename, sheet name, column types, expected age columns, year checks, and
   the comments recording source interpretations.
3. Add a Makefile rule for `out/clean/mig_YYYY.csv`, add it to the `csv`
   target, and add it to the prerequisites of `out/ukmig.duckdb`.
4. Add the CSV to `command::cmd_assign()` and `migration_files` in
   `src/build_ukmig.R`, and update any checks on years.
5. Update the year table and coverage notes in [data/README.md](data/README.md),
   and year ranges in [docs/data-dictionary.md](docs/data-dictionary.md) and
   [README.md](README.md).
6. Run `make` and confirm the build succeeds.

If a workbook revises an earlier year, treat it as a replacement input for that
year: add the new file, point the year's script at it, and record the revision
date and source in `data/README.md` and the script.

## Adding a new source

Follow the same pattern: one cleaning script per source table, one CSV, an
explicit Makefile rule, a new table in the builder with explicit types and
validation, and a new section in each of [data/README.md](data/README.md)
(following its "Maintaining this record" section) and
[docs/data-dictionary.md](docs/data-dictionary.md).
