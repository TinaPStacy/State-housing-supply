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
local_results <- list()
local_stock <- read.csv('data/raw/national/acs2024_puma_stock.csv',
  colClasses = 'character', check.names = FALSE)
stock_fallback <- read.csv(
  'data/raw/national/acs2024_fiveyear_puma_stock.csv',
  colClasses = 'character', check.names = FALSE)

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
      if (year == 2000) {
        housing <- data.table::fread(paste0('data/cleaned/national/pums2000/',
          'pums2000_', state_fips, '_housing.csv'),
          colClasses = list(character = 'puma'), select = c('puma',
            'unit_type', 'weight', 'persons', 'vacancy_status'))
        counts <- housing[unit_type == 0, .(
          occupied = sum(weight[persons > 0]),
          seasonal = sum(weight[which(vacancy_status == 4)]),
          other = sum(weight[persons == 0]) -
            sum(weight[which(vacancy_status == 4)])),
          by = puma]
      } else {
        rows <- local_stock[local_stock$state == state_fips, ]
        counts <- data.frame(puma = rows[['public use microdata area']],
          occupied = as.numeric(rows$B25002_002E),
          seasonal = as.numeric(rows$B25004_006E))
        vacant <- as.numeric(rows$B25002_001E) - counts$occupied
        fallback <- stock_fallback[stock_fallback$state == state_fips, ]
        fallback <- fallback[match(counts$puma,
          fallback[['public use microdata area']]), ]
        fallback_vacancy <- as.numeric(fallback$B25002_001E) -
          as.numeric(fallback$B25002_002E)
        missing <- !is.finite(counts$seasonal) | counts$seasonal < 0
        share <- as.numeric(fallback$B25004_006E) / fallback_vacancy
        counts$seasonal[missing] <- vacant[missing] * share[missing]
        counts$other <- vacant - counts$seasonal
      }
      stopifnot(!anyDuplicated(counts$puma),
        setequal(counts$puma, local$puma))
      counts <- counts[match(local$puma, counts$puma), ]
      counts <- as.matrix(as.data.frame(counts)[c('occupied', 'seasonal',
        'other')])
      if (any(!is.finite(counts)) || any(counts < 0)) {
        stop('Invalid housing counts in ', year, ' state ', state_fips)
      }
      stopifnot(all(is.finite(counts)), all(counts >= 0),
        all(colSums(counts) > 0))
      counts <- sweep(counts, 2, c(occupied, seasonal,
        total - occupied - seasonal) / colSums(counts), '*')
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
        by_area <- rowsum(cells$population * change, cells$puma) *
          reconciliation
        added <- by_area[match(local$puma, rownames(by_area)), 1]
        local_required <- outer(counts[, 'occupied'] + added,
          1 / (1 - vacancy_target)) + counts[, 'seasonal']
        gaps <- local_required - rowSums(counts)
        local_shortfall <- colSums(pmax(gaps, 0))
        stopifnot(max(abs(colSums(gaps) - (required - total))) < 1e-6,
          all(local_shortfall + 1e-6 >= pmax(0, required - total)))
        if (specification == 'demographic_controls' && rent_percentile == 25) {
          local_results[[length(local_results) + 1L]] <- data.frame(year,
            state_fips, puma = local$puma, counts,
            additional_households = added, signed_gap = gaps[, 2],
            shortfall = pmax(gaps[, 2], 0))
        }
        results[[length(results) + 1L]] <- data.frame(year, state_fips,
          specification, rent_percentile, vacancy_target, total, occupied,
          seasonal, reconciliation, additional_households,
          required_homes = required, signed_gap = required - total,
          statewide_net_shortfall = pmax(0, required - total),
          shortfall = local_shortfall)
      }
    }
  }
}

results <- do.call(rbind, results)
stopifnot(nrow(results) == 1836, !anyDuplicated(results[1:5]))
write.csv(results, file.path(output_directory, 'state_shortfalls.csv'),
  row.names = FALSE)
write.csv(do.call(rbind, local_results),
  file.path(output_directory, 'local_shortfalls.csv'), row.names = FALSE)
