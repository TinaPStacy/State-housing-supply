# Run from the repository root. No housing outcomes enter peer selection.
source('code/R/population_reference.R')
population_path <- download_population()[1]
income_path <- 'data/raw/acs2019_state_income.csv'
source_url <- paste0('https://api.census.gov/data/2019/acs/acs1',
  '?get=NAME,B19301_001E&for=state:*')
if (!file.exists(income_path)) {
  api_key <- Sys.getenv('CENSUS_API_KEY')
  request_url <- if (nzchar(api_key)) {
    paste0(source_url, '&key=', api_key)
  } else source_url
  response <- tryCatch(suppressWarnings(jsonlite::fromJSON(request_url)),
    error = function(error) stop('Census download failed; check API access.'))
  income <- as.data.frame(response[-1, ], stringsAsFactors = FALSE)
  names(income) <- response[1, ]
  write.csv(income, income_path, row.names = FALSE)
  write.csv(data.frame(source_url = source_url,
    retrieved_utc = format(Sys.time(), tz = 'UTC', usetz = TRUE),
    csv_md5 = unname(tools::md5sum(income_path)),
    rights = 'Public US Census federal government data'),
    'data/raw/acs2019_state_income.metadata.csv', row.names = FALSE)
}
metadata <- read.csv('data/raw/acs2019_state_income.metadata.csv')
stopifnot(unname(tools::md5sum(income_path)) == metadata$csv_md5)
income <- read.csv(income_path, colClasses = 'character')
population <- read.csv(population_path, colClasses = 'character')
population <- population[population$SUMLEV == '040' &
  population$STATE != '72', ]
population$income <- as.numeric(income$B19301_001E[
  match(population$STATE, income$state)])
population$population <- as.numeric(population$POPESTIMATE2020)
stopifnot(nrow(population) == 51, !anyDuplicated(population$STATE),
  all(is.finite(population$income)), all(population$income > 0))
# Standardize logs across all 50 states and DC. A region mismatch adds one
# squared standardized-distance unit. Four nearest peers, FIPS breaks ties.
population$z_population <- as.numeric(scale(log(population$population)))
population$z_income <- as.numeric(scale(log(population$income)))
peers <- do.call(rbind, lapply(seq_len(nrow(population)), function(index) {
  target <- population[index, ]
  candidates <- population[population$STATE != target$STATE, ]
  candidates$distance <- sqrt(
    (candidates$z_population - target$z_population)^2 +
    (candidates$z_income - target$z_income)^2 +
    as.numeric(candidates$REGION != target$REGION))
  candidates <- candidates[order(candidates$distance, candidates$STATE), ]
  candidates <- head(candidates, 4)
  data.frame(state_fips = target$STATE, peer_fips = candidates$STATE,
    peer_name = candidates$NAME, rank = 1:4,
    distance = candidates$distance, region = candidates$REGION,
    same_region = candidates$REGION == target$REGION,
    population_2020 = candidates$population,
    income_per_capita_2019 = candidates$income)
}))
stopifnot(nrow(peers) == 204, all(table(peers$state_fips) == 4),
  all(peers$state_fips != peers$peer_fips),
  !anyDuplicated(peers[c('state_fips', 'peer_fips')]))
for (destination in c('output/publication', 'code/app/static/data')) {
  write.csv(peers, file.path(destination, 'peer_states.csv'),
    row.names = FALSE)
}
print(peers[peers$state_fips == '42', ])
