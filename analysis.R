# Reproduce the STAT 240 case study with the two public NYC TLC Parquet files.
# Usage: Rscript analysis.R <data-directory> [plot-directory]

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 1L || length(args) > 2L) {
  stop("Usage: Rscript analysis.R <data-directory> [plot-directory]", call. = FALSE)
}

library(arrow)
library(dplyr)
library(ggplot2)

months <- c(January = "2026-01", February = "2026-02")
files <- file.path(args[1], paste0("yellow_tripdata_", months, ".parquet"))
names(files) <- names(months)
missing_files <- files[!file.exists(files)]
if (length(missing_files)) {
  stop("Missing TLC input files: ", paste(missing_files, collapse = ", "), call. = FALSE)
}

read_eligible_trips <- function(path) {
  read_parquet(path, col_select = c("trip_distance", "fare_amount")) |>
    filter(
      is.finite(trip_distance), trip_distance > 0, trip_distance < 50,
      is.finite(fare_amount), fare_amount > 0, fare_amount < 500
    )
}

trips <- lapply(files, read_eligible_trips)
metrics <- c("trip_distance", "fare_amount")
sample_size <- 20000L
if (any(vapply(trips, nrow, integer(1)) < sample_size)) {
  stop("Each month must have at least 20,000 eligible trips.", call. = FALSE)
}

monthly_summary <- bind_rows(lapply(trips, function(month) {
  summarize(month, eligible_trips = n(), across(all_of(metrics), mean))
}), .id = "month")
cat("Full eligible records by month (means)\n")
print(monthly_summary)

set.seed(240)
samples <- lapply(trips, function(month) slice_sample(month, n = sample_size))
comparison <- bind_rows(lapply(metrics, function(metric) {
  test <- t.test(samples$February[[metric]], samples$January[[metric]], var.equal = TRUE)
  data.frame(
    metric = metric,
    full_difference = monthly_summary[[metric]][2] - monthly_summary[[metric]][1],
    sample_difference = unname(test$estimate[1] - test$estimate[2]),
    ci_lower = test$conf.int[1],
    ci_upper = test$conf.int[2],
    p_value = test$p.value
  )
}))
cat("\nFebruary minus January (two-sided pooled t-tests, 95% confidence intervals)\n")
print(comparison, row.names = FALSE)

plot_dir <- if (length(args) == 2L) args[2] else "output"
if (!dir.exists(plot_dir)) dir.create(plot_dir, recursive = TRUE)
plot_data <- bind_rows(samples, .id = "month")
plot_data$month <- factor(plot_data$month, levels = names(months))

save_boxplot <- function(metric, label, title) {
  chart <- ggplot(plot_data, aes(x = month, y = .data[[metric]], fill = month)) +
    geom_boxplot(outlier.shape = NA, width = 0.52) +
    scale_fill_manual(values = c("January" = "#476C8E", "February" = "#197E75")) +
    labs(
      title = title,
      subtitle = "NYC yellow taxis, January and February 2026",
      x = NULL,
      y = label,
      caption = "Source: NYC TLC | 20,000 eligible trips per month | Outlier points hidden"
    ) +
    theme_minimal(base_size = 13) +
    theme(legend.position = "none", panel.grid.major.x = element_blank())
  ggsave(file.path(plot_dir, paste0(metric, "_boxplot.png")), chart,
         width = 7, height = 4.25, dpi = 160)
}

save_boxplot("trip_distance", "Trip distance (miles)", "Trip distance by month")
save_boxplot("fare_amount", "Metered fare (USD)", "Metered fare by month")
