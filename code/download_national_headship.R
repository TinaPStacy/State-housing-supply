# Official 2000 downloads use the owner's approved Census exception.
# Current microdata use the Census API and a local, ignored API key.
.libPaths(c('renv/library', .libPaths()))
source('code/R/shortage_data.R')
source('code/R/calibration_data.R')
lookup <- read.csv('data/state_lookup.csv', colClasses = 'character')
folders <- read.csv('data/raw/national/pums2000_folders.csv',
  colClasses = 'character')
stopifnot(nrow(folders) == 51, !anyNA(folders$state_fips))
directory <- 'data/raw/national/pums2000'
dir.create(directory, recursive = TRUE, showWarnings = FALSE)
dir.create('data/raw/pums2000', recursive = TRUE, showWarnings = FALSE)
folders$filename <- paste0('REVISEDPUMS5_', folders$state_fips, '.TXT')
folders$source_url <- paste0(folders$source_root, folders$folder,
  folders$filename)
folders$local_path <- file.path(directory, folders$filename)
folders$local_path[folders$state_fips == '42'] <-
  'data/raw/pums2000/REVISEDPUMS5_42.TXT'
write.csv(folders, 'data/raw/national/pums2000_manifest.csv',
  row.names = FALSE)
missing <- which(!file.exists(folders$local_path))
for (batch in split(missing, ceiling(seq_along(missing) / 3))) {
  destinations <- paste0(folders$local_path[batch], '.partial')
  result <- curl::multi_download(folders$source_url[batch], destinations,
    progress = FALSE, timeout = 1200, connecttimeout = 60,
    multi_timeout = 1500, accept_encoding = '')
  stopifnot(all(c('success', 'status_code') %in% names(result)))
  for (position in seq_along(batch)) {
    index <- batch[position]
    stopifnot(result$success[position], result$status_code[position] == 200,
      file.info(destinations[position])$size > 1000000)
    connection <- file(destinations[position], 'rb')
    first <- readChar(connection, 1, useBytes = TRUE)
    close(connection)
    stopifnot(first == 'H', file.rename(destinations[position],
      folders$local_path[index]))
    metadata <- data.frame(source_filename = folders$filename[index],
      source_url = folders$source_url[index],
      retrieved_utc = format(Sys.time(), tz = 'UTC', usetz = TRUE),
      md5 = unname(tools::md5sum(folders$local_path[index])),
      rights = 'Public US Census federal data',
      acquisition_exception = 'Owner-approved official 2000 downloads')
    write.csv(metadata, paste0(folders$local_path[index], '.metadata.csv'),
      row.names = FALSE)
    cat('2000 sample downloaded:', folders$state_fips[index], '\n')
  }
}

endpoint <- 'https://api.census.gov/data/2024/acs/acs1/pums'
variables <- c('SERIALNO', 'SPORDER', 'PWGTP', 'WGTP', 'TYPEHUGQ',
  'RELSHIPP', 'AGEP', 'SEX', 'MAR', 'SCHL', 'ESR', 'PUMA', 'PINCP',
  'ADJINC', 'ADJHSG', 'NP', 'TEN', 'GRNTP', 'BDSP', 'BLD', 'YRBLT',
  'RMSP', 'PLM', 'KIT')
age_ranges <- c('15:24', '25:34', '35:44', '45:54', '55:64',
  '65:74', '75:84', '85:99')
cache_current_cohort <- function(state_fips, lower_age, upper_age,
  tag, variables, endpoint, directory) {
    source_url <- paste0(endpoint, '?get=', paste(variables, collapse = ','),
      '&for=state:', state_fips, '&AGEP=', lower_age, ':', upper_age)
    path <- file.path(directory, paste0('pums2024_', state_fips,
      '_age', tag, '.csv'))
    metadata_path <- sub('[.]csv$', '.metadata.csv', path)
    if (file.exists(path)) {
      metadata <- read.csv(metadata_path)
      stopifnot(metadata$source_url == source_url,
        metadata$md5 == unname(tools::md5sum(path)))
      return(path)
    }
    response <- NULL
    for (attempt in 1:4) {
      response <- tryCatch(read_shortage_api(source_url),
        error = function(error) NULL)
      if (!is.null(response)) break
      Sys.sleep(attempt * 2)
    }
    if (is.null(response)) stop('Census API failed after retries: ', source_url)
    stopifnot(is.matrix(response), nrow(response) > 1)
    header <- response[1, ]
    for (field in unique(header[duplicated(header)])) {
      indices <- which(header == field)
      stopifnot(all(response[-1, indices[1]] == response[-1, indices[2]]))
    }
    keep <- !duplicated(header)
    raw <- as.data.frame(response[-1, keep, drop = FALSE],
      stringsAsFactors = FALSE)
    names(raw) <- header[keep]
    stopifnot(all(variables %in% names(raw)),
      !anyDuplicated(raw[c('SERIALNO', 'SPORDER')]))
    # Split large requests instead of assuming a potentially capped
    # response contains the entire age group.
    if (nrow(raw) >= 50000) {
      stopifnot(lower_age < upper_age)
      midpoint <- floor((lower_age + upper_age) / 2)
      return(c(cache_current_cohort(state_fips, lower_age, midpoint,
        paste0(tag, 'a'), variables, endpoint, directory),
        cache_current_cohort(state_fips, midpoint + 1, upper_age,
          paste0(tag, 'b'), variables, endpoint, directory)))
    }
    write.csv(raw, path, row.names = FALSE)
    metadata <- data.frame(source_url, records = nrow(raw),
      retrieved_utc = format(Sys.time(), tz = 'UTC', usetz = TRUE),
      md5 = unname(tools::md5sum(path)), rights = 'Public US Census data')
    write.csv(metadata, metadata_path, row.names = FALSE)
    path
}
directory <- 'data/raw/national/pums2024'
dir.create(directory, recursive = TRUE, showWarnings = FALSE)
for (state_fips in lookup$state_fips) {
  paths <- list()
  for (age_index in seq_along(age_ranges)) {
    bounds <- as.integer(strsplit(age_ranges[age_index], ':')[[1]])
    paths[[age_index]] <- cache_current_cohort(state_fips, bounds[1],
      bounds[2], as.character(age_index), variables, endpoint, directory)
  }
  write.csv(data.frame(local_path = unlist(paths)),
    file.path(directory, paste0('manifest_', state_fips, '.csv')),
    row.names = FALSE)
  cat('2024 API cohorts verified:', state_fips, '\n')
}
