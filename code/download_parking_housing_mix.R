.libPaths(c('renv/library', .libPaths()))
source('code/R/national_data.R')
source('code/R/shortage_data.R')

total_fields <- c(3, 46)
multifamily_fields <- c(5:8, 48:51)
fields <- sprintf('B25127_%03dE', c(total_fields, multifamily_fields))
url <- paste0('https://api.census.gov/data/2024/acs/acs5?get=',
  paste(fields, collapse = ','), '&for=state:*')
read_table <- function(url) {
  response <- read_shortage_api(url)
  rows <- as.data.frame(response[-1, , drop = FALSE])
  names(rows) <- response[1, ]
  rows
}
raw <- cache_national_table('acs2024_recent_housing_mix.csv', url,
  read_table, 'Public Census Bureau ACS detailed table B25127')
lookup <- read.csv('data/state_lookup.csv', colClasses = 'character')
rows <- raw[match(lookup$state_fips, raw$state), ]
rows[fields] <- lapply(rows[fields], as.numeric)
total <- rowSums(rows[fields[1:2]])
multifamily <- rowSums(rows[fields[-(1:2)]])
stopifnot(all(as.matrix(rows[fields]) >= 0), all(total > 0),
  all(multifamily <= total))
write.csv(data.frame(state_fips = lookup$state_fips, total, multifamily,
  multifamily_share = multifamily / total),
  'data/parking_recent_housing_mix.csv', row.names = FALSE)
