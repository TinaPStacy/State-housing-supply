#' Forecast stock from a recent linear trend, optionally damped.
#' @param history One geography's annual history.
#' @param periods Future calendar years, without interpolation of missing years.
#' @param method Either recent_trend or damped_trend.
#' @return Numeric projected stock.
forecast_stock <- function(history, periods, method = "recent_trend") {
  history <- history[order(history$period), ]
  recent <- tail(history, 5)
  stopifnot(nrow(recent) >= 3, !anyDuplicated(history$period))
  fitted <- lm(value ~ period, data = recent)
  slope <- unname(coef(fitted)["period"])
  steps <- periods - max(history$period)
  stopifnot(all(steps >= 0))
  growth <- if (method == "damped_trend") {
    vapply(steps, function(step) sum(0.9 ^ seq_len(step)), numeric(1))
  } else steps
  pmax(0, tail(history$value, 1) + slope * growth)
}

#' Compare models on held-out Pennsylvania outcomes at both horizons.
#' @param history State-year stock table.
#' @return Each historical forecast error, preserving horizon and vintage.
backtest_baseline <- function(history) {
  pilot <- history[history$state_fips == "42", ]
  results <- list()
  for (origin in pilot$period) {
    training <- pilot[pilot$period <= origin, ]
    if (nrow(training) < 5) next
    for (horizon in c(3, 5)) {
      actual <- pilot$value[pilot$period == origin + horizon]
      if (!length(actual)) next
      for (method in c("recent_trend", "damped_trend")) {
        predicted <- forecast_stock(training, origin + horizon, method)
        results[[length(results) + 1]] <- data.frame(
          origin, horizon, method, actual, predicted,
          error = actual - predicted,
          absolute_percent_error = abs(actual - predicted) / actual * 100
        )
      }
    }
  }
  do.call(rbind, results)
}

#' Build an exploratory baseline using paired historical model comparisons.
#' @param history State-year stock table.
#' @param backtests Rolling-origin errors from backtest_baseline.
#' @return Five-year baseline with empirical forecast-error ranges.
build_baseline <- function(history, backtests) {
  scores <- aggregate(absolute_percent_error ~ method, backtests, mean)
  recent_score <- scores$absolute_percent_error[
    scores$method == "recent_trend"]
  damped_score <- scores$absolute_percent_error[
    scores$method == "damped_trend"]
  # A gain below 5% is treated as a tie in favor of the simpler trend.
  method <- if (damped_score < recent_score * 0.95) {
    "damped_trend"
  } else "recent_trend"
  pilot <- history[history$state_fips == "42", ]
  origin <- max(pilot$period)
  periods <- origin + 0:5
  estimates <- forecast_stock(pilot, periods, method)
  chosen_errors <- backtests[backtests$method == method, ]
  radii <- vapply(0:5, function(step) {
    if (step == 0) return(0)
    horizon <- if (step <= 3) 3 else 5
    errors <- chosen_errors$error[chosen_errors$horizon == horizon]
    # Conservative shared horizon range, not a calibrated confidence interval.
    as.numeric(quantile(abs(errors), 0.9, type = 8))
  }, numeric(1))
  data.frame(
    state_fips = "42", scenario = "baseline",
    implementation_year = origin + 1, period = periods,
    estimate = estimates, lower = pmax(0, estimates - radii),
    upper = estimates + radii, model_version = "0.1.0",
    status = "exploratory_baseline", method = method
  )
}
