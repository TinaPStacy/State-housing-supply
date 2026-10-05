# Research-only first estimation pass. No output enters the website.
source("code/R/baseline_audit.R")
history <- prepare_pep_audit(pull_pep_audit())
errors <- audit_baseline_models(history)
scores <- aggregate(absolute_percent_error ~ state_fips + horizon + method,
  errors, mean)
counts <- aggregate(origin ~ state_fips + horizon + method, errors, length)
names(counts)[4] <- "evaluation_count"
scores <- merge(scores, counts)
scores$status <- "historical_diagnostic_not_release_validation"
dir.create("output/estimation", showWarnings = FALSE)
write.csv(history, "data/cleaned/pep_housing_2019.csv", row.names = FALSE)
write.csv(errors, "output/estimation/baseline_errors.csv", row.names = FALSE)
write.csv(scores, "output/estimation/baseline_scores.csv", row.names = FALSE)
message("Historical baseline audit complete for 51 jurisdictions.")
