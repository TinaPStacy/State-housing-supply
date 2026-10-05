source("code/R/baseline_audit.R")
source("code/R/vintage_validation.R")

# A later level revision must not be mistaken for a growth forecast error.
training <- data.frame(state_fips = "42", period = 2010:2014,
  value = 1000 + 10 * 0:4, vintage = 2014L)
reference <- data.frame(state_fips = "42", period = 2010:2019,
  value = 1100 + 10 * 0:9, vintage = 2020L)
errors <- validate_archived_forecasts(training, reference)
drift_errors <- errors[errors$method == "drift", ]
stopifnot(nrow(errors) == 20,
  all(drift_errors$level_error == 100),
  all(drift_errors$origin_revision == 100),
  all(drift_errors$growth_error == 0),
  all(errors$target_year == errors$origin + errors$horizon))

# Changing a future evaluation outcome cannot change archived predictions.
changed <- reference
changed$value[changed$period == 2019] <- 3000
changed_errors <- validate_archived_forecasts(training, changed)
stopifnot(identical(errors$prediction, changed_errors$prediction),
  any(errors$growth_error != changed_errors$growth_error))
message("Vintage tests passed: revision decomposition and no future leakage.")
