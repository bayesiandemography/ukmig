
suppressPackageStartupMessages({
  library(readxl)
  library(dplyr)
  library(tidyr)
  library(agetime)
  library(duckdb)
  library(command)
})

cmd_assign(.census2012 = "data/detailedestimates2012on2021and2023las.xlsx",
           .census2013 = "data/detailedestimates2013on2021and2023las.xlsx",
           .census2014 = "data/detailedestimates2014on2021and2023las.xlsx",
           .census2015 = "data/detailedestimates2015on2021and2023las.xlsx",
           .census2016 = "data/detailedestimates2016on2021and2023las.xlsx",
           .census2017 = "data/detailedestimates2017on2021and2023las.xlsx",
           .census2018 = "data/detailedestimates2018on2021and2023las.xlsx",
           .census2019 = "data/detailedestimates2019on2021and2023las.xlsx",
           .census2020 = "data/detailedestimates2020on2021and2023las.xlsx",
           .census2021 = "data/detailedestimates2021on2021and2023las.xlsx",
           .census2022 = "data/detailedestimates2022on2023las.xlsx",
           .census2023 = "data/detailedestimates2023on2023las.xlsx",
           .census2024 = "data/detailedestimates2024on2023las.xlsx",
           age_open = 90,
           .out = "out/mig.duckdb")

drv <- duckdb()
con <- dbConnect(drv, dbdir = .out)


## 2012 -----------------------------------------------------------------------

## ages are 0:108, 111

census2012 <- read_xlsx(path = .census2012,
                        sheet = "2012 on 2023 LAs",
                        col_types = c(rep("text", 3),
                                      rep("numeric", times = 111)))

mig2012 <- census2012 |>
  pivot_longer(starts_with("Age"), names_to = "age") |>
  mutate(age = sub("Age_", "", age),
         age = age_to_one(age, lower_last = age_open)) |>
  mutate(sex = factor(sex,
                      levels = c("F", "M"),
                      labels = c("Female", "Male"))) |>
  rename(time = Year) |>
  mutate(time = as.integer(time))

duckdb_register(con, "mig2012", mig2012)

dbExecute(con,
 "CREATE OR REPLACE TABLE mig AS
  SELECT inla, outla, age, sex, time, sum(value) AS value
  FROM mig2012
  WHERE inla != outla
  GROUP BY inla, outla, age, sex, time"
  )

duckdb_unregister(con, "mig2012")
rm(census2012)


## 2013 -----------------------------------------------------------------------

## ages are 0:108

census2013 <- read_xlsx(path = .census2013,
                        sheet = "2013 on 2023 LAs",
                        col_types = c(rep("text", 3),
                                      rep("numeric", times = 110)))

mig2013 <- census2013 |>
  pivot_longer(starts_with("Age"), names_to = "age") |>
  mutate(age = sub("Age_", "", age),
         age = age_to_one(age, lower_last = age_open)) |>
  mutate(sex = factor(sex,
                      levels = c("F", "M"),
                      labels = c("Female", "Male"))) |>
  rename(time = Year) |>
  mutate(time = as.integer(time))

duckdb_register(con, "mig2013", mig2013)

dbExecute(con,
 "INSERT INTO mig(inla, outla, age, sex, time, value) 
  SELECT inla, outla, age, sex, time, sum(value) AS value
  FROM mig2013
  WHERE inla != outla
  GROUP BY inla, outla, age, sex, time"
 )

duckdb_unregister(con, "mig2013")
rm(census2013)


## 2014 -----------------------------------------------------------------------

## ages are 0:109

census2014 <- read_xlsx(path = .census2014,
                        sheet = "2014 on 2023 LAs",
                        col_types = c(rep("text", 3),
                                      rep("numeric", times = 111)))

mig2014 <- census2014 |>
  pivot_longer(starts_with("Age"), names_to = "age") |>
  mutate(age = sub("Age_", "", age),
         age = age_to_one(age, lower_last = age_open)) |>
  mutate(sex = factor(sex,
                      levels = c("F", "M"),
                      labels = c("Female", "Male"))) |>
  rename(time = Year) |>
  mutate(time = as.integer(time))

duckdb_register(con, "mig2014", mig2014)

dbExecute(con,
 "INSERT INTO mig(inla, outla, age, sex, time, value) 
  SELECT inla, outla, age, sex, time, sum(value) AS value
  FROM mig2014
  WHERE inla != outla
  GROUP BY inla, outla, age, sex, time"
 )

duckdb_unregister(con, "mig2014")
rm(census2014)


## 2015 -----------------------------------------------------------------------

## ages are 0:109, 111

census2015 <- read_xlsx(path = .census2015,
                        sheet = "2015 on 2023 LAs",
                        col_types = c(rep("text", 3),
                                      rep("numeric", times = 112)))

mig2015 <- census2015 |>
  pivot_longer(starts_with("Age"), names_to = "age") |>
  mutate(age = sub("Age_", "", age),
         age = age_to_one(age, lower_last = age_open)) |>
  mutate(sex = factor(sex,
                      levels = c("F", "M"),
                      labels = c("Female", "Male"))) |>
  rename(time = Year) |>
  mutate(time = as.integer(time))

duckdb_register(con, "mig2015", mig2015)

dbExecute(con,
 "INSERT INTO mig(inla, outla, age, sex, time, value) 
  SELECT inla, outla, age, sex, time, sum(value) AS value
  FROM mig2015
  WHERE inla != outla
  GROUP BY inla, outla, age, sex, time"
 )

duckdb_unregister(con, "mig2015")
rm(census2015)


## 2016 -----------------------------------------------------------------------

## ages are 0:107, 110:111

census2016 <- read_xlsx(path = .census2016,
                        sheet = "2016 on 2023 LAs",
                        col_types = c(rep("text", 3),
                                      rep("numeric", times = 111)))

mig2016 <- census2016 |>
  pivot_longer(starts_with("Age"), names_to = "age") |>
  mutate(age = sub("Age_", "", age),
         age = age_to_one(age, lower_last = age_open)) |>
  mutate(sex = factor(sex,
                      levels = c("F", "M"),
                      labels = c("Female", "Male"))) |>
  rename(time = Year) |>
  mutate(time = as.integer(time))

duckdb_register(con, "mig2016", mig2016)

dbExecute(con,
 "INSERT INTO mig(inla, outla, age, sex, time, value) 
  SELECT inla, outla, age, sex, time, sum(value) AS value
  FROM mig2016
  WHERE inla != outla
  GROUP BY inla, outla, age, sex, time"
 )

duckdb_unregister(con, "mig2016")
rm(census2016)


## 2017 -----------------------------------------------------------------------

## ages are 0:109, 111

census2017 <- read_xlsx(path = .census2017,
                        sheet = "2017 on 2023 LAs",
                        col_types = c(rep("text", 3),
                                      rep("numeric", times = 112)))

mig2017 <- census2017 |>
  pivot_longer(starts_with("Age"), names_to = "age") |>
  mutate(age = sub("Age_", "", age),
         age = age_to_one(age, lower_last = age_open)) |>
  mutate(sex = factor(sex,
                      levels = c("F", "M"),
                      labels = c("Female", "Male"))) |>
  rename(time = Year) |>
  mutate(time = as.integer(time))

duckdb_register(con, "mig2017", mig2017)

dbExecute(con,
 "INSERT INTO mig(inla, outla, age, sex, time, value) 
  SELECT inla, outla, age, sex, time, sum(value) AS value
  FROM mig2017
  WHERE inla != outla
  GROUP BY inla, outla, age, sex, time"
 )

duckdb_unregister(con, "mig2017")
rm(census2017)


## 2018 -----------------------------------------------------------------------

## ages are 0:108

census2018 <- read_xlsx(path = .census2018,
                        sheet = "2018 on 2023 LAs",
                        col_types = c(rep("text", 3),
                                      rep("numeric", times = 110)))

mig2018 <- census2018 |>
  pivot_longer(starts_with("Age"), names_to = "age") |>
  mutate(age = sub("Age_", "", age),
         age = age_to_one(age, lower_last = age_open)) |>
  mutate(sex = factor(sex,
                      levels = c("F", "M"),
                      labels = c("Female", "Male"))) |>
  rename(time = Year) |>
  mutate(time = as.integer(time))

duckdb_register(con, "mig2018", mig2018)

dbExecute(con,
 "INSERT INTO mig(inla, outla, age, sex, time, value) 
  SELECT inla, outla, age, sex, time, sum(value) AS value
  FROM mig2018
  WHERE inla != outla
  GROUP BY inla, outla, age, sex, time"
 )

duckdb_unregister(con, "mig2018")
rm(census2018)


## 2019 -----------------------------------------------------------------------

## ages are 0:107, 109:110

census2019 <- read_xlsx(path = .census2019,
                        sheet = "2019 on 2023 LAs",
                        col_types = c(rep("text", 3),
                                      rep("numeric", times = 111)))

mig2019 <- census2019 |>
  pivot_longer(starts_with("Age"), names_to = "age") |>
  mutate(age = sub("Age_", "", age),
         age = age_to_one(age, lower_last = age_open)) |>
  mutate(sex = factor(sex,
                      levels = c("F", "M"),
                      labels = c("Female", "Male"))) |>
  rename(time = Year) |>
  mutate(time = as.integer(time))

duckdb_register(con, "mig2019", mig2019)

dbExecute(con,
 "INSERT INTO mig(inla, outla, age, sex, time, value) 
  SELECT inla, outla, age, sex, time, sum(value) AS value
  FROM mig2019
  WHERE inla != outla
  GROUP BY inla, outla, age, sex, time"
 )

duckdb_unregister(con, "mig2019")
rm(census2019)


## 2020 -----------------------------------------------------------------------

## ages are 0:108, 110

census2020 <- read_xlsx(path = .census2020,
                        sheet = "2020 on 2023 LAs",
                        col_types = c(rep("text", 3),
                                      rep("numeric", times = 111)))

mig2020 <- census2020 |>
  pivot_longer(starts_with("Age"), names_to = "age") |>
  mutate(age = sub("Age_", "", age),
         age = age_to_one(age, lower_last = age_open)) |>
  mutate(sex = factor(sex,
                      levels = c("F", "M"),
                      labels = c("Female", "Male"))) |>
  rename(time = Year) |>
  mutate(time = as.integer(time))

duckdb_register(con, "mig2020", mig2020)

dbExecute(con,
 "INSERT INTO mig(inla, outla, age, sex, time, value) 
  SELECT inla, outla, age, sex, time, sum(value) AS value
  FROM mig2020
  WHERE inla != outla
  GROUP BY inla, outla, age, sex, time"
 )

duckdb_unregister(con, "mig2020")
rm(census2020)


## 2021 -----------------------------------------------------------------------

## ages are 0:107, 110

census2021 <- read_xlsx(path = .census2021,
                        sheet = "2021 on 2023 LAs",
                        col_types = c(rep("text", 3),
                                      rep("numeric", times = 110)))

mig2021 <- census2021 |>
  pivot_longer(starts_with("Age"), names_to = "age") |>
  mutate(age = sub("Age_", "", age),
         age = age_to_one(age, lower_last = age_open)) |>
  mutate(sex = factor(sex,
                      levels = c("F", "M"),
                      labels = c("Female", "Male"))) |>
  rename(time = Year) |>
  mutate(time = as.integer(time))

duckdb_register(con, "mig2021", mig2021)

dbExecute(con,
 "INSERT INTO mig(inla, outla, age, sex, time, value) 
  SELECT inla, outla, age, sex, time, sum(value) AS value
  FROM mig2021
  WHERE inla != outla
  GROUP BY inla, outla, age, sex, time"
 )

duckdb_unregister(con, "mig2021")
rm(census2021)


## 2022 -----------------------------------------------------------------------

## ages are 0:100+

census2022 <- read_xlsx(path = .census2022,
                        sheet = "IM2022 on 2023 LAs",
                        col_types = c(rep("text", 3),
                                      rep("numeric", times = 102)))

mig2022 <- census2022 |>
  pivot_longer(starts_with("Age"), names_to = "age") |>
  mutate(age = sub("Age_", "", age),
         age = age_to_one(age, lower_last = age_open)) |>
  mutate(sex = factor(sex,
                      levels = c("F", "M"),
                      labels = c("Female", "Male"))) |>
  rename(time = year) |>
  mutate(time = as.integer(time))

duckdb_register(con, "mig2022", mig2022)

dbExecute(con,
 "INSERT INTO mig(inla, outla, age, sex, time, value) 
  SELECT inla, outla, age, sex, time, sum(value) AS value
  FROM mig2022
  WHERE inla != outla
  GROUP BY inla, outla, age, sex, time"
 )

duckdb_unregister(con, "mig2022")
rm(census2022)



## 2023 -----------------------------------------------------------------------

## ages are 0:100+

census2023 <- read_xlsx(path = .census2023,
                        sheet = "IM2023 on 2023 LAs",
                        col_types = c(rep("text", 3),
                                      rep("numeric", times = 102)))

mig2023 <- census2023 |>
  pivot_longer(starts_with("Age"), names_to = "age") |>
  mutate(age = sub("Age_", "", age),
         age = age_to_one(age, lower_last = age_open)) |>
  mutate(sex = factor(sex,
                      levels = c("F", "M"),
                      labels = c("Female", "Male"))) |>
  rename(time = year) |>
  mutate(time = as.integer(time))

duckdb_register(con, "mig2023", mig2023)

dbExecute(con,
 "INSERT INTO mig(inla, outla, age, sex, time, value) 
  SELECT inla, outla, age, sex, time, sum(value) AS value
  FROM mig2023
  WHERE inla != outla
  GROUP BY inla, outla, age, sex, time"
 )

duckdb_unregister(con, "mig2023")
rm(census2023)



## 2024 -----------------------------------------------------------------------

## ages are 0:100+

census2024 <- read_xlsx(path = .census2024,
                        sheet = "IM2024 on 2023 LAs",
                        col_types = c(rep("text", 3),
                                      rep("numeric", times = 102)))

mig2024 <- census2024 |>
  pivot_longer(starts_with("Age"), names_to = "age") |>
  mutate(age = sub("Age_", "", age),
         age = age_to_one(age, lower_last = age_open)) |>
  mutate(sex = factor(sex,
                      levels = c("F", "M"),
                      labels = c("Female", "Male"))) |>
  rename(time = year) |>
  mutate(time = as.integer(time))

duckdb_register(con, "mig2024", mig2024)

dbExecute(con,
 "INSERT INTO mig(inla, outla, age, sex, time, value) 
  SELECT inla, outla, age, sex, time, sum(value) AS value
  FROM mig2024
  WHERE inla != outla
  GROUP BY inla, outla, age, sex, time"
 )

duckdb_unregister(con, "mig2024")
rm(census2024)


## Tidy up --------------------------------------------------------------------

dbDisconnect(con)
