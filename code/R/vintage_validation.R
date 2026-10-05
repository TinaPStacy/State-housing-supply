#' Archive an earlier Census housing release for forecast validation.
#' @param vintage Integer release vintage from 2014 through 2018.
#' @return Long state-year data with one internally consistent vintage.
pull_historical_vintage <- function(vintage) {
  stopifnot(vintage %in% 2014:2018)
  date_field <- if (vintage < 2018) "DATE_" else "DATE_CODE"
  name_field <- if (vintage == 2014) "STNAME" else "GEONAME"
  endpoint <- paste0("https://api.census.gov/data/", vintage,
    "/pep/housing?get=", name_field, ",HUEST,", date_field,
    "&for=state:*&", date_field, "=3:", vintage - 2007)
  destination <- paste0("data/raw/pep_housing_", vintage, ".csv")
  metadata_path <- sub(".csv$", ".metadata.csv", destination)
  if (!file.exists(destination)) {
    api_key <- Sys.getenv("CENSUS_API_KEY")
    if (!nzchar(api_key)) stop("CENSUS_API_KEY is required.")
    prior_timeout <- getOption("timeout")
    on.exit(options(timeout = prior_timeout))
    options(timeout = 60)
    response <- NULL
    for (attempt in 1:3) {
      response <- tryCatch(suppressWarnings(jsonlite::fromJSON(
        paste0(endpoint, "&key=", api_key))), error = function(error) NULL)
      if (is.matrix(response)) break
    }
    if (!is.matrix(response)) stop(paste("API failed for vintage", vintage))
    raw_data <- as.data.frame(response[-1, , drop = FALSE])
    names(raw_data) <- response[1, ]
    write.csv(raw_data, destination, row.names = FALSE)
    write.csv(data.frame(source_url = endpoint, vintage,
      retrieved_date = as.character(Sys.Date()),
      csv_md5 = unname(tools::md5sum(destination))),
      metadata_path, row.names = FALSE)
  }
  metadata <- read.csv(metadata_path)
  stopifnot(unname(tools::md5sum(destination)) == metadata$csv_md5)
  raw_data <- read.csv(destination, colClasses = "character")
  panel <- data.frame(state_fips = raw_data$state,
    state_name = raw_data[[name_field]],
    period = as.integer(raw_data[[date_field]]) + 2007L,
    value = as.numeric(raw_data$HUEST), vintage)
  panel <- panel[panel$state_fips != "72", ]
  panel <- panel[order(panel$state_fips, panel$period), ]
  stopifnot(length(unique(panel$state_fips)) == 51,
    !anyDuplicated(panel[c("state_fips", "period")]),
    all(table(panel$state_fips) == vintage - 2009),
    all(is.finite(panel$value)), all(panel$value > 0),
    identical(sort(unique(panel$period)), 2010:as.integer(vintage)))
  panel
}

#' Evaluate historical forecasts and separate benchmark revisions.
#' @param training_panel Stacked archived-vintage state histories.
#' @param revised_panel Later revised outcomes for the same decade.
#' @return Forecast errors in levels and changes with explicit vintages.
validate_archived_forecasts <- function(training_panel, revised_panel) {
  methods <- c("no_change", "drift", "recent_trend", "damped_trend")
  results <- list()
  for (vintage in sort(unique(training_panel$vintage))) {
    for (state_fips in unique(training_panel$state_fips)) {
      training <- training_panel[training_panel$vintage == vintage &
        training_panel$state_fips == state_fips, ]
      if (nrow(training) < 5) next
      training <- training[order(training$period), ]
      origin <- max(training$period)
      reference <- revised_panel[revised_panel$state_fips == state_fips, ]
      revised_origin <- reference$value[reference$period == origin]
      stopifnot(length(revised_origin) == 1)
      origin_value <- tail(training$value, 1)
      for (horizon in 1:5) {
        actual <- reference$value[reference$period == origin + horizon]
        if (length(actual) != 1) next
        for (method in methods) {
          prediction <- predict_baseline_audit(training, horizon, method)
          growth_error <- (actual - revised_origin) -
            (prediction - origin_value)
          results[[length(results) + 1]] <- data.frame(state_fips,
            training_vintage = vintage, evaluation_vintage = 2020L,
            origin, horizon, target_year = origin + horizon, method,
            origin_value, revised_origin, actual, prediction,
            level_error = actual - prediction,
            origin_revision = revised_origin - origin_value,
            growth_error,
            growth_absolute_percent_error = abs(growth_error) / actual * 100,
            status = "vintage_conditioned_release_lag_not_modeled")
        }
      }
    }
  }
  do.call(rbind, results)
}
