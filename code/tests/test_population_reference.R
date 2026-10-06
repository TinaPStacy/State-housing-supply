source('code/R/population_reference.R')
source('code/R/housing_tables.R')
lookup <- read.csv('data/state_lookup.csv', colClasses = 'character')
housing <- read_housing_table('data/raw/NST-EST2025-HU.csv',
  2020:2025, 2025L, lookup)$panel
result <- build_population_reference(housing,
  'data/raw/NST-EST2025-ALLDATA.csv')
stopifnot(nrow(result) == 306,
  all(abs(aggregate(gap_units ~ period, result, sum)$gap_units) < 0.001))
bad <- rbind(housing, housing[1, ])
stopifnot(inherits(try(build_population_reference(bad,
  'data/raw/NST-EST2025-ALLDATA.csv'), silent = TRUE), 'try-error'))
cat('Population reference tests passed.\n')
