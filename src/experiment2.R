
suppressPackageStartupMessages({
  library(duckdb)
  library(dplyr)
  library(bage)
  library(agetime)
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
     mig.sex, 
     mig.time,
     mig.value AS mig,
     CASE 
       WHEN mig.value > 0 AND mye.value = 0 THEN 0.5 * mig.value
       ELSE mye.value
       END AS exposure
   FROM mig
   INNER JOIN mye
   ON mig.outla = mye.ladcode23
   AND mig.age = mye.age
   AND mig.sex = mye.sex
   AND mig.time = mye.time
   WHERE mig.age = '20'
   ORDER BY
     mig.outla,
     mig.inla,
     mig.sex,
     mig.time"
  ) |>
  tibble()
dbDisconnect(con)

mod <- mod_pois(mig ~ sex * time + outla * inla,
                data = data,
                exposure = exposure) |>
  fit(method = "inner-outer",
      vars_inner = c("outla", "inla"))


aug <- mod |>
  augment(rows = outla == "E07000008" & inla == "E07000178")

data_plot <- aug |>
  mutate(draws_ci(.fitted))

p_origdest_age20 <- ggplot(data_plot, aes(x = time)) +
  facet_wrap(vars(sex), ncol = 1) +
  geom_ribbon(aes(ymax = .fitted.upper,
                  ymin = .fitted.lower),
              fill = "lightblue") +
  geom_line(aes(y = .fitted.mid),
            color = "darkblue") +
  geom_point(aes(y = .observed),
             color = "red",
             size = 1) +
  xlab("Time") +
  ylab("") +
  theme_bw()


graphics.off()
pdf(file = "out/fig_origdest_age20.pdf",
    w = 5,
    height = 2.5)
plot(p_origdest_age20)
dev.off()

