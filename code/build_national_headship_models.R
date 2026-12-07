.libPaths(c('renv/library', .libPaths()))
source('code/R/headship_inputs.R')
source('code/R/national_headship_model.R')
lookup <- read.csv('data/state_lookup.csv', colClasses = 'character')
lookup$region <- as.character(state.region[
  match(lookup$state_name, state.name)])
lookup$region[lookup$state_fips == '11'] <- 'South'
stopifnot(!anyNA(lookup$region))
directory <- 'data/cleaned/national/headship'
output_directory <- 'output/national'
dir.create(output_directory, recursive = TRUE, showWarnings = FALSE)
coefficient_records <- list()
for (year in c(2000, 2024)) {
  information <- NULL
  right_hand <- NULL
  area_records <- list()
  for (state_fips in lookup$state_fips) {
    stem <- file.path(directory, paste0(year, '_', state_fips))
    xx <- read.csv(paste0(stem, '_rent_xx.csv'))
    xy <- read.csv(paste0(stem, '_rent_xy.csv'))
    terms <- unique(xx$term_row)
    matrix <- matrix(xx$value, length(terms), length(terms),
      dimnames = list(terms, terms))
    if (is.null(information)) {
      information <- matrix
      right_hand <- setNames(xy$value, xy$term)
    } else {
      information <- information + matrix
      right_hand <- right_hand + setNames(xy$value, xy$term)
    }
    means <- read.csv(paste0(stem, '_rent_means.csv'),
      colClasses = c(puma = 'character'))
    areas <- read.csv(paste0(stem, '_areas.csv'),
      colClasses = c(puma = 'character'))
    areas <- merge(areas, means, by = 'puma', all.x = TRUE, sort = FALSE)
    stopifnot(!anyNA(areas), !anyDuplicated(areas$puma))
    areas$state_fips <- state_fips
    areas$year <- year
    areas$region <- lookup$region[lookup$state_fips == state_fips]
    area_records[[state_fips]] <- areas
  }
  quality_coefficients <- solve(information, right_hand)
  standard_home <- data.frame(bedrooms = 2, building_size = 6, age_band = 2,
    rooms = 4, complete_plumbing = 1, complete_kitchen = 1)
  reference_design <- headship_quality_matrix(standard_home)
  areas <- do.call(rbind, area_records)
  row.names(areas) <- NULL
  areas$area_id <- paste(year, areas$state_fips, areas$puma, sep = ':')
  areas$log_rent <- areas$mean_log_rent -
    as.numeric(as.matrix(areas[terms]) %*% quality_coefficients) +
    as.numeric(reference_design %*% quality_coefficients)
  areas$standardized_rent_1999_dollars <- exp(areas$log_rent)
  peer_records <- list()
  for (index in seq_len(nrow(areas))) {
    income_difference <- abs(areas$median_worker_income /
      areas$median_worker_income[index] - 1)
    peers <- areas$region == areas$region[index] &
      income_difference <= 0.25 & seq_len(nrow(areas)) != index
    rule <- 'same_region_income_within_25_percent'
    if (sum(peers) < 10) {
      peers <- income_difference <= 0.25 & seq_len(nrow(areas)) != index
      rule <- 'all_regions_income_within_25_percent'
    }
    if (sum(peers) < 10) {
      peers[] <- FALSE
      ordered <- order(abs(log(areas$median_worker_income /
        areas$median_worker_income[index])))
      peers[head(ordered[ordered != index], 10)] <- TRUE
      rule <- 'ten_closest_worker_income_markets'
    }
    stopifnot(sum(peers) >= 10)
    areas$peer_rule[index] <- rule
    areas$peer_count[index] <- sum(peers)
    areas$maximum_peer_income_difference[index] <- max(income_difference[peers])
    for (quantile in c(0.1, 0.25, 0.5)) {
      field <- paste0('target_log_rent_p', quantile * 100)
      areas[index, field] <- min(areas$log_rent[index],
        headship_quantile(areas$log_rent[peers], areas$population[peers],
          quantile))
    }
    selected <- which(peers)
    peer_records[[index]] <- data.frame(target_area = areas$area_id[index],
      reference_area = areas$area_id[selected],
      reference_log_rent = areas$log_rent[selected])
  }
  write.csv(areas, file.path(output_directory,
    paste0('headship_areas_', year, '.csv')), row.names = FALSE)
  write.csv(do.call(rbind, peer_records), file.path(output_directory,
    paste0('headship_peers_', year, '.csv')), row.names = FALSE)
  write.csv(data.frame(term = names(quality_coefficients),
    coefficient = as.numeric(quality_coefficients)),
    file.path(output_directory, paste0('rent_quality_coefficients_',
      year, '.csv')), row.names = FALSE)
  for (include_marital in c(TRUE, FALSE)) {
    chunks <- list()
    for (state_fips in lookup$state_fips) {
      cells <- data.table::fread(file.path(directory,
        paste0(year, '_', state_fips, '_cells.csv')), data.table = FALSE,
        colClasses = list(character = 'puma'))
      local_areas <- areas[areas$state_fips == state_fips, ]
      cells$log_rent <- local_areas$log_rent[
        match(cells$puma, local_areas$puma)]
      chunks[[state_fips]] <- list(design = national_headship_design(cells,
          include_marital), population = cells$population,
        householders = cells$householders, puma = cells$puma,
        age_group = cells$age_group, log_rent = cells$log_rent)
    }
    model <- fit_national_headship(chunks)
    specification <- if (include_marital) 'demographic_controls' else
      'without_marital_control'
    records <- data.frame(year, specification,
      term = names(model$coefficients), coefficient = model$coefficients,
      conditional_cluster_se = model$conditional_se,
      clusters = model$clusters, iterations = model$iterations,
      interpretation = paste('Conditional association, not causal;',
        'SE fixes rent first stage and omits complex-survey inference'))
    coefficient_records[[length(coefficient_records) + 1]] <- records
    write.csv(data.frame(year, specification, state_fips = names(chunks),
      intercept = model$intercepts), file.path(output_directory,
      paste0('headship_intercepts_', year, '_', specification, '.csv')),
      row.names = FALSE)
    cat('Fitted', year, specification, 'log-rent coefficient',
      model$coefficients['log_rent'], '\n')
    rm(chunks, model)
    gc(verbose = FALSE)
  }
}
write.csv(do.call(rbind, coefficient_records),
  file.path(output_directory, 'headship_coefficients.csv'), row.names = FALSE)
