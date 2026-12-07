.libPaths(c('renv/library', .libPaths()))
source('code/R/calibration_data.R')
source('code/R/national_data.R')
source('code/R/shortage_data.R')

read_puma_stock <- function(source_url) {
  values <- read_shortage_api(source_url)
  result <- as.data.frame(values[-1, , drop = FALSE])
  names(result) <- values[1, ]
  result
}
fields <- 'NAME,B25002_001E,B25002_002E,B25004_006E'
geography <- '&for=public%20use%20microdata%20area:*&in=state:*'
cache <- cache_national_table('acs2024_puma_stock.csv', paste0(
  'https://api.census.gov/data/2024/acs/acs1?get=', fields, geography),
  read_puma_stock, 'Public Census Bureau ACS data')
stopifnot(nrow(cache) > 2000)
fallback <- cache_national_table('acs2024_fiveyear_puma_stock.csv', paste0(
  'https://api.census.gov/data/2024/acs/acs5?get=', fields, geography),
  read_puma_stock, 'Public Census Bureau ACS data')
stopifnot(nrow(fallback) > 2000)
