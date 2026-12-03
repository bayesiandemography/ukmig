# ukmig

`ukmig` builds a DuckDB database of cleaned official statistics on internal
migration and population for local authorities in England and Wales. It is
designed for reuse across multiple analytical projects. Source detail is kept:
no geographic filtering, age harmonization, or aggregation is applied.

## Contents

| Table | Contents | Source |
| --- | --- | --- |
| `mig` | Internal migration between local authorities, by age and sex, years ending June 2012–2024 | ONS, *Internal migration in England and Wales* |
| `mye` | Population by local authority, age and sex, mid-2011 to mid-2024 | ONS mid-year estimates, MYEB1 |
| `births` | Births by local authority and sex, years ending June 2012–2024 | ONS mid-year estimates, MYEB2 |
| `region_lookup` | English local authorities and their regions, December 2023 | ONS Open Geography Portal |

All tables use 2023 local authority boundaries.

## Building the database

The project uses `renv` to record R and package versions in `renv.lock`. The
lockfile records R 4.6.1; `renv` installs packages, not R itself. From the
project root, restore the recorded packages once:

```r
renv::restore()
```

Then build:

```sh
make           # cleaned CSVs in out/clean/, then out/ukmig.duckdb
make csv       # cleaned CSVs only
make out/clean/mig_2024.csv   # a single cleaned CSV
```

Original inputs are stored with Git LFS, so run `git lfs pull` after cloning if
the files in `data/` are pointers.

## How it works

```text
Original workbooks and lookup files in data/
    -> Source-specific cleaning scripts (src/clean_*.R)
    -> Clean intermediate CSV files (out/clean/)
    -> One database-building script (src/build_ukmig.R)
    -> out/ukmig.duckdb
```

Each cleaning script reads one source table, validates it, and writes one CSV.
Source interpretations are recorded as comments beside the code that applies
them. Research projects do not read the database directly: a separate
companion project extracts what each one needs and delivers it as a versioned
ZIP.

## Licence and attribution

The code and documentation are released under the [MIT licence](LICENSE).

The source data are Crown copyright, published by the Office for National
Statistics (ONS) under the
[Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
Wherever data from `ukmig` are reproduced, include the statement "Source: Office
for National Statistics licensed under the Open Government Licence v.3.0", and
say that the data have been adapted. See
[data/README.md](data/README.md#licence-and-attribution) for details.

## Documentation

| Document | Contents |
| --- | --- |
| [docs/data-dictionary.md](docs/data-dictionary.md) | Tables, columns, types, keys, and definitions of time and age |
| [docs/design.md](docs/design.md) | Pipeline, validation, audit trail, and versioning |
| [docs/extraction-handoff.md](docs/extraction-handoff.md) | How companion projects extract data for research projects |
| [data/README.md](data/README.md) | Provenance of each original input |
| [AGENTS.md](AGENTS.md) | Rules and procedures for changing the project, written for AI agents and maintainers |
