.libPaths(c('renv/library', .libPaths()))
source('code/R/pums_records.R')
manifest <- read.csv('data/raw/national/pums2000_manifest.csv',
  colClasses = 'character')
layout <- read.csv('data/pums2000_layout.csv')
stopifnot(nrow(manifest) == 51, !anyNA(manifest$state_fips))
for (index in seq_len(nrow(manifest))) {
  row <- manifest[index, ]
  parse_national_pums(row$local_path, row$state_fips, layout,
    'data/cleaned/national/pums2000')
  cat('2000 CSV records verified:', row$state_fips, '\n')
  gc(verbose = FALSE)
}
