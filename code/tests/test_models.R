source("code/R/baseline.R")
source("code/R/scenarios.R")
source("code/R/synthetic_control.R")

# Test calendar-aware forecasting across the missing 2020 observation.
history <- data.frame(period = c(2017:2019, 2021:2024))
history$value <- 1000 + 10 * (history$period - 2017)
stopifnot(abs(forecast_stock(history, 2025) - 1080) < 1e-7)
stopifnot(forecast_stock(history, 2025, "damped_trend") < 1080)

# Zero exposure leaves every joint draw unchanged.
baseline_draws <- matrix(100, 5, 4)
effects <- array(0.05, c(5, 2, 4))
stopifnot(identical(project_scenario(baseline_draws, c(0, 0), effects,
  c("eligible", "eligible")), baseline_draws))
stopifnot(all(project_scenario(baseline_draws, c(20, 40), effects,
  c("eligible", "ineligible")) == 101))
unsupported <- try(project_scenario(baseline_draws, c(20, 40), effects,
  c("eligible", "unsupported")), silent = TRUE)
stopifnot(inherits(unsupported, "try-error"))

# Delivery lag defers stock, and demolition reduces the net addition.
permits <- matrix(c(10, 0, 0), ncol = 1)
stock <- permits_to_stock(permits, 0.8, c(0, 1), matrix(0, 3, 1))
stopifnot(all(as.vector(stock) == c(0, 8, 8)))

# Recover a known convex control and a known post-treatment gap.
donors <- cbind(100 + 1:12, 80 + (1:12) ^ 1.4, 140 - 1:12)
treated <- as.vector(donors %*% c(0.2, 0.5, 0.3))
treated[9:12] <- treated[9:12] + 5
fit <- fit_synthetic_control(treated, donors, 1:12 <= 8)
stopifnot(abs(sum(fit$weights) - 1) < 1e-8)
stopifnot(all(fit$weights >= 0), fit$pre_rmse < 0.05)
stopifnot(max(abs(fit$gaps[9:12] - 5)) < 0.2)
message("R model tests passed (calendar gaps, exposure, lags, synthetic control).")
