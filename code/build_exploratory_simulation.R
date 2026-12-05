source('code/R/exploratory_simulation.R')
history <- read.csv('output/publication/history.csv',
  colClasses = c(state_fips = 'character'))
references <- read.csv('data/simulation_references.csv')
baseline <- build_exploratory_baseline(history)
responses <- build_exploratory_responses(references)
stopifnot(nrow(baseline) == 51 * 14, nrow(responses) == 3 * 3 * 11,
  all(responses$reference_addition_per_home[
    responses$years_since_start == 0] == 0))
dir.create('output/exploratory', showWarnings = FALSE)
for (destination in c('output/exploratory', 'code/app/static/data')) {
  write.csv(baseline, file.path(destination, 'sandbox_baseline.csv'),
    row.names = FALSE)
  write.csv(responses, file.path(destination, 'sandbox_responses.csv'),
    row.names = FALSE)
  write.csv(references, file.path(destination, 'simulation_references.csv'),
    row.names = FALSE)
}
