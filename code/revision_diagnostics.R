errors <- read.csv("output/estimation/vintage_forecast_errors.csv",
  colClasses = c(state_fips = "character"))
errors$signed_error_per_1000 <- errors$growth_error / errors$origin_value * 1000
errors$underprediction <- as.numeric(errors$growth_error > 0)
diagnostics <- aggregate(cbind(signed_error_per_1000, underprediction) ~
  training_vintage + horizon + method, errors, mean)
diagnostics$interpretation <- "revision_diagnostic_not_model_selection"
write.csv(diagnostics, "output/estimation/revision_bias_diagnostics.csv",
  row.names = FALSE)
