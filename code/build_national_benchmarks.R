source('code/R/benchmark_model.R')
source('code/R/existing_state_reforms.R')

lookup <- read.csv('data/state_lookup.csv', colClasses = 'character')
history <- read.csv('code/app/static/data/history.csv',
  colClasses = c(state_fips = 'character'))
permits <- read.csv('data/cleaned/national/permits_annual.csv',
  colClasses = c(state_fips = 'character'))
forms <- read.csv('data/raw/national/acs2024_state_exposure.csv',
  colClasses = c(state = 'character'))
parameters <- read.csv('data/pa_benchmark_parameters.csv')
extra <- read.csv('data/additional_benchmark_parameters.csv')
parameters <- rbind(parameters[names(extra)], extra)
parking_mix <- read.csv('data/parking_recent_housing_mix.csv',
  colClasses = c(state_fips = 'character'))
auckland <- read.csv('output/calibration/auckland_annual_response.csv')
bg_files <- list.files('data/raw/national', '^bg2020_[0-9]+\\.csv$',
  full.names = TRUE)
stopifnot(length(bg_files) > 0)
bg_2020 <- do.call(rbind, lapply(bg_files, read.csv,
  colClasses = c(GEOID = 'character', STATE = 'character')))
stopifnot(!anyDuplicated(bg_2020$GEOID))
paths <- list()
exposure <- list()

for (state_fips in lookup$state_fips) {
  if (state_fips == '42') next # Pennsylvania uses the local zoning review.
  blocks <- read.csv(paste0('data/cleaned/national/rail/blocks_',
    state_fips, '.csv'), colClasses = c(GEOID = 'character'))
  near <- blocks[blocks$nearest_rail_meters <= 804.672, ]
  nearby <- tapply(near$HU100, substr(near$GEOID, 1, 12), sum)
  current <- read.csv(paste0('data/raw/national/acs2024_bg_',
    state_fips, '.csv'), colClasses = c(state = 'character',
      county = 'character', tract = 'character', `block group` = 'character'),
    check.names = FALSE)
  ids <- paste0(current$state, current$county, current$tract,
    current[['block group']])
  stopifnot(!anyDuplicated(ids), all(current$state == state_fips))
  denominator <- bg_2020$HU100[match(ids, bg_2020$GEOID)]
  numerator <- as.numeric(nearby[match(ids, names(nearby))])
  numerator[is.na(numerator)] <- 0
  known <- !is.na(denominator)
  stopifnot(all(numerator[!known] == 0),
    all(numerator[known] <= denominator[known]))
  recent <- current$B25034_002E + current$B25034_003E
  stopifnot(all(is.finite(recent)), all(recent >= 0), sum(recent) > 0)
  rail_share <- sum(recent[known] * numerator[known] /
    denominator[known]) / sum(recent)
  unresolved_share <- sum(recent[!known]) / sum(recent)
  form <- forms[forms$state == state_fips, ]
  detached_share <- form$B25024_002E / form$B25024_001E
  flow <- permits[permits$state_fips == state_fips &
    permits$year %in% 2023:2025, ]
  stopifnot(nrow(flow) == 3, all(flow$months_observed == 12))
  baseline <- benchmark_baseline(history[history$state_fips == state_fips, ])
  baseline <- baseline[baseline$setting == 'central', ]
  inputs <- list(opening_stock = baseline$opening_stock[1],
    recent_multifamily_share = parking_mix$multifamily_share[
      match(state_fips, parking_mix$state_fips)],
    detached_share = detached_share,
    adu_policy_scope = if (state_fips == '06') 0 else 1,
    missing_middle_changed_share = 0,
    missing_middle_unknown_share = detached_share,
    transit_changed_share = 0, transit_unknown_share = rail_share,
    annual_permitted_units = mean(flow$units),
    auckland_annual_rate = auckland$permits_per_initial_regional_home[
      auckland$policy_year %in% 1:5])
  exposure[[state_fips]] <- data.frame(state_fips, detached_share,
    rail_share, unresolved_share, annual_permitted_units = mean(flow$units))
  for (scenario in unique(parameters$scenario)) {
    for (setting in c('low', 'central', 'high')) {
      settings <- benchmark_display_settings(parameters, scenario, setting)
      response <- benchmark_response(scenario, settings, inputs)
      paths[[length(paths) + 1L]] <- data.frame(state_fips, scenario, setting,
        policy_year = response$policy_year,
        baseline_additions = baseline$baseline_additions,
        additional_net_homes = response$additional_net_homes,
        status = 'conditional_benchmark_unknown_local_zoning')
    }
  }
}
paths <- do.call(rbind, paths)
rules <- existing_reform_scope()
paths <- apply_existing_reform_scope(paths, rules)
write.csv(rules, 'output/national/existing_state_reforms.csv', row.names = FALSE)
stopifnot(nrow(paths) == 4500, !anyDuplicated(paths[1:4]))
write.csv(paths, 'output/national/benchmark_paths.csv', row.names = FALSE)
write.csv(do.call(rbind, exposure), 'output/national/benchmark_exposure.csv',
  row.names = FALSE)
