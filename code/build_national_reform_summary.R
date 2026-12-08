# Run after publishing state benchmark paths and shortfalls.
directory <- 'code/app/static/data'
read_table <- function(name) {
  read.csv(file.path(directory, paste0(name, '.csv')),
    colClasses = c(state_fips = 'character'))
}
gaps <- subset(read_table('national_shortfalls'), year == 2024 &
  specification == 'demographic_controls' & rent_percentile == 25 &
  vacancy_target == 0.05)
path <- subset(read_table('national_benchmark_paths'), policy_year == 5)
pa <- subset(read_table('pa_benchmark_comparison'), policy_year == 5)
columns <- c('state_fips', 'scenario', 'setting', 'additional_net_homes')
paths <- rbind(path[columns], pa[columns])
high <- subset(paths, setting == 'high')
stopifnot(nrow(gaps) == 51, !anyDuplicated(gaps$state_fips),
  setequal(gaps$state_fips, high$state_fips),
  !anyDuplicated(high[1:2]), all(table(high$state_fips) == 5),
  all(is.finite(high$additional_net_homes)),
  all(high$additional_net_homes >= 0), all(gaps$shortfall >= 0))
stack <- aggregate(additional_net_homes ~ state_fips, high, sum)
gap <- gaps$shortfall[match(stack$state_fips, gaps$state_fips)]
credited <- pmin(gap, stack$additional_net_homes)
by_state <- data.frame(state_fips = stack$state_fips, gap_2024 = gap,
  high_reform_sum = stack$additional_net_homes, credited, remaining = gap - credited)
national <- data.frame(gap_year = 2024, reform_end_year = 2031,
  jurisdictions = nrow(by_state), gap = sum(gap),
  high_reform_sum = sum(stack$additional_net_homes),
  credited = sum(credited), remaining = sum(by_state$remaining),
  share = sum(credited) / sum(gap))
write.csv(by_state, file.path(directory, 'national_reform_by_state.csv'),
  row.names = FALSE)
write.csv(national, file.path(directory, 'national_reform_summary.csv'),
  row.names = FALSE)
