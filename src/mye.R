
suppressPackageStartupMessages({
  library(readxl)
  library(dplyr)
  library(tidyr)
  library(agetime)
  library(duckdb)
  library(command)
})

cmd_assign(.mye = "data/myebtablesenglandwales20112024.xlsx",
           .out = "out/mig.duckdb")

drv <- duckdb()
con <- dbConnect(drv, dbdir = .out)

mye_tmp <- read_xlsx(path = .mye,
                     sheet = "MYEB1",
                     skip = 1,
                     col_types = c(rep("text", 2),
                                   "skip",
                                   "text",
                                   rep("numeric", 15))) |>
  pivot_longer(starts_with("population"),
               names_to = "time",
               values_to = "value") |>
  mutate(time = sub("population_", "", time),
         time = as.integer(time)) |>
  mutate(sex = factor(sex, levels = c("f", "m"), labels = c("Female", "Male"))) |>
  mutate(age = age_to_one(age))

duckdb_register(con, "mye_tmp", mye_tmp)

dbExecute(con,
 "CREATE OR REPLACE TABLE mye AS
  SELECT ladcode23, laname23, age, sex, time, value
  FROM mye_tmp"
  )

duckdb_unregister(con, "mye_tmp")
rm(mye_tmp)

dbDisconnect(con)

