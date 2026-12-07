.libPaths(c('renv/library', .libPaths()))
source('code/R/headship_inputs.R')
source('code/R/calibration_data.R')
source('code/R/national_data.R')
lookup <- read.csv('data/state_lookup.csv', colClasses = 'character')
cpi_url <- public_query_url(
  'https://fred.stlouisfed.org/graph/fredgraph.csv',
  list(id = 'CPIAUCNS', cosd = '1999-01-01', coed = '2024-12-31'))
cpi_reader <- function(source_url) {
  response <- curl::curl_fetch_memory(source_url)
  stopifnot(response$status_code == 200)
  read.csv(text = rawToChar(response$content), colClasses = 'character')
}
cpi <- cache_national_table('cpi_1999_2024.csv', cpi_url, cpi_reader,
  'Public BLS CPI through FRED; public domain, citation requested')
cpi$year <- as.integer(substr(cpi$observation_date, 1, 4))
cpi$index <- as.numeric(cpi$CPIAUCNS)
reference_cpi <- mean(cpi$index[cpi$year == 1999])
current_cpi <- mean(cpi$index[cpi$year == 2024])
base_rent_cpi <- cpi$index[cpi$observation_date == '2000-04-01']
stopifnot(length(base_rent_cpi) == 1, is.finite(reference_cpi),
  is.finite(current_cpi), sum(cpi$year == 1999) == 12,
  sum(cpi$year == 2024) == 12)
directory <- 'data/cleaned/national/headship'
dir.create(directory, recursive = TRUE, showWarnings = FALSE)
for (year in c(2000, 2024)) {
  for (state_fips in lookup$state_fips) {
    stem <- file.path(directory, paste0(year, '_', state_fips))
    metadata_path <- paste0(stem, '_inputs.metadata.csv')
    if (year == 2000) {
      inputs <- paste0('data/cleaned/national/pums2000/pums2000_',
        state_fips, c('_housing.csv', '_persons.csv'))
      stopifnot(all(file.exists(inputs)))
    } else {
      manifest_path <- paste0('data/raw/national/pums2024/manifest_',
        state_fips, '.csv')
      stopifnot(file.exists(manifest_path))
      inputs <- read.csv(manifest_path)$local_path
    }
    signature <- paste(unname(tools::md5sum(c(inputs,
      'code/R/headship_inputs.R', 'code/build_national_headship_inputs.R',
      'data/raw/national/cpi_1999_2024.csv'))), collapse = ':')
    if (file.exists(metadata_path) &&
        !'--rebuild' %in% commandArgs(trailingOnly = TRUE)) {
      metadata <- read.csv(metadata_path)
      if (metadata$signature == signature) {
        cat('Cached harmonized cells:', year, state_fips, '\n')
        next
      }
    }
    if (year == 2000) {
      housing <- data.table::fread(inputs[1], data.table = FALSE,
        colClasses = list(character = c('serialno', 'puma',
          'super_puma', 'msa')))
      persons <- data.table::fread(inputs[2], data.table = FALSE,
        colClasses = list(character = 'serialno'))
      stopifnot(!anyDuplicated(housing$serialno))
      match_housing <- match(persons$serialno, housing$serialno)
      stopifnot(!anyNA(match_housing))
      persons$puma <- housing$puma[match_housing]
      persons$unit_type <- housing$unit_type[match_housing]
      persons <- persons[persons$unit_type == 0 & persons$age >= 15 &
        persons$weight > 0, ]
      persons$householder <- as.integer(persons$relationship == 1)
      persons$education_group <- ifelse(persons$education <= 8, 1,
        ifelse(persons$education <= 12, 2, 3))
      persons$employment_group <- ifelse(
        persons$employment %in% c(1, 2, 4, 5), 1,
        ifelse(persons$employment == 3, 2, 3))
      persons$marital_group <- ifelse(persons$marital_status == 1, 1,
        ifelse(persons$marital_status == 5, 2, 3))
      rentals <- housing[housing$unit_type == 0 & housing$tenure == 3 &
        housing$gross_rent > 0 & housing$gross_rent < 9999, ]
      midpoints <- c(1999, 1996.5, 1992, 1985, 1975, 1965, 1955,
        1945, 1930)
      rentals$age_band <- cut(2000 - midpoints[rentals$year_built],
        c(-Inf, 19, 49, Inf), labels = FALSE)
      rentals$gross_rent <- rentals$gross_rent * reference_cpi / base_rent_cpi
    } else {
      tables <- lapply(inputs, function(path) {
        data.table::fread(path, data.table = FALSE,
          colClasses = list(character = 'SERIALNO'))
      })
      raw <- do.call(rbind, tables)
      stopifnot(!anyDuplicated(raw[c('SERIALNO', 'SPORDER')]))
      raw <- raw[raw$TYPEHUGQ == 1 & raw$AGEP >= 15 & raw$PWGTP > 0, ]
      # The API returns ADJINC as a decimal and ADJHSG in millionths.
      income_factor <- as.numeric(raw$ADJINC)
      stopifnot(all(is.finite(income_factor)),
        all(income_factor > 0.5 & income_factor < 2))
      persons <- data.frame(puma = sprintf('%05d', raw$PUMA),
        age = raw$AGEP, sex = raw$SEX, weight = raw$PWGTP,
        householder = as.integer(raw$RELSHIPP == 20),
        personal_income = as.numeric(raw$PINCP) * income_factor *
          reference_cpi / current_cpi,
        education_group = ifelse(raw$SCHL < 16, 1,
          ifelse(raw$SCHL <= 20, 2, 3)),
        employment_group = ifelse(raw$ESR %in% c(1, 2, 4, 5), 1,
          ifelse(raw$ESR == 3, 2, 3)),
        marital_group = ifelse(raw$MAR == 1, 1,
          ifelse(raw$MAR == 5, 2, 3)))
      head <- raw[which(raw$RELSHIPP == 20 & raw$TEN == 3 &
        raw$GRNTP > 0), ]
      stopifnot(!anyDuplicated(head$SERIALNO))
      housing_factor <- as.numeric(head$ADJHSG) / 1000000
      stopifnot(all(is.finite(housing_factor)),
        all(housing_factor > 0.5 & housing_factor < 2))
      vintage <- ifelse(head$YRBLT >= 2020, head$YRBLT,
        ifelse(head$YRBLT == 1939, 1930, head$YRBLT + 5))
      rentals <- data.frame(puma = sprintf('%05d', head$PUMA),
        weight = head$WGTP, gross_rent = as.numeric(head$GRNTP) *
          housing_factor * reference_cpi / current_cpi,
        bedrooms = head$BDSP, building_size = head$BLD,
        age_band = cut(2024 - vintage, c(-Inf, 19, 49, Inf),
          labels = FALSE), rooms = head$RMSP,
        complete_plumbing = head$PLM, complete_kitchen = head$KIT)
      rm(raw, tables, head)
    }
    stopifnot(all(is.finite(persons$personal_income)),
      all(is.finite(rentals$gross_rent)))
    result <- headship_person_cells(persons)
    statistics <- headship_rent_statistics(rentals)
    stopifnot(all(result$areas$puma %in% statistics$means$puma))
    write.csv(result$cells, paste0(stem, '_cells.csv'), row.names = FALSE)
    write.csv(result$areas, paste0(stem, '_areas.csv'), row.names = FALSE)
    for (name in names(statistics)) {
      write.csv(statistics[[name]], paste0(stem, '_rent_', name, '.csv'),
        row.names = FALSE)
    }
    write.csv(data.frame(year, state_fips, signature,
      adult_population = sum(result$cells$population),
      householders = sum(result$cells$householders),
      rental_observations = nrow(rentals)), metadata_path, row.names = FALSE)
    cat('Harmonized adult cells and rental inputs:', year, state_fips, '\n')
    rm(persons, rentals, result, statistics)
    gc(verbose = FALSE)
  }
}
