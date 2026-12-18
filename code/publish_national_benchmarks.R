read_output <- function(name) {
  read.csv(file.path('output/national', paste0(name, '.csv')),
    colClasses = c(state_fips = 'character'))
}
destination <- 'code/app/static/data'
stopifnot(file.copy('data/additional_benchmark_parameters.csv', destination,
  overwrite = TRUE))
stopifnot(all(file.copy(file.path('data', c('parking_benchmark_parameters.csv',
  'parking_recent_housing_mix.csv')), destination, overwrite = TRUE)))
shortfalls <- read_output('state_shortfalls')
peers <- read_output('peer_shortfalls')
paths <- read_output('benchmark_paths')
exposure <- read_output('benchmark_exposure')
existing <- read_output('existing_state_reforms')
stopifnot(nrow(shortfalls) == 1836, nrow(peers) == 102,
  nrow(paths) == 4500, nrow(exposure) == 50,
  all(is.finite(paths$additional_net_homes)),
  all(paths$additional_net_homes >= 0))
tables <- list(national_shortfalls = shortfalls, national_peer_shortfalls = peers,
  national_benchmark_paths = paths, national_benchmark_exposure = exposure,
  existing_state_reforms = existing)
for (name in names(tables)) {
  write.csv(tables[[name]], file.path(destination, paste0(name, '.csv')),
    row.names = FALSE)
}
source('code/build_national_reform_summary.R', local = new.env())
