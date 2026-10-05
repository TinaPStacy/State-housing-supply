# Revised research baselines. No publication into the website.
source("code/download_housing_tables.R")
source("code/R/baseline_audit.R")

#' Read state observations and verify totals against the national row.
#' @param path Raw table converted to CSV.
#' @param years July 1 observation years.
#' @param vintage Release identifier.
#' @param state_lookup State name and FIPS lookup from the Census API.
#' @return Long state-year table and April benchmark counts.
read_housing_table <- function(path, years, vintage, state_lookup) {
  raw_table <- read.csv(path, header = FALSE, colClasses = "character",
    na.strings = "", check.names = FALSE)
  year_columns <- match(as.character(years), unlist(raw_table[4, ]))
  stopifnot(!anyNA(year_columns))
  labels <- sub("^\\.", "", raw_table[[1]])
  state_rows <- match(state_lookup$state_name, labels)
  stopifnot(!anyNA(state_rows), !anyDuplicated(state_rows))
  national_row <- match("United States", labels)
  values <- lapply(year_columns, function(column) {
    local_values <- as.numeric(raw_table[state_rows, column])
    stopifnot(all(is.finite(local_values)), all(local_values > 0),
      sum(local_values) == as.numeric(raw_table[national_row, column]))
    local_values
  })
  panel <- do.call(rbind, lapply(seq_along(years), function(index) {
    data.frame(state_lookup, period = years[index], value = values[[index]],
      vintage = vintage, reference_date = paste0(years[index], "-07-01"))
  }))
  # Intercensal endpoint is April 2020; current table starts at that base.
  benchmark_column <- if (min(years) == 2010) 13L else 2L
  benchmark <- data.frame(state_lookup,
    april_2020 = as.numeric(raw_table[state_rows, benchmark_column]))
  list(panel = panel, benchmark = benchmark)
}

state_lookup <- unique(read.csv("data/cleaned/pep_housing_2019.csv",
  colClasses = c(state_fips = "character"))[c("state_fips", "state_name")])
stopifnot(nrow(state_lookup) == 51)
earlier <- read_housing_table("data/raw/nst-est2020int-hu.csv",
  2010:2019, 2020L, state_lookup)
current <- read_housing_table("data/raw/NST-EST2025-HU.csv",
  2020:2025, 2025L, state_lookup)
boundary <- merge(earlier$benchmark, current$benchmark,
  by = c("state_fips", "state_name"), suffixes = c("_intercensal", "_current"))
boundary$difference <- boundary$april_2020_current -
  boundary$april_2020_intercensal
boundary$status <- ifelse(boundary$difference == 0,
  "benchmark_matches", "benchmark_revision_do_not_treat_as_construction")

# Keep segments explicit. No training window crosses the census boundary.
errors <- rbind(audit_baseline_models(earlier$panel),
  audit_baseline_models(current$panel))
methods <- c("no_change", "drift", "recent_trend", "damped_trend")
predictions <- list()
for (state_fips in state_lookup$state_fips) {
  training <- current$panel[current$panel$state_fips == state_fips, ]
  for (method in methods) {
    for (horizon in 1:5) {
      estimate <- predict_baseline_audit(training, horizon, method)
      predictions[[length(predictions) + 1]] <- data.frame(
        state_fips, state_name = training$state_name[1], origin = 2025L,
        horizon, period = 2025L + horizon, method, estimate,
        observed_origin_stock = tail(training$value, 1),
        change_from_origin = estimate - tail(training$value, 1),
        status = "unvalidated_trend_candidate_not_policy_counterfactual")
    }
  }
}
predictions <- do.call(rbind, predictions)
scores <- aggregate(absolute_percent_error ~ state_fips + vintage +
  horizon + method, errors, mean)
counts <- aggregate(origin ~ state_fips + vintage + horizon + method,
  errors, length)
names(counts)[5] <- "evaluation_count"
scores <- merge(scores, counts)
write.csv(rbind(earlier$panel, current$panel),
  "data/cleaned/pep_housing_segmented.csv", row.names = FALSE)
write.csv(boundary, "output/estimation/census_boundary_audit.csv",
  row.names = FALSE)
write.csv(errors, "output/estimation/revised_baseline_errors.csv",
  row.names = FALSE)
write.csv(scores, "output/estimation/revised_baseline_scores.csv",
  row.names = FALSE)
write.csv(predictions, "output/estimation/current_baseline_candidates.csv",
  row.names = FALSE)
print(predictions[predictions$state_fips == "42" &
  predictions$horizon == 5, c("method", "estimate", "change_from_origin")])
message("Validated state totals and produced research candidates through 2030.")
