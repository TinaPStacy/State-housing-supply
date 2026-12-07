.libPaths(c('renv/library', .libPaths()))
source('code/R/calibration_data.R')
source('code/R/national_data.R')
lookup <- read.csv('data/state_lookup.csv', colClasses = 'character')
lookup$postal <- state.abb[match(lookup$state_name, state.name)]
lookup$postal[lookup$state_fips == '11'] <- 'DC'
stopifnot(!anyNA(lookup$postal), nrow(lookup) == 51)
lookup$series <- paste0(lookup$postal, 'BPPRIV')
reader <- function(source_url) {
  response <- curl::curl_fetch_memory(source_url)
  stopifnot(response$status_code == 200)
  read.csv(text = rawToChar(response$content), colClasses = 'character',
    check.names = FALSE)
}
records <- list()
for (batch in split(seq_len(nrow(lookup)),
    ceiling(seq_len(nrow(lookup)) / 8))) {
  source_url <- public_query_url(
    'https://fred.stlouisfed.org/graph/fredgraph.csv',
    list(id = paste(lookup$series[batch], collapse = ','),
      cosd = '2023-01-01', coed = '2025-12-31'))
  raw <- cache_national_table(sprintf('permits/batch_%02d.csv', min(batch)),
    source_url, reader,
    'Public Census BPS through FRED; public domain, citation requested')
  stopifnot(all(c('observation_date', lookup$series[batch]) %in% names(raw)))
  for (index in batch) {
    row <- data.frame(state_fips = lookup$state_fips[index],
      series_id = lookup$series[index],
      year = as.integer(substr(raw$observation_date, 1, 4)),
      units = suppressWarnings(as.numeric(raw[[lookup$series[index]]])))
    row <- row[row$year %in% 2023:2025, ]
    stopifnot(nrow(row) == 36, !anyNA(row$units), all(row$units >= 0))
    annual <- aggregate(units ~ state_fips + series_id + year, row, sum)
    annual$months_observed <- 12L
    records[[length(records) + 1]] <- annual
  }
}
result <- do.call(rbind, records)
stopifnot(nrow(result) == 51 * 3,
  !anyDuplicated(result[c('state_fips', 'year')]))
dir.create('data/cleaned/national', recursive = TRUE, showWarnings = FALSE)
write.csv(result, 'data/cleaned/national/permits_annual.csv', row.names = FALSE)
cat('Annual private permit flows verified for all 51 jurisdictions.\n')
