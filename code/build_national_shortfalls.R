.libPaths(c('renv/library', .libPaths()))
source('code/R/national_headship_model.R')

output_directory <- 'output/national'
lookup <- read.csv('data/state_lookup.csv', colClasses = 'character')
read_table <- function(path) {
  read.csv(path, colClasses = c(state = 'character'), check.names = FALSE)
}
coefficients <- read.csv(file.path(output_directory,
  'headship_coefficients.csv'))
results <- list()

for (year in c(2000, 2024)) {
  prefix <- if (year == 2000) '2000_dec_sf1_' else '2024_acs_acs1_'
  tables <- if (year == 2000) c('H003', 'H005') else c('B25002', 'B25004')
  stock <- read_table(paste0('data/raw/shortage/', prefix, tables[1], '.csv'))
  vacancy <- read_table(paste0('data/raw/shortage/', prefix, tables[2], '.csv'))
  fields <- if (year == 2000) c('H003001', 'H003002', 'H005005') else
    c('B25002_001E', 'B25002_002E', 'B25004_006E')
  areas <- read.csv(file.path(output_directory,
    paste0('headship_areas_', year, '.csv')),
    colClasses = c(state_fips = 'character', puma = 'character'))
  for (specification in unique(coefficients$specification)) {
    selected <- coefficients[coefficients$year == year &
      coefficients$specification == specification, ]
    beta <- setNames(selected$coefficient, selected$term)
    stopifnot(is.finite(beta['log_rent']), beta['log_rent'] < 0)
    intercepts <- read.csv(file.path(output_directory,
      paste0('headship_intercepts_', year, '_', specification, '.csv')),
      colClasses = c(state_fips = 'character'))
    for (state_fips in lookup$state_fips) {
      local <- areas[areas$state_fips == state_fips, ]
      cells <- data.table::fread(paste0('data/cleaned/national/headship/',
        year, '_', state_fips, '_cells.csv'), data.table = FALSE,
        colClasses = list(character = 'puma'))
      area_index <- match(cells$puma, local$puma)
      cells$log_rent <- local$log_rent[area_index]
      design <- national_headship_design(cells,
        specification == 'demographic_controls')
      intercept <- intercepts$intercept[match(state_fips,
        intercepts$state_fips)]
      score <- as.numeric(design %*% beta[colnames(design)]) + intercept
      total <- stock[[fields[1]]][match(state_fips, stock$state)]
      occupied <- stock[[fields[2]]][match(state_fips, stock$state)]
      seasonal <- vacancy[[fields[3]]][match(state_fips, vacancy$state)]
      reconciliation <- occupied / sum(cells$householders)
      stopifnot(all(is.finite(c(score, reconciliation, total, seasonal))),
        reconciliation > 0.85, reconciliation < 1.15,
        occupied > 0, seasonal >= 0, occupied + seasonal <= total)
      for (rent_percentile in c(10, 25, 50)) {
        target <- local[[paste0('target_log_rent_p', rent_percentile)]]
        change <- plogis(score + beta['log_rent'] *
          (target[area_index] - cells$log_rent)) - plogis(score)
        additional_households <- sum(cells$population * change) *
          reconciliation
        stopifnot(is.finite(additional_households),
          additional_households >= -1e-8)
        vacancy_target <- c(0.04, 0.05, 0.06)
        required <- (occupied + additional_households) /
          (1 - vacancy_target) + seasonal
        results[[length(results) + 1L]] <- data.frame(year, state_fips,
          specification, rent_percentile, vacancy_target, total, occupied,
          seasonal, reconciliation, additional_households,
          required_homes = required, signed_gap = required - total,
          shortfall = pmax(0, required - total))
      }
    }
  }
}

results <- do.call(rbind, results)
stopifnot(nrow(results) == 1836, !anyDuplicated(results[1:5]))
write.csv(results, file.path(output_directory, 'state_shortfalls.csv'),
  row.names = FALSE)
