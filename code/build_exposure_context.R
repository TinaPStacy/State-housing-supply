# Run from the repository root. Housing form is not legal zoning eligibility.

#' Retrieve and verify an ACS housing-form context table.
#' @param geography Census API geography clause for Pennsylvania.
#' @param file_stem Local cache name without extension.
#' @return Character data frame with original Census variable names.
read_exposure_context <- function(geography, file_stem) {
  variables <- c('NAME', paste0('B25024_', sprintf('%03d', 1:11), 'E'),
    paste0('B25024_', sprintf('%03d', 1:3), 'M'))
  source_url <- paste0('https://api.census.gov/data/2024/acs/acs5?get=',
    paste(variables, collapse = ','), geography)
  raw_path <- file.path('data/raw/exposure', paste0(file_stem, '.csv'))
  metadata_path <- sub('.csv$', '.metadata.csv', raw_path)
  dir.create(dirname(raw_path), recursive = TRUE, showWarnings = FALSE)
  if (!file.exists(raw_path)) {
    api_key <- Sys.getenv('CENSUS_API_KEY')
    request_url <- if (nzchar(api_key)) paste0(source_url, '&key=', api_key)
      else source_url
    response <- tryCatch(
      suppressWarnings(jsonlite::fromJSON(request_url)),
      error = function(error) stop('Census exposure request failed: ',
        source_url, call. = FALSE))
    # Retain columns when a state request returns only one observation.
    raw <- as.data.frame(response[-1, , drop = FALSE],
      stringsAsFactors = FALSE)
    names(raw) <- response[1, ]
    write.csv(raw, raw_path, row.names = FALSE)
    write.csv(data.frame(source_url = source_url,
      retrieved_utc = format(Sys.time(), tz = 'UTC', usetz = TRUE),
      csv_md5 = unname(tools::md5sum(raw_path)),
      rights = 'Public US Census federal statistical data'),
      metadata_path, row.names = FALSE)
  }
  metadata <- read.csv(metadata_path, stringsAsFactors = FALSE)
  stopifnot(metadata$source_url == source_url,
    unname(tools::md5sum(raw_path)) == metadata$csv_md5)
  read.csv(raw_path, colClasses = 'character', check.names = FALSE)
}

geographies <- list(
  state = '&for=state:42',
  county = '&for=county:*&in=state:42',
  municipality = paste0('&for=county%20subdivision:*',
    '&in=state:42&in=county:*'))
results <- lapply(names(geographies), function(level) {
  raw <- read_exposure_context(geographies[[level]],
    paste0('acs2024_5yr_pa_', level, '_B25024'))
  estimate_names <- paste0('B25024_', sprintf('%03d', 1:11), 'E')
  estimates <- as.data.frame(lapply(raw[estimate_names], as.numeric))
  stopifnot(all(raw$state == '42'),
    all(is.finite(as.matrix(estimates))), all(as.matrix(estimates) >= 0),
    all(rowSums(estimates[-1]) == estimates[[1]]))
  geo_id <- paste0(raw$state,
    if ('county' %in% names(raw)) raw$county else '',
    if ('county subdivision' %in% names(raw))
      raw[['county subdivision']] else '')
  stopifnot(!anyDuplicated(geo_id))
  data.frame(geography_level = level, geo_id = geo_id, name = raw$NAME,
    acs_end_year = 2024, acs_period = '2020-2024',
    total_homes = estimates[[1]], detached_homes = estimates[[2]],
    attached_homes = estimates[[3]],
    single_unit_homes = estimates[[2]] + estimates[[3]],
    total_moe_90 = as.numeric(raw$B25024_001M),
    detached_moe_90 = as.numeric(raw$B25024_002M),
    attached_moe_90 = as.numeric(raw$B25024_003M),
    legal_eligibility_status = 'not_measured_by_acs',
    source = 'ACS 2024 five-year B25024')
})
result <- do.call(rbind, results)
stopifnot(sum(result$geography_level == 'state') == 1,
  sum(result$geography_level == 'county') == 67,
  !anyDuplicated(result[c('geography_level', 'geo_id')]))
dir.create('data/cleaned', recursive = TRUE, showWarnings = FALSE)
write.csv(result, 'data/cleaned/pa_exposure_housing_context.csv',
  row.names = FALSE)
print(result[result$geography_level == 'state', ])
print(table(result$geography_level))
