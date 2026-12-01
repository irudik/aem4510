# Verify that the lecture figures retain observations, averages, and regression results
source("10-nascar-figures.R")
school_data = read.csv("../data/10-florida-nascar.csv")
bin_data = nascar_bin_means(school_data)

# Retain the original observations, including 71 repeated rows, to preserve the lecture results
stopifnot(
  sum(bin_data$observations) == nrow(school_data),
  all(bin_data$observations > 0),
  isTRUE(all.equal(weighted.mean(bin_data$mean_score, bin_data$observations), mean(school_data$zscore))),
  isTRUE(all.equal(weighted.mean(bin_data$mean_income, bin_data$observations), mean(school_data$median_income) / 1000)),
  sum(duplicated(school_data)) == 71
)
for (variable in c("zscore", "nascar_lead_weighted")) {
  histogram_data = ggplot2::ggplot_build(nascar_distribution(school_data, variable))$data[[1]]
  stopifnot(sum(histogram_data$count) == nrow(school_data))
}
for (outcome in c("mean_score", "mean_income")) {
  plotted_data = ggplot2::ggplot_build(nascar_association(bin_data, outcome))$data[[2]]
  stopifnot(nrow(plotted_data) == nrow(bin_data), all(is.finite(plotted_data$x)), all(is.finite(plotted_data$y)))
}
raw_fit = lm(zscore ~ nascar_lead_weighted, data = school_data)
stopifnot(abs(coef(raw_fit)[2] - (-0.004021063)) < 1e-9)
slide_source = paste(readLines("../10-slides-econometrics.Rmd"), collapse = "\n")
stopifnot(grepl('c("−0.846", "−0.0008", "−0.00000006", "0.00002")', slide_source, fixed = TRUE))
industrial_data = read.csv("../data/TRI_2005_US.csv", check.names = FALSE)
emissions = industrial_data$`5.1_FUGITIVE_AIR` + industrial_data$`5.2_STACK_AIR`
lead_rows = grepl("LEAD", industrial_data$CHEMICAL) & is.finite(emissions) & emissions > 0
emissions_plot = ggplot2::ggplot_build(nascar_emissions(industrial_data))
stopifnot(sum(emissions_plot$data[[1]]$count) == sum(lead_rows))
# Keep all three benchmark annotations and their reference lines in the emissions figure
stopifnot(
  nrow(emissions_plot$data[[2]]) == 3,
  identical(emissions_plot$data[[4]]$label,
    c("Median facility\nper year", "1 NASCAR race\n3 hours", "1 airport\nper year")),
  grepl("max-height:440px", slide_source, fixed = TRUE)
)
