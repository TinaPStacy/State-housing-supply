#' Retrieve one internally consistent historical PEP housing vintage.
#' @param destination CSV cache path.
#' @return Cached path, with credential-free provenance alongside it.
pull_pep_audit <- function(destination = "data/raw/pep_housing_2019.csv") {
  endpoint <- paste0("https://api.census.gov/data/2019/pep/housing",
    "?get=NAME,HUEST,DATE_CODE,DATE_DESC&for=state:*&DATE_CODE=3:12")
  if (!file.exists(destination)) {
    api_key <- Sys.getenv("CENSUS_API_KEY")
    if (!nzchar(api_key)) stop("CENSUS_API_KEY is required.")
    previous_timeout <- getOption("timeout")
    on.exit(options(timeout = previous_timeout))
    options(timeout = 60)
    response <- NULL
    for (attempt in 1:3) {
      response <- tryCatch(suppressWarnings(jsonlite::fromJSON(
        paste0(endpoint, "&key=", api_key))), error = function(error) NULL)
      if (is.matrix(response)) break
    }
    if (!is.matrix(response)) stop("PEP API retrieval failed.")
    result <- as.data.frame(response[-1, , drop = FALSE])
    names(result) <- response[1, ]
    stopifnot(all(c("HUEST", "state", "DATE_CODE") %in% names(result)))
    write.csv(result, destination, row.names = FALSE)
    write.csv(data.frame(filename = basename(destination),
      source_url = endpoint, retrieved_date = as.character(Sys.Date()),
      vintage = 2019, md5 = unname(tools::md5sum(destination)),
      rights = "Public federal data; Census attribution retained"),
      "data/pep_source_manifest.csv", row.names = FALSE)
  }
  manifest <- read.csv("data/pep_source_manifest.csv")
  stopifnot(unname(tools::md5sum(destination)) == manifest$md5)
  destination
}

#' Assemble the July 1 series without mixing release vintages.
#' @param raw_file Cached API CSV.
#' @return State-year table for research backtesting, not current forecasts.
prepare_pep_audit <- function(raw_file) {
  raw_data <- read.csv(raw_file, colClasses = "character")
  result <- data.frame(state_fips = raw_data$state,
    state_name = raw_data$NAME,
    period = as.integer(raw_data$DATE_CODE) + 2007L,
    value = as.numeric(raw_data$HUEST), vintage = 2019L)
  result <- result[result$state_fips != "72", ]
  result <- result[order(result$state_fips, result$period), ]
  stopifnot(!anyDuplicated(result[c("state_fips", "period")]),
    length(unique(result$state_fips)) == 51,
    all(table(result$state_fips) == 10),
    all(is.finite(result$value)), all(result$value > 0),
    identical(sort(unique(result$period)), 2010:2019))
  result
}

#' Predict stock with transparent benchmark models.
#' @param training Consecutive annual observations, one state and vintage.
#' @param horizon Positive integer forecast horizon.
#' @param method Model identifier.
#' @return Stock forecast anchored to the last observation.
predict_baseline_audit <- function(training, horizon, method) {
  training <- training[order(training$period), ]
  stopifnot(all(diff(training$period) == 1), nrow(training) >= 5,
    length(unique(training$vintage)) == 1,
    length(unique(training$state_fips)) == 1,
    all(is.finite(training$value)), horizon >= 1,
    horizon == as.integer(horizon))
  last_value <- tail(training$value, 1)
  slope <- switch(method,
    no_change = 0,
    drift = (last_value - training$value[1]) / (nrow(training) - 1),
    recent_trend = unname(coef(lm(value ~ period,
      data = tail(training, 5)))["period"]),
    damped_trend = unname(coef(lm(value ~ period,
      data = tail(training, 5)))["period"]),
    stop("Unknown baseline method."))
  steps <- if (method == "damped_trend") {
    sum(0.9 ^ seq_len(horizon))
  } else horizon
  max(0, last_value + slope * steps)
}

#' Evaluate all states at each horizon on a fixed-vintage panel.
#' @param history Validated state-year housing series.
#' @return Errors for every model on identical origin-horizon pairs.
audit_baseline_models <- function(history) {
  methods <- c("no_change", "drift", "recent_trend", "damped_trend")
  results <- list()
  for (state_fips in unique(history$state_fips)) {
    local_history <- history[history$state_fips == state_fips, ]
    for (origin in local_history$period) {
      training <- local_history[local_history$period <= origin, ]
      if (nrow(training) < 5) next
      for (horizon in 1:5) {
        actual <- local_history$value[local_history$period == origin + horizon]
        if (length(actual) != 1) next
        for (method in methods) {
          prediction <- predict_baseline_audit(training, horizon, method)
          results[[length(results) + 1]] <- data.frame(state_fips,
            vintage = unique(training$vintage), origin, horizon, method,
            actual, prediction, error = actual - prediction,
            absolute_percent_error = abs(actual - prediction) / actual * 100,
            validation = "retrospective_fixed_vintage_not_real_time")
        }
      }
    }
  }
  do.call(rbind, results)
}
