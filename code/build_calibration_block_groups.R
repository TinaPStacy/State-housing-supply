.libPaths(c('renv/library', .libPaths()))
source('code/R/calibration_data.R')
source('code/R/shortage_data.R')

variables <- c('NAME', 'B25024_001E', 'B25024_002E', 'B25024_003E',
  'B25034_001E', 'B25034_002E', 'B25034_003E', 'B25034_004E')
source_url <- paste0('https://api.census.gov/data/2024/acs/acs5?get=',
  paste(variables, collapse = ','),
  '&for=block%20group:*&in=state:42&in=county:*&in=tract:*')
reader <- function(source_url) {
  response <- read_shortage_api(source_url)
  stopifnot(is.matrix(response), nrow(response) > 1)
  result <- as.data.frame(response[-1, , drop = FALSE],
    stringsAsFactors = FALSE)
  names(result) <- response[1, ]
  result
}
raw <- cache_calibration_table('acs2024_pa_block_groups.csv', source_url,
  reader, 'ACS 2024 five-year B25024 and B25034, PA block groups',
  'Public US Census federal statistical data; attribution retained')
raw$geoid <- paste0(raw$state, raw$county, raw$tract, raw[['block group']])
stopifnot(all(raw$state == '42'), !anyDuplicated(raw$geoid))
for (variable in variables[-1]) {
  raw[[variable]] <- as.numeric(raw[[variable]])
  stopifnot(!anyNA(raw[[variable]]), all(raw[[variable]] >= 0))
}
stopifnot(all(raw$B25024_001E == raw$B25034_001E),
  all(raw$B25034_002E + raw$B25034_003E + raw$B25034_004E <=
    raw$B25034_001E))
dir.create('data/cleaned', recursive = TRUE, showWarnings = FALSE)
write.csv(raw, 'data/cleaned/pa_calibration_block_groups.csv',
  row.names = FALSE)
cat('Block groups:', nrow(raw), '\n')
cat('State housing units:', sum(raw$B25024_001E), '\n')
cat('Homes built 2010 or later:',
  sum(raw$B25034_002E + raw$B25034_003E), '\n')
