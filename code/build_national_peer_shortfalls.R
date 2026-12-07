.libPaths(c('renv/library', .libPaths()))

# Compare observed household formation in cheaper peers within broad age,
# sex, and positive-income groups. Bound rather than impute sparse cells.
directory <- 'output/national'
gaps <- read.csv(file.path(directory, 'state_shortfalls.csv'),
  colClasses = c(state_fips = 'character'))
central <- subset(gaps, specification == 'demographic_controls' &
  rent_percentile == 25 & vacancy_target == 0.05)
results <- list()
for (year in c(2000, 2024)) {
  stock <- central[central$year == year, ]
  areas <- read.csv(file.path(directory, paste0('headship_areas_', year,
    '.csv')), colClasses = c(state_fips = 'character', puma = 'character'))
  peers <- data.table::fread(file.path(directory,
    paste0('headship_peers_', year, '.csv')))
  area_match <- match(peers$target_area, areas$area_id)
  peers <- peers[reference_log_rent <= areas$target_log_rent_p25[area_match] &
    reference_log_rent < areas$log_rent[area_match]]
  peer_index <- split(match(peers$reference_area, areas$area_id),
    peers$target_area)
  counts <- function() matrix(0, nrow(areas), 24L)
  population <- householders <- sample_size <- counts()
  for (state_fips in stock$state_fips) {
    cells <- data.table::fread(paste0('data/cleaned/national/headship/',
      year, '_', state_fips, '_cells.csv'),
      colClasses = list(character = 'puma'))
    cells[, group := pmin(6L, age_group) + 6L * (sex - 1L) +
      12L * (income_group > 1L)]
    totals <- cells[, lapply(.SD, sum), by = .(puma, group),
      .SDcols = c('population', 'householders', 'sample_count')]
    index <- cbind(match(paste(year, state_fips, totals$puma, sep = ':'),
      areas$area_id), totals$group)
    population[index] <- totals$population
    householders[index] <- totals$householders
    sample_size[index] <- totals$sample_count
  }
  lower <- upper <- covered <- numeric(nrow(areas))
  for (index in seq_len(nrow(areas))) {
    selected <- peer_index[[areas$area_id[index]]]
    if (is.null(selected) && areas$target_log_rent_p25[index] >=
        areas$log_rent[index]) {
      covered[index] <- sum(population[index, ])
      next
    }
    supported <- colSums(sample_size[selected, , drop = FALSE]) >= 10
    rate <- colSums(householders[selected, , drop = FALSE]) /
      colSums(population[selected, , drop = FALSE])
    expected <- sum(population[index, supported] * rate[supported])
    lower[index] <- expected - sum(householders[index, ])
    upper[index] <- lower[index] + sum(population[index, !supported])
    covered[index] <- sum(population[index, supported])
  }
  for (row in seq_len(nrow(stock))) {
    selected <- areas$state_fips == stock$state_fips[row]
    bound <- c(sum(lower[selected]), sum(upper[selected])) *
      stock$reconciliation[row]
    required <- (stock$occupied[row] + bound) / 0.95 + stock$seasonal[row]
    positive <- pmax(0, required - stock$total[row])
    results[[length(results) + 1L]] <- data.frame(year,
      state_fips = stock$state_fips[row],
      coverage = sum(covered[selected]) / sum(population[selected, ]),
      peer_shortfall_lower = positive[1], peer_shortfall_upper = positive[2])
  }
}
results <- do.call(rbind, results)
stopifnot(nrow(results) == 102, all(results$coverage >= 0),
  all(results$coverage <= 1),
  all(results$peer_shortfall_lower <= results$peer_shortfall_upper))
write.csv(results, file.path(directory, 'peer_shortfalls.csv'),
  row.names = FALSE)
