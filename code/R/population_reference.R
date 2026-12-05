#' Download the fixed Vintage 2025 population file with a cache checksum.
#' @return Paths to the raw CSV and metadata CSV.
download_population <- function() {
  destination <- 'data/raw/NST-EST2025-ALLDATA.csv'
  metadata_path <- 'data/raw/NST-EST2025-ALLDATA.metadata.csv'
  source_url <- paste0('https://www2.census.gov/programs-surveys/',
    'popest/datasets/2020-2025/state/totals/NST-EST2025-ALLDATA.csv')
  if (!file.exists(destination)) {
    temporary <- tempfile(fileext = '.csv')
    on.exit(unlink(temporary), add = TRUE)
    download.file(source_url, temporary, mode = 'wb', quiet = TRUE)
    check <- read.csv(temporary)
    stopifnot(all(paste0('POPESTIMATE', 2020:2025) %in% names(check)))
    stopifnot(file.copy(temporary, destination))
    write.csv(data.frame(source_url = source_url,
      source_filename = basename(destination),
      retrieved_utc = format(Sys.time(), tz = 'UTC', usetz = TRUE),
      csv_md5 = unname(tools::md5sum(destination)),
      rights = 'US Census public data; federal government public domain'),
      metadata_path, row.names = FALSE)
  }
  metadata <- read.csv(metadata_path)
  stopifnot(unname(tools::md5sum(destination)) == metadata$csv_md5)
  c(destination, metadata_path)
}

#' Compare housing stock with the national housing-per-resident rate.
#' @param history State housing panel, including period, value, and vintage.
#' @param population_path Raw Census Vintage 2025 CSV.
#' @return One row per state and year, 2020 through 2025.
build_population_reference <- function(history, population_path) {
  raw <- read.csv(population_path, colClasses = 'character')
  states <- raw[raw$SUMLEV == '040' & raw$STATE != '72', ]
  national <- raw[raw$SUMLEV == '010', ]
  stopifnot(nrow(states) == 51, nrow(national) == 1,
    !anyDuplicated(states$STATE))
  result <- lapply(2020:2025, function(year) {
    housing <- history[history$period == year, ]
    stopifnot(nrow(housing) == 51, !anyDuplicated(housing$state_fips),
      all(housing$vintage == 2025))
    index <- match(housing$state_fips, states$STATE)
    stopifnot(!anyNA(index))
    population <- as.numeric(states[[paste0('POPESTIMATE', year)]][index])
    national_population <- as.numeric(national[[paste0('POPESTIMATE', year)]])
    stopifnot(all(is.finite(population)), all(population > 0),
      sum(population) == national_population,
      all(is.finite(housing$value)), all(housing$value > 0))
    national_housing <- sum(housing$value)
    reference <- population * national_housing / national_population
    # Equal weight for each of the 50 states; DC is not in the percentile.
    state_rates <- housing$value / population
    percentile_rate <- unname(quantile(
      state_rates[housing$state_fips != '11'], 0.9, type = 7))
    gap <- housing$value - reference
    data.frame(state_fips = housing$state_fips, period = year,
      housing_units = housing$value, population = population,
      national_housing_units = national_housing,
      national_population = national_population,
      reference_stock = reference, gap_units = gap,
      percentile_90_rate = percentile_rate,
      percentile_90_stock = population * percentile_rate,
      gap_percent = 100 * gap / reference,
      reference_date = paste0(year, '-07-01'), vintage = 2025,
      comparison_type = 'national_per_resident_not_housing_need')
  })
  result <- do.call(rbind, result)
  result[order(result$state_fips, result$period), ]
}

#' Publish the descriptive reference independently of causal projections.
#' @param reference Validated reference table.
#' @return Published CSV paths.
publish_population_reference <- function(reference) {
  destinations <- c('output/publication/population_reference.csv',
    'code/app/static/data/population_reference.csv')
  for (destination in destinations) {
    write.csv(reference, destination, row.names = FALSE)
  }
  destinations
}
