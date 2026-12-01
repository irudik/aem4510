.PHONY: test-08 test-08-rps
test-08:
	Rscript -e 'source("08-perfect-competition-figures.R"); test_sb_competition_figures()'
	Rscript -e 'source("08-second-best-intensity-figures.R"); source("08-second-best-diagram.R"); test_sb_intensity_market_figures(); test_sb_intensity_diagram()'
	Rscript 08-test-intensity-slides.R
	$(MAKE) test-08-rps

test-08-rps: 08-rps-figures.R ../files/08-rps-targets-june-2026.xlsx ../files/08-us-state-boundaries.geojson
	Rscript -e 'source("08-rps-figures.R"); test_sb_rps_figures()'

.PHONY: test-09
test-09: 09-carbon-tariffs-figures.R
	Rscript -e 'source("09-carbon-tariffs-figures.R"); test_ct_module_one_figures()'

.PHONY: test-10
test-10: 10-nascar-figures.R 10-test-nascar-figures.R ../data/10-florida-nascar.csv ../data/TRI_2005_US.csv ../10-slides-econometrics.Rmd
	Rscript 10-test-nascar-figures.R
