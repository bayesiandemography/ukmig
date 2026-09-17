
suppressPackageStartupMessages({
  library(duckdb)
  library(dplyr)
  library(bage)
  library(agetime)
  library(ggplot2)
  library(command)
})

cmd_assign(.mig = "out/mig.duckdb",
           .out = "out/mod.rds")

drv <- duckdb()
con <- dbConnect(drv, dbdir = .mig)
data <- dbGetQuery(con, 
  "SELECT 
     mig.outla, 
     mig.inla, 
     mig.age, 
     mig.sex, 
     sum(mig.value) AS mig,
     CASE 
       WHEN sum(mig.value) > 0 AND sum(mye.value) = 0 THEN 0.5 * sum(mig.value)
       ELSE sum(mye.value)
       END AS exposure
   FROM mig
   INNER JOIN mye
   ON mig.outla = mye.ladcode23
   AND mig.age = mye.age
   AND mig.sex = mye.sex
   GROUP BY
     mig.outla,
     mig.inla,
     mig.age,
     mig.sex
   ORDER BY
     mig.outla,
     mig.inla,
     mig.age,
     mig.sex"
  ) |>
  tibble()
dbDisconnect(con)

mod <- mod_pois(mig ~ age * sex + age * outla + inla * outla,
                data = data,
                exposure = exposure) |>
  fit(method = "inner-outer",
      vars_inner = c("outla", "inla"))

aug <- mod |>
  augment(rows = outla == "E07000008" & inla == "E07000178")

data_plot <- aug |>
  mutate(draws_ci(.fitted))

p_origdest_period <- ggplot(data_plot, aes(x = age_mid(age))) +
  facet_wrap(vars(sex)) +
  geom_ribbon(aes(ymax = .fitted.upper,
                  ymin = .fitted.lower),
              fill = "lightblue") +
  geom_line(aes(y = .fitted.mid),
            color = "darkblue") +
  geom_point(aes(y = .observed),
             color = "red",
             size = 0.4) +
  xlab("Age") +
  ylab("") +
  theme_bw()


graphics.off()
pdf(file = "out/fig_origdest_period.pdf",
    w = 7,
    height = 4)
plot(p_origdest_period)
dev.off()
