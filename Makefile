
AGE_OPEN := 90

.PHONY: all
all: out/mig.duckdb

.PHONY: csv
csv: out/clean/mig_2012.csv out/clean/mig_2013.csv \
  out/clean/mig_2014.csv out/clean/mig_2015.csv out/clean/mig_2016.csv \
  out/clean/mig_2017.csv out/clean/mig_2018.csv out/clean/mig_2019.csv \
  out/clean/mig_2020.csv out/clean/mig_2021.csv out/clean/mig_2022.csv \
  out/clean/mig_2023.csv out/clean/mig_2024.csv out/clean/mye.csv \
  out/clean/region_lookup.csv

out/clean/region_lookup.csv: src/clean_region_lookup.R \
  data/Local_Authority_District_to_Region_(December_2023)_Lookup_in_England.csv
	Rscript $< 'data/Local_Authority_District_to_Region_(December_2023)_Lookup_in_England.csv' $@

out/clean/mye.csv: src/clean_mye.R data/myebtablesenglandwales20112024.xlsx
	Rscript $^ $@

out/clean/mig_2012.csv: src/clean_mig_2012.R \
  data/detailedestimates2012on2021and2023las.xlsx
	Rscript $^ $@

out/clean/mig_2013.csv: src/clean_mig_2013.R \
  data/detailedestimates2013on2021and2023las.xlsx
	Rscript $^ $@

out/clean/mig_2014.csv: src/clean_mig_2014.R \
  data/detailedestimates2014on2021and2023las.xlsx
	Rscript $^ $@

out/clean/mig_2015.csv: src/clean_mig_2015.R \
  data/detailedestimates2015on2021and2023las.xlsx
	Rscript $^ $@

out/clean/mig_2016.csv: src/clean_mig_2016.R \
  data/detailedestimates2016on2021and2023las.xlsx
	Rscript $^ $@

out/clean/mig_2017.csv: src/clean_mig_2017.R \
  data/detailedestimates2017on2021and2023las.xlsx
	Rscript $^ $@

out/clean/mig_2018.csv: src/clean_mig_2018.R \
  data/detailedestimates2018on2021and2023las.xlsx
	Rscript $^ $@

out/clean/mig_2019.csv: src/clean_mig_2019.R \
  data/detailedestimates2019on2021and2023las.xlsx
	Rscript $^ $@

out/clean/mig_2020.csv: src/clean_mig_2020.R \
  data/detailedestimates2020on2021and2023las.xlsx
	Rscript $^ $@

out/clean/mig_2021.csv: src/clean_mig_2021.R \
  data/detailedestimates2021on2021and2023las.xlsx
	Rscript $^ $@

out/clean/mig_2022.csv: src/clean_mig_2022.R \
  data/detailedestimates2022on2023las.xlsx
	Rscript $^ $@

out/clean/mig_2023.csv: src/clean_mig_2023.R \
  data/detailedestimates2023on2023las.xlsx
	Rscript $^ $@

out/clean/mig_2024.csv: src/clean_mig_2024.R \
  data/detailedestimates2024on2023las.xlsx
	Rscript $^ $@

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
