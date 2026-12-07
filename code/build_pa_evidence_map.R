.libPaths(c('renv/library', .libPaths()))
parameters <- read.csv('data/pa_benchmark_parameters.csv',
  stringsAsFactors = FALSE)
annual <- read.csv('data/auckland_annual_permit_effects.csv',
  stringsAsFactors = FALSE)
source_estimates <- data.frame(
  effect_id = c(paste0('auckland_annual_', annual$calendar_year),
    'sao_paulo_multifamily_far_response'),
  study_id = c(rep('auckland_2023', nrow(annual)), 'sao_paulo_2026'),
  value = c(annual$permits_per_statistical_area, 0.817),
  unit = c(rep('additional_dwelling_permits_per_statistical_area',
    nrow(annual)), 'log_building_applications_per_FAR_point'),
  source_locator = c(annual$source_locator,
    'Published Table 3 column 5; robust standard error 0.192'),
  source_url = c(annual$source_url,
    'https://doi.org/10.1257/pol.20230542'),
  standard_error = c(rep(NA_real_, nrow(annual)), 0.192),
  model_use = c(rep('Regional annual path; transfer and delivery explicit',
    nrow(annual)), 'Conditional project response; stable units per project'),
  selection_scope = 'pa_benchmark_1.0_conditional_scenarios',
  selected_for_conditional_model = TRUE)
stopifnot(parameters$central[parameters$scenario == 'transit_density' &
  parameters$parameter == 'far_semi_elasticity'] ==
    tail(source_estimates$value, 1))
write.csv(source_estimates, 'data/pa_benchmark_source_estimates.csv',
  row.names = FALSE, na = '')
as_records <- function(rows) {
  lapply(seq_len(nrow(rows)), function(index) as.list(rows[index, ]))
}
evidence_map <- list(
  model_version = 'pa_benchmark_1.0', selection_date = '2026-12-06',
  scope = 'Pennsylvania; separate 2027-2031 conditional net-stock scenarios',
  publication_inventory = 'data/literature/evidence_review.json',
  disclosure = paste('The older literature inventory retains its original',
    'unselected flags. This file records the subsequent model selections.',
    'Source estimates are not Pennsylvania causal effects. Parking costs,',
    'voluntary provision and quantity response are explicit scenario inputs.'),
  source_estimates = as_records(source_estimates),
  parameters = as_records(parameters),
  additional_parameters = as_records(read.csv(
    'data/additional_benchmark_parameters.csv')),
  parking_parameters = as_records(read.csv(
    'data/parking_benchmark_parameters.csv')),
  adu_reference = list(year = 2024, value = 26648,
    definition = 'Observed California ADUs added, not a causal effect',
    source_url = paste0('https://dof.ca.gov/wp-content/sites/352/',
      'Forecasting/Demographics/Documents/E-1_2025_Press_Release.pdf')),
  displayed_bounds = list(
    transit_density = 'Published coefficient plus or minus 1.96 robust SE',
    missing_middle = '95%, 97%, 99% completion; Auckland section 5.4 note 20',
    parking = paste('Low preserves the prior cost-only central case.',
      'Central and high vary costs, exposure and capacity response.'),
    other_parameters = 'Fixed at central values for the displayed ranges'),
  measured_inputs = as_records(read.csv(
    'output/calibration/pa_measured_inputs.csv')),
  source_reconciliation = list(
    auckland_published_total = 21808,
    auckland_initial_regional_stock = 530300,
    auckland_statistical_areas = 479,
    annual_rounding = paste('Annual source values are rounded. A common',
      'factor reconciles their 2016-2021 sum to the published 21808.'),
    time_window = paste('Policy year 0 is the partial 2016 year.',
      'The model uses full post-policy years 2017-2021 as the permit',
      'pattern for 2027-2031, then applies completion timing.')),
  important_limits = c(
    'Base-district block points do not establish parcel-level legal exposure.',
    'Unreviewed coverage uses a stated midpoint, with zero/full alternatives.',
    'Auckland is a broader reform and uses a regional dwelling denominator.',
    'The Sao Paulo coefficient concerns building applications, not units.',
    'Parking quantity elasticity is assumed, not causally estimated.',
    'The rail coefficient bounds do not represent state prediction intervals.'))
jsonlite::write_json(evidence_map, 'data/pa_benchmark_evidence.json',
  pretty = TRUE, auto_unbox = TRUE, na = 'null', null = 'null', digits = NA)
cat('Wrote the model evidence map and source-estimate CSV.\n')
