source("code/R/baseline_audit.R")
history <- data.frame(state_fips = "42", vintage = 2019L,
  period = 2010:2019, value = 1000 + 10 * 0:9)
training <- head(history, 5)
stopifnot(predict_baseline_audit(training, 5, "drift") == 1090,
  predict_baseline_audit(training, 5, "no_change") == 1040,
  abs(predict_baseline_audit(training, 5, "recent_trend") - 1090) < 1e-8)
errors <- audit_baseline_models(history)
stopifnot(nrow(errors) == 60, all(table(errors$method) == 15),
  max(abs(errors$error[errors$method == "drift"])) < 1e-8)
changed <- history
changed$value[changed$period == 2019] <- 5000
new_errors <- audit_baseline_models(changed)
stopifnot(identical(errors$prediction, new_errors$prediction))
mixed <- training
mixed$vintage[1] <- 2018
stopifnot(inherits(try(predict_baseline_audit(mixed, 3, "drift"),
  silent = TRUE), "try-error"))
missing <- history[-3, ]
stopifnot(inherits(try(predict_baseline_audit(missing, 3, "drift"),
  silent = TRUE), "try-error"))
message("Baseline audit tests passed: timing, leakage, vintages, gaps.")
