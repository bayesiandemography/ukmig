# Design

This document describes how `ukmig` is built, validated and versioned, and why.
For the contents of the database, see [data-dictionary.md](data-dictionary.md).
For the original inputs, see [data/README.md](../data/README.md).

## Scope

`ukmig` builds, maintains, and extends a DuckDB database containing cleaned
source data for reuse across multiple analytical projects. New releases may add
years, revise earlier estimates, or introduce additional sources.

The project's scope ends at a validated, documented database. Each research
project has a small companion extraction project, maintained separately from
both `ukmig` and the core research project. Only the companion accesses `ukmig`;
it supplies a versioned ZIP containing a CSV and a README to the research
project. See [extraction-handoff.md](extraction-handoff.md).

## Priorities

- **Extensibility:** adding a source should not require changing a general
  ingestion framework.
- **Simplicity:** source-specific processing should be explicit and easy to
  follow.
- **An audit trail:** it should be possible to trace database contents back to
  the original files and the transformations applied to them.

Some repetition is acceptable when it improves readability. Disk usage is not
a major constraint.

## Processing pipeline

```text
Original workbooks and lookup files in data/
    -> Source-specific cleaning scripts (src/clean_*.R)
    -> Clean intermediate CSV files (out/clean/)
    -> One database-building script (src/build_ukmig.R)
    -> out/ukmig.duckdb
```

Separate companion extraction projects read the database and create ZIP inputs
for research projects. Research projects consume those preserved ZIPs and do not
access the database. Extraction scripts are not build targets in this project.

The intermediate CSVs are cleaned source tables, not worksheet dumps or data
already tailored to a particular analysis. They allow the database to be
rebuilt without rereading Excel.

Original input files remain unchanged. Cleaning standardizes names, types,
codes, labels, and missing-value conventions while preserving source detail.
Geographic filtering, analytical exclusions, and aggregation belong in the
downstream dataset builds. Source coverage, geography vintage, and reference
periods are documented explicitly.

Each processing script is standalone, creates one output, and declares its
inputs and output through `command::cmd_assign()`. The Makefile connects each
output to its script and input files, so each cleaned CSV can be rebuilt
independently. The default sequential build limits peak memory use.

## Database construction

One script, `src/build_ukmig.R`, creates and populates `out/ukmig.duckdb` from
the cleaned CSVs. Workbook-cleaning scripts have no database responsibilities,
and the builder reads no Excel files. Changed CSV inputs cause a full rebuild.

The database is rebuilt from the cleaned inputs rather than maintained through
incremental inserts and updates. The builder builds and validates a temporary
database in the output directory, closes it, and replaces the previous
successful database only after success. A failed build leaves the previous
database intact. The builder limits DuckDB memory to 2 GB and uses two threads
to keep resource use bounded; these are execution settings, not data
transformations.

The builder reconciles row counts and totals against the CSVs and checks unique
keys. Migration uniqueness is validated during the build rather than maintained
with a large primary-key index. The smaller tables have primary-key constraints.

## Births

Births are included because migration ages refer to the end of the period.
Exposure for a birth cohort cannot generally be calculated by averaging the
same age group's population at the two endpoints. The youngest cohort is born
during the period and has no preceding population endpoint; birth counts supply
an additional input for estimating its exposure.

`ukmig` stores the source birth counts only. The companion extraction project
owns assumptions about within-year birth timing, mortality and migration, and
any resulting exposure formula. Adding the table did not update existing
research ZIPs or their exposure terms.

## Validation and audit trail

Validation runs before a script writes its output and stops processing on
failure. Checks cover expected columns and years, key uniqueness, recognized
codes and labels, missing values, and reconciliation of totals where
appropriate. Checks respect genuine differences between sources.

The audit trail consists of:

- original inputs preserved by Git and Git LFS;
- version-controlled, source-specific cleaning scripts, with source
  interpretations documented in comments beside the relevant transformations,
  citing the explanatory sheet and cell where available;
- source notes in [data/README.md](../data/README.md);
- explicit Makefile dependencies;
- inspectable cleaned CSVs.

No separate metadata files or audit reports are produced. If persistent audit
reports are needed, separate scripts will create them as their sole outputs.
Useful report contents include source filenames and sheets, input checksums,
code and package versions (including `agetime`), row counts, age labels, and
total reconciliations.

## Versions and downstream reproducibility

Git history preserves the cleaning code, build code and source documentation.
Original Excel inputs are preserved with Git LFS; the lookup CSV is tracked
directly by Git. A commit therefore identifies the source files and code for a
database build. R and package versions are recorded in `renv.lock`.

`out/ukmig.duckdb` is a rebuildable working resource, not a versioned artifact.
Each companion extraction project creates a named ZIP containing `data.csv` and
`README.md`; the research project preserves that ZIP with Git LFS and explicitly
selects it as its input. New extracts get new filenames; updating an analysis is
an explicit research-project change.

The ZIP's README records the `ukmig` commit used to build the database, the
extraction-code commit, extraction settings, and the CSV's definitions. An
extract must be built from committed inputs and code: merely recording the
current commit does not establish which code built an existing database. After
changing checkouts, cleaned outputs must be regenerated as well as the
database; Make timestamps alone cannot establish their provenance.

The system needs no release manifests, metadata tables, checksums, row-level
versioning or schema versions. The basic database structure is assumed stable;
a radical change can become a new project. Reproducing a research analysis needs
only its supplied ZIP and analysis code. Regenerating that ZIP additionally needs
the companion project and `ukmig`.
