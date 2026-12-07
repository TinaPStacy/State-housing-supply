#' Read one complete assumption set for a benchmark scenario.
#' @param parameters Long parameter table.
#' @param scenario Scenario identifier.
#' @param setting One of low, central, high.
#' @return Named numeric vector.
benchmark_settings <- function(parameters, scenario, setting = 'central') {
  rows <- parameters[parameters$scenario == scenario, ]
  stopifnot(nrow(rows) > 0, !anyDuplicated(rows$parameter),
    setting %in% c('low', 'central', 'high'))
  values <- setNames(as.numeric(rows[[setting]]), rows$parameter)
  stopifnot(all(is.finite(values)))
  values
}

# Hold policy exposure and timing at their central settings. The bounds
# vary source uncertainty where available and one stated input otherwise.
benchmark_display_settings <- function(parameters, scenario, setting) {
  if (scenario == 'parking') {
    parking <- read.csv('data/parking_benchmark_parameters.csv')
    parking$scenario <- 'parking'
    return(benchmark_settings(parking, scenario, setting))
  }
  if (scenario %in% c('adu', 'development_fees')) {
    return(benchmark_settings(parameters, scenario, setting))
  }
  values <- benchmark_settings(parameters, scenario, 'central')
  direction <- match(setting, c('low', 'central', 'high')) - 2L
  stopifnot(!is.na(direction))
  if (scenario == 'transit_density') {
    values['far_semi_elasticity'] <- values['far_semi_elasticity'] +
      direction * 1.96 * 0.192
  } else if (scenario == 'missing_middle') {
    values['completion_rate'] <- benchmark_settings(parameters, scenario,
      setting)['completion_rate']
  }
  values
}

#' Determine completion at an endpoint for uniformly arriving annual permits.
#' @param permit_year Positive policy year for a permit cohort.
#' @param endpoint Positive policy year of stock measurement.
#' @param lag Years from permit issuance to completion.
#' @return Fraction delivered at the endpoint, before completion failures.
cohort_completion_fraction <- function(permit_year, endpoint, lag) {
  stopifnot(all(is.finite(c(permit_year, endpoint, lag))), lag >= 0,
    all(permit_year >= 1), endpoint >= 0)
  pmin(1, pmax(0, endpoint - lag - (permit_year - 1)))
}

#' Define a five-calendar-year baseline on a common stock clock.
#' @param history One state's PEP annual history with period and value.
#' @param implementation_year First full calendar year of the reform.
#' @param horizon Number of full calendar years.
#' @return Paths under alternative observed growth windows.
#' @details July stock is linearly interpolated/extrapolated to January 1.
#' The central slope uses 2022-2025 levels, or changes during 2023-2025.
#' The other windows are sensitivity choices, not confidence intervals.
benchmark_baseline <- function(history, implementation_year = 2027,
  horizon = 5) {
  stopifnot(!anyDuplicated(history$period),
    all(is.finite(history$value)), horizon >= 1)
  at <- function(year) {
    value <- history$value[history$period == year]
    stopifnot(length(value) == 1)
    value
  }
  slopes <- c(prepandemic = (at(2019) - at(2015)) / 4,
    recent = (at(2025) - at(2022)) / 3,
    post2020 = (at(2025) - at(2020)) / 5)
  setting_slopes <- c(low = min(slopes), central = slopes['recent'],
    high = max(slopes))
  names(setting_slopes) <- c('low', 'central', 'high')
  origin_to_start <- implementation_year - 2025 - 0.5
  result <- do.call(rbind, lapply(names(setting_slopes), function(setting) {
    annual_change <- unname(setting_slopes[setting])
    opening_stock <- at(2025) + annual_change * origin_to_start
    year <- 0:horizon
    data.frame(setting, policy_year = year,
      calendar_year = implementation_year + year - 1,
      stock_date = as.character(as.Date(paste0(
        implementation_year + year, '-01-01'))),
      opening_stock, annual_change,
      baseline_stock = opening_stock + annual_change * year,
      baseline_additions = annual_change * year)
  }))
  attr(result, 'growth_windows') <- slopes
  result
}

#' Calculate independent benchmark additions under explicit assumptions.
#' @param scenario Scenario identifier.
#' @param settings Named settings from benchmark_settings.
#' @param inputs Measured state and source-reference inputs.
#' @param horizon Number of full calendar years.
#' @return Separate additional permits, completions and net stock by year.
#' @details These are conditional transferred/structural scenarios. They
#' are not independent causal estimates of Pennsylvania law changes.
benchmark_response <- function(scenario, settings, inputs, horizon = 5) {
  stopifnot(horizon == 5, all(is.finite(settings)), all(settings >= 0),
    settings['completion_rate'] >= 0, settings['completion_rate'] <= 1,
    settings['within_state_offset'] >= 0,
    settings['within_state_offset'] <= 1)
  replacement_loss <- if ('replacement_loss' %in% names(settings)) {
    settings['replacement_loss']
  } else 0
  stopifnot(replacement_loss >= 0, replacement_loss <= 1)
  if (scenario == 'missing_middle') {
    stopifnot(settings['unknown_changed_share'] >= 0,
      settings['unknown_changed_share'] <= 1)
    effective_share <- inputs$missing_middle_changed_share +
      inputs$missing_middle_unknown_share * settings['unknown_changed_share']
    stopifnot(is.finite(effective_share), effective_share >= 0,
      effective_share <= 1)
    comparable_base <- inputs$opening_stock * effective_share
    # Annual regional normalization remains a transferred response, not
    # an empirically identified effect per eligible Pennsylvania parcel.
    additional_permits <- comparable_base * inputs$auckland_annual_rate *
      settings['response_transfer']
  } else if (scenario == 'transit_density') {
    stopifnot(settings['unknown_changed_share'] >= 0,
      settings['unknown_changed_share'] <= 1)
    effective_share <- inputs$transit_changed_share +
      inputs$transit_unknown_share * settings['unknown_changed_share']
    stopifnot(is.finite(effective_share), effective_share >= 0,
      effective_share <= 1)
    exposed_flow <- inputs$annual_permitted_units * effective_share
    relative_response <- exp(settings['far_semi_elasticity'] *
      settings['far_increase'] * settings['response_transfer']) - 1
    # A common percentage response for units assumes no change in units
    # per project. The source coefficient concerns building applications.
    additional_permits <- rep(exposed_flow * relative_response, horizon)
  } else if (scenario == 'parking') {
    stopifnot(settings['binding_construction_share'] >= 0,
      settings['binding_construction_share'] <= 1,
      settings['development_cost'] > 0,
      settings['cost_response_elasticity'] >= 0)
    spaces_saved <- max(0, settings['required_spaces'] -
      settings['voluntary_spaces'])
    cost_reduction <- spaces_saved * settings['avoidable_space_cost'] /
      settings['development_cost']
    stopifnot(cost_reduction >= 0, cost_reduction < 1)
    relative_response <- (1 - cost_reduction) ^
      (-settings['cost_response_elasticity']) - 1
    if ('capacity_uplift' %in% names(settings)) {
      multifamily <- inputs$recent_multifamily_share
      stopifnot(length(multifamily) == 1, is.finite(multifamily),
        multifamily >= 0, multifamily <= 1)
      mix <- c(multifamily, 1 - multifamily)
      binding <- settings['binding_construction_share'] * settings[c(
        'multifamily_binding_multiplier', 'other_binding_multiplier')]
      capacity <- settings[c('multifamily_capacity_share',
        'other_capacity_share')]
      # Partition baseline flow so projects receiving a capacity uplift
      # do not also receive the cost-driven increase in project starts.
      stopifnot(all(capacity <= binding), all(binding <= 1))
      cost_additions <- sum(mix * (binding - capacity)) * relative_response
      capacity_additions <- sum(mix * capacity) * settings['capacity_uplift']
      increase <- cost_additions + capacity_additions
    } else {
      increase <- settings['binding_construction_share'] * relative_response
    }
    additional_permits <- rep(inputs$annual_permitted_units * increase,
      horizon)
  } else if (scenario == 'adu') {
    # Transfer a fraction of observed additions after existing policy,
    # legalization and local feasibility are accounted for in one factor.
    additional_permits <- rep(inputs$opening_stock * inputs$detached_share *
      inputs$adu_policy_scope * settings['incremental_transfer'] *
      settings['reference_completed_units'] /
      settings['reference_detached_homes'], horizon)
  } else if (scenario == 'development_fees') {
    cost_reduction <- settings['baseline_fee'] * settings['fee_cut_share'] /
      settings['development_cost']
    stopifnot(cost_reduction < 1)
    response <- (1 - cost_reduction)^(-settings['cost_response_elasticity']) - 1
    additional_permits <- rep(inputs$annual_permitted_units * response, horizon)
  } else stop('Unknown benchmark scenario.')
  stopifnot(length(additional_permits) == horizon,
    all(is.finite(additional_permits)), all(additional_permits >= 0))
  completed <- vapply(0:horizon, function(endpoint) {
    sum(additional_permits * cohort_completion_fraction(seq_len(horizon),
      endpoint, settings['completion_lag'])) * settings['completion_rate']
  }, numeric(1))
  net_stock <- completed * (1 - replacement_loss) *
    (1 - settings['within_state_offset'])
  # ADU inputs are already expressed in completed homes, so no estimate
  # of additional permit applications is made for this scenario.
  permitted <- if (scenario == 'adu') rep(NA_real_, horizon + 1L) else
    c(0, cumsum(additional_permits))
  data.frame(policy_year = 0:horizon,
    additional_permits = permitted,
    additional_completed_units = completed,
    replacement_losses = completed * replacement_loss,
    within_state_offset = completed * (1 - replacement_loss) *
      settings['within_state_offset'],
    additional_net_homes = net_stock)
}
