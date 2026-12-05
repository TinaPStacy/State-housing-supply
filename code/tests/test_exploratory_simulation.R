source('code/R/exploratory_simulation.R')
references <- read.csv('data/simulation_references.csv')
paths <- build_exploratory_responses(references)
stopifnot(all(paths$reference_addition_per_home[
  paths$years_since_start <= paths$delay_years] == 0))
missing <- subset(paths, scenario == 'missing_middle' & delay_years == 2)
stopifnot(abs(missing$reference_addition_per_home[
  missing$years_since_start == 7] - 0.0411) < 1e-10)
stopifnot(scale_exploratory_response(10000, 0, 0.04, 1) == 0,
  scale_exploratory_response(10000, 1, 0.04, 0) == 0,
  scale_exploratory_response(10000, 1, 0.04, 1,
    displacement = 1) == 0,
  scale_exploratory_response(10000, 0.5, 0.04, 1, 0.9, 0.2) == 144)
stopifnot(inherits(try(scale_exploratory_response(10000, NA, 0.04, 1),
  silent = TRUE), 'try-error'))
cat('Exploratory simulation checks passed.\n')
