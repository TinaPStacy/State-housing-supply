#' Construct a credential-free URL for a public REST query.
#' @param endpoint Public API endpoint.
#' @param parameters Named list of query values.
#' @return Encoded query URL.
public_query_url <- function(endpoint, parameters) {
  encoded <- vapply(parameters, function(value) {
    utils::URLencode(as.character(value), reserved = TRUE)
  }, character(1))
  paste0(endpoint, '?', paste(names(encoded), encoded,
    sep = '=', collapse = '&'))
}

#' Read a public JSON response and reject failed or truncated requests.
#' @param source_url Credential-free source URL.
#' @return Parsed response.
read_calibration_json <- function(source_url) {
  for (attempt in 1:4) {
    response <- tryCatch(curl::curl_fetch_memory(source_url,
      handle = curl::new_handle(timeout = 180, connecttimeout = 30)),
      error = function(error) NULL)
    if (!is.null(response) && response$status_code == 200) {
      result <- tryCatch(jsonlite::fromJSON(rawToChar(response$content)),
        error = function(error) NULL)
      if (!is.null(result)) {
        if (!is.null(result$error)) stop('Public API returned an error.')
        return(result)
      }
    }
    Sys.sleep(attempt * 2)
  }
  stop('Public API did not return a complete JSON response after retries.')
}

#' Cache a tabular public API response with its source and checksum.
#' @param filename CSV name under data/raw/calibration.
#' @param source_url Credential-free query URL.
#' @param reader Function accepting the URL and returning a data frame.
#' @param source_name Source and vintage description.
#' @param rights Public reuse statement.
#' @return Cached data frame, preserving character identifiers.
cache_calibration_table <- function(filename, source_url, reader,
  source_name, rights) {
  raw_path <- file.path('data/raw/calibration', filename)
  metadata_path <- sub('[.]csv$', '.metadata.csv', raw_path)
  dir.create(dirname(raw_path), recursive = TRUE, showWarnings = FALSE)
  if (!file.exists(raw_path)) {
    result <- reader(source_url)
    stopifnot(is.data.frame(result), nrow(result) > 0)
    write.csv(result, raw_path, row.names = FALSE, na = '')
    metadata <- data.frame(source_url, source_name, rights,
      retrieved_utc = format(Sys.time(), tz = 'UTC', usetz = TRUE),
      csv_md5 = unname(tools::md5sum(raw_path)))
    write.csv(metadata, metadata_path, row.names = FALSE)
  }
  metadata <- read.csv(metadata_path, stringsAsFactors = FALSE)
  stopifnot(metadata$source_url == source_url,
    metadata$csv_md5 == unname(tools::md5sum(raw_path)))
  read.csv(raw_path, colClasses = 'character', check.names = FALSE)
}

#' Retrieve one page of an ArcGIS attribute query.
#' @param source_url Public ArcGIS query URL.
#' @return Attribute table, without geographic coordinates being rounded.
read_arcgis_attributes <- function(source_url) {
  response <- read_calibration_json(source_url)
  result <- response$features$attributes
  if (!is.data.frame(result)) stop('ArcGIS attributes are missing.')
  result
}
