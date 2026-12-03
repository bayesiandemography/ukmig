# Data dictionary

This document describes the contents of `out/ukmig.duckdb` and the cleaned CSVs
in `out/clean/` from which it is built. For the original files and their
publishers, see [data/README.md](../data/README.md). For how the database is
built and validated, see [design.md](design.md).

## Tables

| Table | Contents | Unique key | Cleaned CSV |
| --- | --- | --- | --- |
| `mig` | Internal migration, years ending June 2012–2024 | `outla`, `inla`, `age`, `sex`, `time` | `mig_2012.csv` … `mig_2024.csv` |
| `mye` | MYEB1 population counts, mid-2011 to mid-2024 | `ladcode23`, `age`, `sex`, `time` | `mye.csv` |
| `births` | MYEB2 births, years ending June 2012–2024 | `ladcode23`, `sex`, `time` | `births.csv` |
| `region_lookup` | December 2023 England LA-to-region lookup | `lad23cd` | `region_lookup.csv` |

## Common conventions

Column types are explicit: geography codes, names, country, sex, and age labels
are `VARCHAR`; years are `INTEGER`; estimates are `DOUBLE`. When reading the
cleaned CSVs, specify these types explicitly so that single-year age labels
remain text.

- **Geography.** All tables use 2023 local authority boundaries.
- **Sex.** `"Female"` or `"Male"`.
- **Age.** A single text column of `agetime` interval labels, such as `"0"`,
  `"5-9"`, and `"100+"`. There are no separate lower and upper bounds. Each
  source's own age intervals are kept, including its open-ended group; see
  [Age](#age) below.
- **Values.** Source estimates are kept unrounded, and zeros are kept.
- **Coverage.** No regional filtering, age harmonization, or aggregation is
  applied. These belong to downstream extraction projects.

## `mig`: internal migration

| Column | Type | Meaning |
| --- | --- | --- |
| `outla` | `VARCHAR` | Origin local authority code |
| `inla` | `VARCHAR` | Destination local authority code |
| `age` | `VARCHAR` | Age at 30 June at the end of the period |
| `sex` | `VARCHAR` | `"Female"` or `"Male"` |
| `time` | `INTEGER` | Year in which the period ends: `2012` is July 2011 to June 2012 |
| `value` | `DOUBLE` | Unrounded estimate of moves |

The source covers internal migration involving England or Wales, including
cross-border flows with Scotland and Northern Ireland. It excludes international
moves, within-LA moves, and moves solely within Scotland and/or Northern Ireland.
All source flows and zeros are retained.

The 2022 and 2023 workbooks contain revised estimates published on 30 July 2025.

## `mye`: population

| Column | Type | Meaning |
| --- | --- | --- |
| `ladcode23` | `VARCHAR` | Local authority code |
| `laname23` | `VARCHAR` | Local authority name |
| `country` | `VARCHAR` | Country (England or Wales) |
| `age` | `VARCHAR` | Age at 30 June: `"0"`–`"89"` and `"90+"` |
| `sex` | `VARCHAR` | `"Female"` or `"Male"` |
| `time` | `INTEGER` | Year of the 30 June reference date |
| `value` | `DOUBLE` | Estimated population |

The table covers England and Wales, 2011–2024. Totals are reconciled with the
source for each year.

## `births`

| Column | Type | Meaning |
| --- | --- | --- |
| `ladcode23` | `VARCHAR` | Local authority code (mother's usual residence) |
| `laname23` | `VARCHAR` | Local authority name |
| `country` | `VARCHAR` | Country (England or Wales) |
| `sex` | `VARCHAR` | Sex of child: `"Female"` or `"Male"` |
| `time` | `INTEGER` | Year in which the period ends: `2012` is 1 July 2011 to 30 June 2012 |
| `value` | `DOUBLE` | Births during the period |

The table has 8,268 rows: 318 local authorities × 2 sexes × 13 years. Values are
birth counts by sex of child and mother's usual residence, on the same 2023 local
authority geography as `mye`. Notes cell B18 of the source workbook defines the
period. Source counts and zeros are retained without rounding.

In the source, nonzero births occur only on age-zero rows. The cleaner checks
that the other age rows are zero before dropping them. The table has no age
column: the source row does not describe mother's age or infant survival.

These are births during the year, not counts of infants surviving to its end,
and not person-years. The table stores source birth counts only. Assumptions
about within-year birth timing, mortality and migration, and any resulting
exposure formula, belong to the companion extraction project. Annual counts do
not resolve monthly timing. See [design.md](design.md#births) for why the table
is included, and [source metadata](../data/README.md#births-years-ending-june-20122024)
for the ONS definitions and how they differ from unadjusted registration
statistics.

## `region_lookup`

| Column | Type | Meaning |
| --- | --- | --- |
| `lad23cd` | `VARCHAR` | Local authority code |
| `lad23nm` | `VARCHAR` | Local authority name |
| `rgn23cd` | `VARCHAR` | Region code |
| `region` | `VARCHAR` | Region name |

The table covers all 296 English local authorities and their assignments to nine
regions. Each LA code is unique, every field is complete, and region codes and
names correspond one to one. Every English LA appearing in `mig` or `mye` has an
entry. Welsh and other UK codes do not appear, because the lookup is
England-only.

## Age

Each source's age intervals are kept as published. A numeric label alone does
not always describe the interval:

- **Migration, 2012–2021.** Single-year age columns, with no group labelled or
  documented as open-ended. The supplied ages are kept, including gaps in some
  years. No open interval is inferred from the largest age present. For
  example, 2012 has ages 0–108 and 111, with no 109 or 110; 111 is not treated
  as an open-ended group.
- **Migration, 2022–2024.** Ages 0–99 and an explicit `Age_100+`, stored as
  `"100+"`.
- **Population.** The source uses numeric age 90 to mean ages 90 and above, as
  stated in its Notes sheet, cell B14. This is stored as `"90+"`.

Age reference points also matter: migration age is measured at 30 June, not at
the time of the move, and population age is measured at the mid-year reference
point. The CSV labels alone do not convey these definitions.

Age harmonization belongs to each downstream project.
