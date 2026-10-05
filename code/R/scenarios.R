#' Compute a scenario using aligned joint draws, without inventing effects.
#' @param baseline_draws Matrix: forecast year by joint uncertainty draw.
#' @param exposure Eligible stock, by mutually exclusive geographic group.
#' @param effect_draws Array: forecast year by group by joint draw.
#'   Effects must be cumulative net-stock changes per eligible baseline unit.
#' @param coverage One of eligible, ineligible, unsupported for every group.
#' @return Joint scenario paths. Unsupported areas block statewide publication.
project_scenario <- function(
  baseline_draws, exposure, effect_draws, coverage
) {
  stopifnot(is.matrix(baseline_draws), length(dim(effect_draws)) == 3)
  stopifnot(length(exposure) == dim(effect_draws)[2])
  stopifnot(length(coverage) == length(exposure))
  stopifnot(all(coverage %in% c("eligible", "ineligible", "unsupported")))
  if (any(coverage == "unsupported" & exposure > 0)) {
    stop("Unsupported geography requires explicit bounds before aggregation.")
  }
  stopifnot(all(is.finite(baseline_draws)), all(is.finite(exposure)))
  stopifnot(all(exposure >= 0), all(is.finite(effect_draws)))
  stopifnot(dim(effect_draws)[1] == nrow(baseline_draws))
  stopifnot(dim(effect_draws)[3] == ncol(baseline_draws))
  effect_draws[, coverage == "ineligible", ] <- 0
  additions <- matrix(0, nrow(baseline_draws), ncol(baseline_draws))
  for (group in seq_along(exposure)) {
    additions <- additions + exposure[group] *
      matrix(effect_draws[, group, ], nrow(baseline_draws))
  }
  result <- baseline_draws + additions
  if (any(result < 0)) stop("Scenario yields negative housing stock.")
  result
}

#' Convert incremental permitting flows to cumulative net stock.
#' @param permits Matrix of annual incremental permits by joint draw.
#' @param completion_rate Completion probability, one per joint draw.
#' @param lag_weights Delivery distribution from same year through later years.
#' @param demolitions Matrix of incremental annual demolitions by joint draw.
#' @return Cumulative additional stock, retaining correlated joint draws.
permits_to_stock <- function(
  permits, completion_rate, lag_weights, demolitions
) {
  stopifnot(is.matrix(permits), identical(dim(permits), dim(demolitions)))
  stopifnot(length(completion_rate) == ncol(permits))
  stopifnot(all(is.finite(c(permits, completion_rate, lag_weights,
    demolitions))))
  stopifnot(all(completion_rate >= 0 & completion_rate <= 1))
  stopifnot(all(lag_weights >= 0), abs(sum(lag_weights) - 1) < 1e-8)
  delivered <- permits * 0
  for (lag in seq_along(lag_weights) - 1) {
    if (lag >= nrow(permits)) next
    origins <- seq_len(nrow(permits) - lag)
    delivered[origins + lag, ] <- delivered[origins + lag, , drop = FALSE] +
      sweep(permits[origins, , drop = FALSE], 2,
        completion_rate * lag_weights[lag + 1], "*")
  }
  apply(delivered - demolitions, 2, cumsum)
}
