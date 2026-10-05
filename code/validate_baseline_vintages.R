# Run after estimate_baseline.R and estimate_current_baseline.R.
source("code/R/baseline_audit.R")
source("code/R/vintage_validation.R")
archived <- do.call(rbind, lapply(2014:2018, pull_historical_vintage))
revised <- read.csv("data/cleaned/pep_housing_segmented.csv",
  colClasses = c(state_fips = "character"))
revised <- revised[revised$vintage == 2020, ]
errors <- validate_archived_forecasts(archived, revised)
stopifnot(max(abs(errors$level_error - errors$origin_revision -
  errors$growth_error)) < 1e-7)
scores <- aggregate(growth_absolute_percent_error ~ state_fips + horizon +
  method, errors, mean)
counts <- aggregate(origin ~ state_fips + horizon + method, errors, length)
names(counts)[4] <- "evaluation_count"
scores <- merge(scores, counts)
national_scores <- aggregate(growth_absolute_percent_error ~ horizon +
  method, errors, mean)
national_scores$weighting <- "equal_state_origin_not_housing_weighted"
write.csv(archived, "data/cleaned/pep_archived_vintages.csv", row.names = FALSE)
write.csv(errors, "output/estimation/vintage_forecast_errors.csv",
  row.names = FALSE)
write.csv(scores, "output/estimation/vintage_forecast_scores.csv",
  row.names = FALSE)
write.csv(national_scores, "output/estimation/vintage_national_scores.csv",
  row.names = FALSE)
print(national_scores[national_scores$horizon %in% c(3, 5), ])
message("Archived-vintage validation complete. No release approval implied.")
