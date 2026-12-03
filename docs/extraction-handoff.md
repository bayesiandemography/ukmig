# Companion extraction projects

Each research project has a small companion extraction project. The companion
knows about `ukmig`; the core research project starts from a supplied ZIP and
has no dependency on the database, its location, or its build tools.

```text
ukmig/                         Central repository
  data/                        Original inputs in Git/Git LFS
  src/                         Cleaning and database construction
  out/ukmig.duckdb              Rebuildable database

study-extract/                 Separate companion repository
  src/extract.R                Research-specific extraction and packaging
  Makefile                     Explicit inputs and named ZIP output
  README.md                    How to regenerate the extract
  out/study-2026-09-19.zip      Delivery artifact

study/                         Independent research repository
  data/study-2026-09-19.zip     Preserved with Git LFS
  src/                         Import and analysis code
  README.md                    How to reproduce the analysis
```

These are example names, not additional projects created by the `ukmig` build.
One companion can contain several extractions for the same research project.

## Responsibilities

`ukmig` maintains source detail and a validated database. The companion owns
geographic selection, exclusions, age harmonization, aggregation, joins and
research-specific derived variables. It opens the database read-only and checks
the resulting dataset before packaging it. The research project owns analysis
and results, with an explicit input ZIP filename rather than a "latest" alias.

The companion should follow the standalone-script convention: declare the
database path, extraction options and ZIP output through `command::cmd_assign()`.
Its Makefile belongs to the companion, not to `ukmig`. Use temporary staging
files for packaging; the delivered output is a single ZIP. Refuse to overwrite
an existing named release and publish it only after validation succeeds.

## ZIP contents

Place two files at the archive root:

- `data.csv`: UTF-8 CSV with a header row, no row-name column, and documented
  missing-value conventions. Consumers should specify column types, especially
  for geography codes and age labels.
- `README.md`: dataset title, creation date, coverage, row meaning, column names,
  types and units, unique key, age and time definitions, extraction choices,
  source attribution (as specified in
  [data/README.md](../data/README.md#licence-and-attribution)), `ukmig` build
  commit and extraction-code commit.

Record settings that affect the data. Ordinary prose is sufficient; no separate
manifest, metadata database or schema-version system is required. The archive
must be usable without access to paths or files in either producer repository.

## Producing and adopting an extract

1. Commit the relevant `ukmig` inputs, source notes and build code; ensure the
   Git LFS objects are available. Regenerate all cleaned CSVs and the database
   from that revision. For a provenance build, `make -B` forces those steps even
   when old outputs have newer timestamps. Do not modify inputs or code during
   the build or extraction.
2. Commit the companion's extraction code and settings. Supply the database
   path and its actual build commit, and produce a new, distinctly named ZIP.
3. Validate the CSV's keys, coverage, missingness and relevant totals. Check
   the ZIP opens and contains the expected CSV and README before delivery.
4. Copy the ZIP into the research repository's `data/` directory and preserve
   it with Git LFS. Commit the ZIP and the analysis input selection together.
5. Run the research workflow using the supplied ZIP alone. Import can unzip to
   temporary storage; it must not call the companion or connect to `ukmig`.

Researchers receiving the research repository must also receive its actual LFS
ZIP object. A source-code archive containing only an LFS pointer is insufficient;
provide the ZIP directly as well when distributing a project that way.

Keep existing ZIP releases unchanged. To adopt revised source data or extraction
choices, generate a new ZIP and explicitly update the research project. Research
reproduction then needs only the preserved input; regeneration of the extract
is a separate workflow requiring the two producer repositories. Restore the
central project's packages from its committed `renv.lock` when rebuilding it.
Companion and research projects manage their own dependencies independently.

## Example: England-regions dataset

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
