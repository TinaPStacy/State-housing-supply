#' Retrieve a Census JSON response without exposing the API credential.
#' @param source_url Public URL without a credential.
#' @return Parsed JSON response.
read_shortage_api <- function(source_url) {
  key <- Sys.getenv('CENSUS_API_KEY')
  request_url <- if (nzchar(key)) paste0(source_url,
    if (grepl('?', source_url, fixed = TRUE)) '&' else '?', 'key=', key)
    else source_url
  tryCatch(suppressWarnings(jsonlite::fromJSON(request_url)),
    error = function(error) stop('Census request failed: ', source_url))
}

#' Cache official variable definitions as a CSV dictionary.
#' @param dataset Dataset path relative to the Census API data endpoint.
#' @param group Census table identifier.
#' @return Estimate variables and official labels.
shortage_dictionary <- function(dataset, group) {
  dir.create('data/raw/shortage', recursive = TRUE, showWarnings = FALSE)
  stem <- paste(gsub('/', '_', dataset), group, sep = '_')
  path <- file.path('data/raw/shortage', paste0(stem, '_dictionary.csv'))
  source_url <- paste0('https://api.census.gov/data/', dataset,
    '/groups/', group, '.json')
  if (!file.exists(path)) {
    variables <- read_shortage_api(source_url)$variables
    codes <- names(variables)
    pattern <- if (grepl('acs', dataset)) paste0('^', group, '_[0-9]+E$')
      else paste0('^', group, '[0-9]+$')
    codes <- sort(codes[grepl(pattern, codes)])
    result <- data.frame(variable = codes,
      label = vapply(variables[codes], function(row) row$label, character(1)),
      source_url = source_url)
    stopifnot(nrow(result) > 0)
    write.csv(result, path, row.names = FALSE)
  }
  read.csv(path, stringsAsFactors = FALSE)
}

#' Download all state estimates from a documented Census table.
#' @param dataset Census dataset path.
#' @param group Table identifier.
#' @return State-level raw estimates, cached with checksum/provenance.
download_shortage_table <- function(dataset, group) {
  dictionary <- shortage_dictionary(dataset, group)
  stem <- paste(gsub('/', '_', dataset), group, sep = '_')
  path <- file.path('data/raw/shortage', paste0(stem, '.csv'))
  metadata_path <- sub('.csv$', '.metadata.csv', path)
  source_url <- paste0('https://api.census.gov/data/', dataset,
    '?get=NAME,', paste(dictionary$variable, collapse = ','), '&for=state:*')
  if (!file.exists(path)) {
    response <- read_shortage_api(source_url)
    result <- as.data.frame(response[-1, ], stringsAsFactors = FALSE)
    names(result) <- response[1, ]
    stopifnot(nrow(result) >= 51)
    write.csv(result, path, row.names = FALSE)
    write.csv(data.frame(source_url = source_url,
      retrieved_utc = format(Sys.time(), tz = 'UTC', usetz = TRUE),
      csv_md5 = unname(tools::md5sum(path)),
      rights = 'Public US Census federal government data'),
      metadata_path, row.names = FALSE)
  }
  stopifnot(unname(tools::md5sum(path)) == read.csv(metadata_path)$csv_md5)
  result <- read.csv(path, colClasses = 'character')
  result <- result[result$state != '72', ]
  stopifnot(nrow(result) == 51, !anyDuplicated(result$state))
  result
}
