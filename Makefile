
AGE_OPEN := 90

.PHONY: all
all: out/mig.duckdb

out/mig.duckdb: src/mig.R \
  data/detailedestimates2012on2021and2023las.xlsx \
  data/detailedestimates2013on2021and2023las.xlsx \
  data/detailedestimates2014on2021and2023las.xlsx \
  data/detailedestimates2015on2021and2023las.xlsx \
  data/detailedestimates2016on2021and2023las.xlsx \
  data/detailedestimates2017on2021and2023las.xlsx \
  data/detailedestimates2018on2021and2023las.xlsx \
  data/detailedestimates2019on2021and2023las.xlsx \
  data/detailedestimates2020on2021and2023las.xlsx \
  data/detailedestimates2021on2021and2023las.xlsx \
  data/detailedestimates2022on2023las.xlsx \
  data/detailedestimates2023on2023las.xlsx \
  data/detailedestimates2024on2023las.xlsx
	Rscript $^ $@ --age_open=$(AGE_OPEN)


.PHONY: clean
clean:
	rm -rf out
	mkdir out


