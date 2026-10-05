#' Publish only the verified historical data and exploratory baseline.
#' @param history Validated state-year history.
#' @param backtests Forecast evaluation table.
#' @param baseline Pennsylvania projection table.
#' @return Files tracked by targets as publication artifacts.
publish_results <- function(history, backtests, baseline) {
  destinations <- c("output/publication", "code/app/static/data")
  files <- character()
  for (directory in destinations) {
    dir.create(directory, recursive = TRUE, showWarnings = FALSE)
    # Cross-vintage ACS levels must not be used as a construction trend.
    # Retain all-state observations, but withdraw forecasts pending PEP audit.
    tables <- list(history = history, projections = baseline[FALSE, ],
      backtests = backtests,
      summaries = data.frame(
        state_fips = character(), scenario = character(),
        implementation_year = integer(), horizon = integer(),
        additional_stock = numeric(), percent_difference = numeric(),
        lower = numeric(), upper = numeric()
      ),
      release = data.frame(
        model_version = "0.1.0", generated_date = as.character(Sys.Date()),
        data_cutoff = max(history$period), coverage = "50 states and DC",
        validation_status = "historical_levels_only_vintage_review",
        outcome = "housing_units"
      ))
    for (name in names(tables)) {
      destination <- file.path(directory, paste0(name, ".csv"))
      write.csv(tables[[name]], destination, row.names = FALSE, na = "")
      files <- c(files, destination)
    }
  }
  dir.create("data/cleaned", showWarnings = FALSE)
  write.csv(history, "data/cleaned/acs1_history.csv", row.names = FALSE)
  c(files, "data/cleaned/acs1_history.csv")
}
