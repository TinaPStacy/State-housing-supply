#' Generate a transparent trend comparator, not a policy forecast.
#' @param history Published housing-stock history.
#' @return Annual trend extensions for 2025 through 2038.
build_exploratory_baseline <- function(history) {
  do.call(rbind, lapply(split(history, history$state_fips), function(rows) {
    start <- rows$value[rows$period == 2020]
    latest <- rows$value[rows$period == 2025]
    stopifnot(length(start) == 1, length(latest) == 1)
    annual_change <- (latest - start) / 5
    period <- 2025:2038
    data.frame(state_fips = rows$state_fips[1], period = period,
      origin_stock = latest, annual_change = annual_change,
      baseline = pmax(0, latest + (period - 2025) * annual_change),
      status = 'exploratory_trend_not_validated_counterfactual',
      model_version = 'sandbox_0.1')
  }))
}

#' Build source-reference response paths per comparable starting dwelling.
#' @param references Source-specific published findings, not pooled effects.
#' @return Normalized paths, scaled only by explicit user assumptions in UI.
build_exploratory_responses <- function(references) {
  output <- list()
  for (index in seq_len(nrow(references))) {
    reference <- references[index, ]
    for (delay in 1:3) {
      for (year in 0:10) {
        # Five years of equal annual permits, then a fixed delivery delay.
        # These timing assumptions do not reproduce Auckland's event study.
        permit_share <- min(5, max(0, year - delay)) / 5
        # Equilibrium findings have no five-year clock. Use ten years after
        # delay as an explicit illustrative adjustment period.
        stock_share <- min(10, max(0, year - delay)) / 10
        rate <- as.numeric(reference$source_rate)
        if (reference$scenario == 'parking') rate <- 1 / (1 - rate) - 1
        addition <- rate * if (reference$scenario == 'missing_middle')
          permit_share else stock_share
        output[[length(output) + 1]] <- data.frame(
          scenario = reference$scenario, delay_years = delay,
          years_since_start = year, reference_addition_per_home = addition,
          source_url = reference$source_url,
          status = 'assumption_driven_not_state_effect',
          model_version = 'sandbox_0.1')
      }
    }
  }
  do.call(rbind, output)
}

#' Translate a normalized response under specified, unvalidated assumptions.
#' @param stock Starting housing stock.
#' @param share Fraction in comparable areas, chosen by user, not mapped.
#' @param response Normalized response per starting home.
#' @param multiplier Assumed transfer strength, including a null response.
#' @param completion Fraction of extra permits completed, missing middle only.
#' @param demolition Net loss per completed extra dwelling, missing middle only.
#' @param displacement Fraction offset elsewhere in the state.
#' @return Conditional incremental net housing, not an empirical estimate.
scale_exploratory_response <- function(stock, share, response, multiplier,
  completion = 1, demolition = 0, displacement = 0) {
  stopifnot(all(is.finite(c(stock, share, response, multiplier, completion,
    demolition, displacement))), stock >= 0, share >= 0, share <= 1,
    multiplier >= 0, completion >= 0, completion <= 1,
    demolition >= 0, demolition <= 1,
    displacement >= 0, displacement <= 1)
  stock * share * response * multiplier * completion *
    (1 - demolition) * (1 - displacement)
}
