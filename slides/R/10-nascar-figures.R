# Figure style for the Florida school example, matching the Lecture 09 axes and palette

# Return the course theme with readable numeric axes and no background grid
nascar_plot_theme = function() {
  ggplot2::theme_minimal(base_family = "sans") +
    ggplot2::theme(
      legend.position = "none",
      plot.margin = ggplot2::margin(10, 18, 14, 24),
      axis.text = ggplot2::element_text(size = 18, color = "black"),
      axis.title.x = ggplot2::element_text(size = 24, margin = ggplot2::margin(t = 10)),
      axis.title.y = ggplot2::element_text(size = 24, margin = ggplot2::margin(r = 10)),
      axis.line = ggplot2::element_line(color = "black"),
      axis.ticks = ggplot2::element_blank(),
      panel.grid = ggplot2::element_blank(),
      panel.background = ggplot2::element_rect(fill = "white", colour = NA),
      plot.background = ggplot2::element_rect(fill = "white", colour = NA)
    )
}

# Average outcomes within the same 50 exposure intervals used in the lecture
nascar_bin_means = function(data) {
  data |>
    dplyr::mutate(lead_bin = ggplot2::cut_interval(nascar_lead_weighted, n = 50, labels = FALSE)) |>
    dplyr::group_by(lead_bin) |>
    dplyr::summarise(
      observations = dplyr::n(),
      mean_lead = mean(nascar_lead_weighted),
      mean_score = mean(zscore),
      mean_income = mean(median_income) / 1000,
      .groups = "drop"
    )
}

# Plot the distribution of scores or weighted lead exposure across school-grade-year observations
nascar_distribution = function(data, variable) {
  stopifnot(variable %in% c("zscore", "nascar_lead_weighted"))
  x_label = if (variable == "zscore") "Test score (standard deviations)" else "NASCAR lead exposure (10 kg)"
  figure = ggplot2::ggplot(data, ggplot2::aes(x = .data[[variable]])) +
    ggplot2::geom_histogram(bins = 35, fill = "#638ccc", color = "white", linewidth = 0.3) +
    ggplot2::scale_y_continuous(labels = scales::label_comma(), expand = ggplot2::expansion(mult = c(0, 0.07))) +
    ggplot2::labs(x = x_label, y = "Observations") +
    nascar_plot_theme()
  if (variable == "zscore") {
    figure = figure + ggplot2::geom_vline(xintercept = 0, color = "#ca5670", linewidth = 1, linetype = "dashed")
  }
  figure
}

# Show binned associations without presenting them as causal estimates
nascar_association = function(bin_data, outcome) {
  stopifnot(outcome %in% c("mean_score", "mean_income"))
  y_label = if (outcome == "mean_score") "Mean test score\n(standard deviations)" else "Income\n(thousands of dollars)"
  ggplot2::ggplot(bin_data, ggplot2::aes(x = mean_lead, y = .data[[outcome]])) +
    ggplot2::geom_smooth(method = "lm", formula = y ~ x, se = FALSE, color = "#ca5670", linewidth = 1.3) +
    ggplot2::geom_point(color = "#638ccc", size = 3.5) +
    ggplot2::scale_x_continuous(breaks = scales::breaks_pretty(n = 5)) +
    ggplot2::scale_y_continuous(breaks = scales::breaks_pretty(n = 5)) +
    ggplot2::labs(x = "NASCAR lead exposure (10 kg)", y = y_label) +
    nascar_plot_theme()
}

# Compare annual industrial emissions with the lecture's race and airport benchmarks
nascar_emissions = function(tri_data) {
  lead_emissions = tri_data |>
    janitor::clean_names() |>
    dplyr::filter(stringr::str_detect(chemical, "LEAD")) |>
    dplyr::transmute(emissions = x5_1_fugitive_air + x5_2_stack_air) |>
    dplyr::filter(is.finite(emissions), emissions > 0)
  reference_values = c(median(lead_emissions$emissions), 10^1.53, 10^1.75)
  reference_colors = c("black", "#ca5670", "#a96b00")
  reference_labels = data.frame(
    emissions = c(0.015, 2, 900),
    height = c(540, 650, 540),
    label = c("Median facility\nper year", "1 NASCAR race\n3 hours", "1 airport\nper year"),
    reference = reference_values,
    color = reference_colors
  )
  ggplot2::ggplot(lead_emissions, ggplot2::aes(x = emissions)) +
    ggplot2::geom_histogram(bins = 50, fill = "#638ccc", color = "white", linewidth = 0.25) +
    ggplot2::geom_vline(xintercept = reference_values,
      color = reference_colors, linetype = c("dashed", "solid", "dotdash"), linewidth = 1) +
    ggplot2::geom_segment(data = reference_labels, inherit.aes = FALSE,
      ggplot2::aes(x = emissions, xend = reference, y = height - 48, yend = 455),
      color = reference_colors, linewidth = 0.6) +
    ggplot2::geom_label(data = reference_labels, inherit.aes = FALSE,
      ggplot2::aes(x = emissions, y = height, label = label),
      color = reference_colors, fill = "white", linewidth = 0,
      size = 5.5, fontface = "bold", lineheight = 0.95) +
    ggplot2::scale_x_log10(breaks = 10^c(-4, -2, 0, 2, 4),
      labels = c("0.0001", "0.01", "1", "100", "10,000")) +
    ggplot2::scale_y_continuous(breaks = c(0, 200, 400), expand = ggplot2::expansion(mult = c(0, 0))) +
    ggplot2::coord_cartesian(xlim = c(1e-4, max(lead_emissions$emissions)), ylim = c(0, 710), expand = FALSE) +
    ggplot2::labs(x = "Lead emissions (pounds, log scale)", y = "Industrial facilities") +
    nascar_plot_theme() +
    ggplot2::theme(axis.title = ggplot2::element_text(size = 20), axis.text = ggplot2::element_text(size = 16))
}
