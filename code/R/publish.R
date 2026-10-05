#' Publish stock history without unvalidated forecasts.
#' @param history State-year table with source vintage and reference date.
#' @param release_date Fixed reviewed date, not wall-clock time.
#' @param destinations Output folders, overridable for isolated tests.
#' @return Published CSV paths.
publish_results <- function(history, release_date,
  destinations = c("output/publication", "code/app/static/data")) {
  stopifnot(!anyDuplicated(history[c("state_fips", "period")]),
    all(is.finite(history$value)), all(history$value > 0),
    !is.na(as.Date(release_date)))
  history <- history[order(history$state_fips, history$period), ]
  history$outcome <- "housing_units"
  history$source <- ifelse(history$vintage == 2020,
    "Census PEP 2010-2020 intercensal", "Census PEP Vintage 2025")
  history$quality_flag <- ifelse(history$period == 2020,
    "census_boundary_no_annual_change", "consistent_within_segment")
  tables <- list(history = history,
    projections = data.frame(state_fips = character(), scenario = character(),
      implementation_year = integer(), period = integer(), estimate = double(),
      lower = double(), upper = double(), model_version = character(),
      status = character()),
    summaries = data.frame(state_fips = character(), scenario = character(),
      implementation_year = integer(), horizon = integer(),
      additional_stock = double(), percent_difference = double(),
      lower = double(), upper = double()),
    release = data.frame(model_version = "0.2.0", generated_date = release_date,
      data_cutoff = max(history$period), coverage = "50 states and DC",
      validation_status = "history_only_policy_estimates_pending",
      outcome = "housing_units"))
  files <- character()
  for (directory in destinations) {
    dir.create(directory, recursive = TRUE, showWarnings = FALSE)
    for (table_name in names(tables)) {
      destination <- file.path(directory, paste0(table_name, ".csv"))
      write.csv(tables[[table_name]], destination, row.names = FALSE, na = "")
      files <- c(files, destination)
    }
  }
  files
}
