#' Retrieve annual, nonoverlapping ACS housing-unit estimates.
#' @param years Fixed release vintages; 2020 lacks standard ACS 1-year data.
#' @param raw_directory Destination for unmodified tabular API responses.
#' @return Paths to cached CSV responses, one per vintage.
pull_census_history <- function(
  years = setdiff(2005:2024, 2020), raw_directory = "data/raw"
) {
  dir.create(raw_directory, recursive = TRUE, showWarnings = FALSE)
  api_key <- Sys.getenv("CENSUS_API_KEY")
  files <- character()
  for (year in years) {
    destination <- file.path(raw_directory, paste0("acs1_", year, ".csv"))
    if (!file.exists(destination)) {
      if (!nzchar(api_key)) {
        stop("Set CENSUS_API_KEY in the ignored .Renviron file.")
      }
      endpoint <- paste0("https://api.census.gov/data/", year,
        "/acs/acs1?get=NAME,B25001_001E,B25001_001M&for=state:*")
      # Suppress network messages so a credential-bearing URL is never logged.
      response <- tryCatch(suppressWarnings(jsonlite::fromJSON(
        paste0(endpoint, "&key=", api_key)
      )), error = function(error) NULL)
      if (is.null(response) || !is.matrix(response)) {
        stop(paste("Census request failed for", year,
          "Check the key and network; no partial response was saved."))
      }
      column_names <- response[1, ]
      raw_table <- as.data.frame(response[-1, , drop = FALSE])
      names(raw_table) <- column_names
      write.csv(raw_table, destination, row.names = FALSE, na = "")
      message("Saved Census vintage ", year)
    }
    files <- c(files, destination)
  }
  files
}

#' Validate and assemble the historical stock series.
#' @param raw_files CSV paths returned by pull_census_history.
#' @return A state-year table, including source and measurement metadata.
prepare_history <- function(raw_files) {
  history <- do.call(rbind, lapply(raw_files, function(raw_file) {
    raw_table <- read.csv(raw_file, colClasses = "character")
    year <- as.integer(sub(".*acs1_([0-9]+).csv", "\\1", raw_file))
    data.frame(
      state_fips = sprintf("%02d", as.integer(raw_table$state)),
      state_name = raw_table$NAME, period = year,
      value = as.numeric(raw_table$B25001_001E),
      margin_of_error = as.numeric(raw_table$B25001_001M),
      outcome = "housing_units", source = paste0("Census ACS 1-year ", year),
      quality_flag = "controlled_estimate_mixed_vintage",
      stringsAsFactors = FALSE
    )
  }))
  history <- history[history$state_fips != "72", ]
  stopifnot(!anyDuplicated(history[c("state_fips", "period")]))
  stopifnot(all(is.finite(history$value)), all(history$value > 0))
  history[order(history$state_fips, history$period), ]
}
