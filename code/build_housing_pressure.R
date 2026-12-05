# Reproducible ACS renter cost burden; not a housing-shortage estimator.
variables <- paste0('B25070_', sprintf('%03d', c(1, 7:11)), 'E')
source_url <- paste0('https://api.census.gov/data/2024/acs/acs1?get=NAME,',
  paste(variables, collapse = ','), '&for=state:*')
raw_path <- 'data/raw/acs2024_state_rent_burden.csv'
metadata_path <- 'data/raw/acs2024_state_rent_burden.metadata.csv'
if (!file.exists(raw_path)) {
  api_key <- Sys.getenv('CENSUS_API_KEY')
  request_url <- if (nzchar(api_key)) paste0(source_url, '&key=', api_key)
    else source_url
  response <- tryCatch(suppressWarnings(jsonlite::fromJSON(request_url)),
    error = function(error) stop('Census download failed; check API access.'))
  raw <- as.data.frame(response[-1, ], stringsAsFactors = FALSE)
  names(raw) <- response[1, ]
  write.csv(raw, raw_path, row.names = FALSE)
  write.csv(data.frame(source_url = source_url,
    retrieved_utc = format(Sys.time(), tz = 'UTC', usetz = TRUE),
    csv_md5 = unname(tools::md5sum(raw_path)),
    rights = 'Public US Census federal government data'),
    metadata_path, row.names = FALSE)
}
stopifnot(unname(tools::md5sum(raw_path)) ==
  read.csv(metadata_path)$csv_md5)
raw <- read.csv(raw_path, colClasses = 'character')
raw <- raw[raw$state != '72', ]
for (variable in variables) raw[[variable]] <- as.numeric(raw[[variable]])
stopifnot(nrow(raw) == 51, !anyDuplicated(raw$state),
  all(is.finite(as.matrix(raw[variables]))),
  all(as.matrix(raw[variables]) >= 0))
# B25070_011E is not computed. Exclude it from the denominator.
denominator <- raw$B25070_001E - raw$B25070_011E
burdened <- rowSums(raw[paste0('B25070_', sprintf('%03d', 7:10), 'E')])
stopifnot(all(denominator > 0), all(burdened <= denominator))
result <- data.frame(state_fips = raw$state, year = 2024,
  renters_with_ratio = denominator, renters_30_percent_or_more = burdened,
  rent_burden_percent = 100 * burdened / denominator,
  source = 'ACS 2024 one-year B25070',
  note = 'Cash-rent households with computed ratio; survey estimate')
national <- result[1, ]
national$state_fips <- '00'
national$renters_with_ratio <- sum(denominator)
national$renters_30_percent_or_more <- sum(burdened)
national$rent_burden_percent <- 100 * sum(burdened) / sum(denominator)
result <- rbind(national, result)
for (destination in c('output/publication', 'code/app/static/data')) {
  write.csv(result, file.path(destination, 'housing_pressure.csv'),
    row.names = FALSE)
}
print(result[result$state_fips %in% c('00', '42'), ])
