.libPaths(c('renv/library', .libPaths()))
source('code/R/calibration_data.R')

# The public FRED CSV query exposes the Census monthly, unadjusted series.
# Keep monthly observations distinct from separately revised annual BPS data.
source_url <- public_query_url(
  'https://fred.stlouisfed.org/graph/fredgraph.csv',
  list(id = 'PABPPRIV', cosd = '2010-01-01', coed = '2026-10-31'))
reader <- function(source_url) {
  response <- curl::curl_fetch_memory(source_url)
  if (response$status_code != 200) stop('FRED CSV request failed.')
  result <- read.csv(text = rawToChar(response$content),
    colClasses = 'character', check.names = FALSE)
  stopifnot(all(c('observation_date', 'PABPPRIV') %in% names(result)))
  result
}
raw <- cache_calibration_table('fred_pa_monthly_permits.csv', source_url,
  reader, 'Census BPS via FRED PABPPRIV, monthly units, not adjusted',
  'Public domain: citation requested; Census source, FRED distribution')
permits <- data.frame(date = as.Date(raw$observation_date),
  year = as.integer(substr(raw$observation_date, 1, 4)),
  units = suppressWarnings(as.numeric(raw$PABPPRIV)))
stopifnot(!anyDuplicated(permits$date), !anyNA(permits),
  all(permits$units >= 0))
annual <- aggregate(units ~ year, permits, sum)
annual$months_observed <- as.integer(table(permits$year)[
  as.character(annual$year)])
annual$period_status <- ifelse(annual$months_observed == 12,
  'complete_year_sum_of_monthly_observations', 'partial_year_not_annualized')
annual$source_series <- 'Census BPS via FRED PABPPRIV'
dir.create('data/cleaned', recursive = TRUE, showWarnings = FALSE)
write.csv(annual, 'data/cleaned/pa_permits_annual.csv', row.names = FALSE)
print(tail(annual, 7))
