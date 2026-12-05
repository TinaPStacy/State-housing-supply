# Run from the root. All API inputs are cached as CSV with provenance.
source('code/R/shortage_data.R')
source('code/R/annual_shortage.R')
baseline <- load_shortage_year(2000)
years <- setdiff(2010:2024, 2020)
results <- lapply(years, function(year) {
  message('Preparing state shortage inputs: ', year)
  estimate_annual_shortage(load_shortage_year(year), baseline)
})
result <- do.call(rbind, results)
result <- result[order(result$state_fips, result$period), ]
stopifnot(nrow(result) == 51 * length(years),
  !anyDuplicated(result[c('state_fips', 'period')]),
  all(result$lower <= result$shortage), all(result$upper >= result$shortage))
for (destination in c('output/publication', 'code/app/static/data')) {
  write.csv(result, file.path(destination, 'state_shortages.csv'),
    row.names = FALSE)
}
print(subset(result, state_fips == '42' & period == max(period)))
print(aggregate(shortage ~ period, result, sum))
