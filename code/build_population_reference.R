source('code/R/housing_tables.R')
source('code/R/population_reference.R')
source('code/download_housing_tables.R')
lookup <- read.csv('data/state_lookup.csv', colClasses = 'character')
housing <- read_housing_table('data/raw/NST-EST2025-HU.csv',
  2020:2025, 2025L, lookup)$panel
population_files <- download_population()
reference <- build_population_reference(housing, population_files[1])
publish_population_reference(reference)
print(reference[reference$state_fips == '42' & reference$period == 2025,
  c('housing_units', 'reference_stock', 'gap_units', 'gap_percent')])
