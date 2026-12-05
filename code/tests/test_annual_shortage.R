source('code/R/annual_shortage.R')
benchmark <- list(year = 2000, state_fips = '42', stock = 120,
  occupied = 100, vacant = 20, seasonal = 10,
  population = matrix(c(100, 100), nrow = 1),
  householders = matrix(c(40, 60), nrow = 1))
identity <- estimate_annual_shortage(benchmark, benchmark)
stopifnot(abs(identity$signed_gap) < 1e-10)
current <- benchmark
current$year <- 2024
current$population <- matrix(c(150, 50), nrow = 1)
current$occupied <- 80
current$stock <- 100
result <- estimate_annual_shortage(current, benchmark)
# Age adjustment yields 90 households, requiring 99 year-round + 10 seasonal.
stopifnot(result$historical_households == 90,
  abs(result$shortage - 9) < 1e-10,
  result$lower < result$shortage, result$upper > result$shortage)
current$seasonal <- 15
current$stock <- 105
current$vacant <- 25
stopifnot(abs(estimate_annual_shortage(current, benchmark)$shortage - 9) < 1e-10)
current$occupied <- 110
current$stock <- 150
current$vacant <- 40
result <- estimate_annual_shortage(current, benchmark)
stopifnot(result$potential_households == 110, result$shortage == 0,
  result$signed_gap < 0)
panel <- read.csv('output/publication/state_shortages.csv',
  colClasses = c(state_fips = 'character'))
stopifnot(nrow(panel) == 714, length(unique(panel$state_fips)) == 51,
  !any(panel$period == 2020), !anyDuplicated(panel[c('state_fips', 'period')]),
  all(is.finite(panel$shortage)), all(panel$shortage >= 0),
  all(abs(panel$shortage - pmax(0,
    panel$required_stock - panel$observed_stock)) < 1e-6))
message('Annual shortage accounting and panel checks passed.')
