.libPaths(c('renv/library', .libPaths()))
source('code/R/benchmark_model.R')
history <- read.csv('code/app/static/data/history.csv',
  colClasses = c(state_fips = 'character'))
history <- history[history$state_fips == '42', ]
parameters <- read.csv('data/pa_benchmark_parameters.csv',
  stringsAsFactors = FALSE)
extra <- read.csv('data/additional_benchmark_parameters.csv')
parameters <- rbind(parameters[names(extra)], extra)
stopifnot(!anyDuplicated(parameters[c('scenario', 'parameter')]),
  !anyNA(parameters[c('scenario', 'parameter', 'low', 'central', 'high')]))
source_path <- read.csv('data/auckland_annual_permit_effects.csv')

# Published annual effects are rounded. Reconcile to the reported total.
reported_total <- 21808
source_sum <- sum(source_path$permits_per_statistical_area *
  source_path$statistical_areas)
rounding_reconciliation <- reported_total / source_sum
source_path$additional_permits <- source_path$permits_per_statistical_area *
  source_path$statistical_areas * rounding_reconciliation
source_path$permits_per_initial_regional_home <-
  source_path$additional_permits / source_path$initial_regional_homes
stopifnot(abs(sum(source_path$additional_permits) - reported_total) < 1e-8,
  identical(source_path$policy_year, 0:5))

housing_form <- read.csv('data/cleaned/pa_exposure_housing_context.csv',
  colClasses = c(geo_id = 'character'))
state_form <- housing_form[housing_form$geography_level == 'state', ]
rail_flow <- read.csv('output/calibration/pa_transit_construction_proxy.csv')
rail_half_mile <- rail_flow[rail_flow$radius_miles == 0.5, ]
regulatory <- read.csv('output/calibration/pa_regulatory_exposure_proxy.csv')
missing_middle_exposure <- regulatory[
  regulatory$scenario == 'missing_middle', ]
transit_exposure <- regulatory[regulatory$scenario == 'transit_density', ]
stopifnot(nrow(state_form) == 1, nrow(rail_half_mile) == 1,
  rail_half_mile$unknown_recent_homes == 0)
permits <- read.csv('data/cleaned/pa_permits_annual.csv')
recent_permits <- permits[permits$year %in% 2023:2025, ]
stopifnot(nrow(recent_permits) == 3,
  all(recent_permits$months_observed == 12))
baselines <- benchmark_baseline(history)
base_inputs <- list(
  recent_multifamily_share = read.csv('data/parking_recent_housing_mix.csv') |>
    subset(state_fips == 42) |> getElement('multifamily_share'),
  adu_policy_scope = 1,
  detached_share = state_form$detached_homes / state_form$total_homes,
  missing_middle_changed_share = missing_middle_exposure$changed_share,
  missing_middle_unknown_share = missing_middle_exposure$unknown_share,
  transit_changed_share = transit_exposure$changed_share,
  transit_unknown_share = transit_exposure$unknown_share,
  recent_construction_rail_share =
    rail_half_mile$recent_housing_share_lower,
  annual_permitted_units = mean(recent_permits$units),
  auckland_annual_rate = source_path$permits_per_initial_regional_home[
    source_path$policy_year %in% 1:5])
scenarios <- unique(parameters$scenario)
paths <- list()
common_baseline <- baselines[baselines$setting == 'central', ]
for (setting in c('low', 'central', 'high')) {
  # Hold the baseline fixed when comparing alternative reform assumptions.
  # Baseline growth-window uncertainty is reported in its own table.
  baseline <- common_baseline
  inputs <- c(base_inputs, list(opening_stock = baseline$opening_stock[1]))
  for (scenario in scenarios) {
    settings <- benchmark_display_settings(parameters, scenario, setting)
    response <- benchmark_response(scenario, settings, inputs)
    stopifnot(identical(response$policy_year, baseline$policy_year))
    result <- cbind(data.frame(state_fips = '42', scenario, setting),
      baseline[setdiff(names(baseline), 'setting')],
      response[setdiff(names(response), 'policy_year')])
    result$scenario_stock <- result$baseline_stock +
      result$additional_net_homes
    result$status <- 'conditional_benchmark_not_bill_specific_forecast'
    result$model_version <- 'pa_benchmark_1.0'
    result$baseline_setting <- 'central'
    paths[[length(paths) + 1]] <- result
  }
}
paths <- do.call(rbind, paths)
row.names(paths) <- NULL
summary_table <- paths[paths$policy_year == 5, ]
summary_table$percent_more_than_baseline_additions <-
  summary_table$additional_net_homes / summary_table$baseline_additions * 100
stopifnot(nrow(summary_table) == 15,
  all(paths$additional_net_homes >= 0),
  all(abs(paths$scenario_stock - paths$baseline_stock -
    paths$additional_net_homes) < 1e-8),
  all(with(subset(paths, scenario != 'adu'),
    additional_permits >= additional_completed_units)))

# One-at-a-time sensitivity around the same central run and baseline.
central_baseline <- baselines[baselines$setting == 'central', ]
central_inputs <- c(base_inputs,
  list(opening_stock = central_baseline$opening_stock[1]))
sensitivity <- list()
for (scenario in scenarios) {
  central_settings <- benchmark_display_settings(parameters, scenario, 'central')
  central_result <- tail(benchmark_response(scenario, central_settings,
    central_inputs)$additional_net_homes, 1)
  scenario_parameters <- parameters[parameters$scenario == scenario, ]
  if (scenario == 'parking') {
    scenario_parameters <- read.csv('data/parking_benchmark_parameters.csv')
    scenario_parameters$low[scenario_parameters$parameter ==
      'cost_response_elasticity'] <- 0
  }
  for (index in seq_len(nrow(scenario_parameters))) {
    row <- scenario_parameters[index, ]
    if (row$low == row$high) next
    for (bound in c('low', 'high')) {
      varied_settings <- central_settings
      varied_settings[row$parameter] <- row[[bound]]
      varied_result <- tail(benchmark_response(scenario, varied_settings,
        central_inputs)$additional_net_homes, 1)
      sensitivity[[length(sensitivity) + 1]] <- data.frame(
        state_fips = '42', scenario, parameter = row$parameter,
        assumption_bound = bound, parameter_value = row[[bound]],
        central_additional_net_homes = central_result,
        additional_net_homes = varied_result,
        difference_from_central = varied_result - central_result,
        interpretation = 'one_at_a_time_assumption_sensitivity')
    }
  }
}
sensitivity <- do.call(rbind, sensitivity)

# Isolate sampling uncertainty in the published coefficient. This does not
# cover transfer, exposure, timing or other model uncertainty.
transit_settings <- benchmark_settings(parameters, 'transit_density')
source_uncertainty <- do.call(rbind, lapply(c(-1, 0, 1), function(bound) {
  varied_settings <- transit_settings
  varied_settings['far_semi_elasticity'] <-
    transit_settings['far_semi_elasticity'] + bound * 1.96 * 0.192
  response <- benchmark_response('transit_density', varied_settings,
    central_inputs)
  data.frame(scenario = 'transit_density', normal_interval_bound = bound,
    coefficient = unname(varied_settings['far_semi_elasticity']),
    additional_net_homes = tail(response$additional_net_homes, 1),
    interpretation = paste('Source coefficient plus/minus 1.96 robust SE;',
      'other inputs held central; not a Pennsylvania prediction interval'))
}))
dir.create('output/calibration', recursive = TRUE, showWarnings = FALSE)
write.csv(paths, 'output/calibration/pa_benchmark_paths.csv', row.names = FALSE)
write.csv(summary_table, 'output/calibration/pa_benchmark_comparison.csv',
  row.names = FALSE)
write.csv(sensitivity, 'output/calibration/pa_benchmark_sensitivity.csv',
  row.names = FALSE)
write.csv(source_uncertainty,
  'output/calibration/pa_source_coefficient_sensitivity.csv',
  row.names = FALSE)
write.csv(source_path, 'output/calibration/auckland_annual_response.csv',
  row.names = FALSE)
write.csv(baselines, 'output/calibration/pa_baseline_paths.csv',
  row.names = FALSE)
input_summary <- data.frame(
  parameter = c('detached_share', 'recent_construction_rail_share',
    'annual_permitted_units', 'opening_stock_january_2027',
    'annual_baseline_net_additions', 'source_rounding_reconciliation',
    'missing_middle_changed_share', 'missing_middle_unknown_share',
    'transit_changed_share', 'transit_unknown_share'),
  unit = c('share_of_all_homes', 'share_of_recent_homes',
    'permitted_units_per_year', 'housing_units', 'net_homes_per_year',
    'multiplier', 'share_of_all_homes', 'share_of_all_homes',
    'share_of_recent_homes', 'share_of_recent_homes'),
  value = c(base_inputs$detached_share,
    base_inputs$recent_construction_rail_share,
    base_inputs$annual_permitted_units,
    central_inputs$opening_stock,
    central_baseline$annual_change[1], rounding_reconciliation,
    base_inputs$missing_middle_changed_share,
    base_inputs$missing_middle_unknown_share,
    base_inputs$transit_changed_share, base_inputs$transit_unknown_share),
  interpretation = c('ACS 2024 five-year housing form, not zoning',
    'ACS recent homes weighted by 2020 block-point proximity',
    'Mean 2023-2025 sum of Census monthly BPS via FRED',
    'PEP July 2025 plus 1.5 years of central trend',
    'Average changes during 2023-2025 within PEP Vintage 2025',
    'Reconciles rounded annual effects to the reported 21808 permits',
    'Single-unit homes in reviewed single-unit base districts, proxy',
    'Single-unit homes with unreviewed or unknown base rules, proxy',
    'Recent homes near rail in reviewed changed base districts, proxy',
    'Recent homes near rail with unreviewed or unknown base rules, proxy'))
write.csv(input_summary, 'output/calibration/pa_measured_inputs.csv',
  row.names = FALSE)
print(summary_table[c('scenario', 'setting', 'baseline_additions',
  'additional_net_homes', 'scenario_stock')], row.names = FALSE)
