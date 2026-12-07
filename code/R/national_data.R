#' Cache a public national API table, including empty spatial results.
#' @param filename Relative CSV path below data/raw/national.
#' @param source_url Credential-free API source identifier.
#' @param reader Function returning a data frame from source_url.
#' @param rights Verified source rights statement.
#' @return Data frame with identifiers preserved as character strings.
cache_national_table <- function(filename, source_url, reader, rights) {
  path <- file.path('data/raw/national', filename)
  metadata_path <- sub('[.]csv$', '.metadata.csv', path)
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  if (!file.exists(path)) {
    message('Fetching national data: ', filename)
    result <- reader(source_url)
    stopifnot(is.data.frame(result))
    write.csv(result, path, row.names = FALSE, na = '')
    write.csv(data.frame(source_url, records = nrow(result), rights,
      retrieved_utc = format(Sys.time(), tz = 'UTC', usetz = TRUE),
      md5 = unname(tools::md5sum(path))), metadata_path, row.names = FALSE)
  }
  metadata <- read.csv(metadata_path)
  stopifnot(metadata$source_url == source_url,
    metadata$md5 == unname(tools::md5sum(path)))
  read.csv(path, colClasses = 'character', check.names = FALSE)
}

#' Query public ArcGIS data with a reproducible form-encoded POST body.
#' @param endpoint Public query endpoint.
#' @param parameters Named list of documented query parameters.
#' @return Parsed JSON response.
post_national_query <- function(endpoint, parameters) {
  body <- paste(names(parameters), vapply(parameters, function(value) {
    utils::URLencode(as.character(value), reserved = TRUE)
  }, character(1)), sep = '=', collapse = '&')
  response <- NULL
  for (attempt in 1:4) {
    response <- tryCatch(curl::curl_fetch_memory(endpoint,
      handle = curl::new_handle(postfields = body, timeout = 180,
        connecttimeout = 30)), error = function(error) NULL)
    if (!is.null(response) && response$status_code == 200) break
    Sys.sleep(attempt * 2)
  }
  if (is.null(response) || response$status_code != 200) {
    stop('Public spatial query failed.')
  }
  result <- jsonlite::fromJSON(rawToChar(response$content))
  if (!is.null(result$error)) stop('Spatial API rejected the query.')
  result
}

#' Compute exact nearest distances on a spherical Earth using a k-d tree.
#' @param longitude Point longitudes.
#' @param latitude Point latitudes.
#' @param stop_longitude Qualifying stop longitudes.
#' @param stop_latitude Qualifying stop latitudes.
#' @return Nearest great-circle distance in meters.
spherical_nearest <- function(longitude, latitude, stop_longitude,
  stop_latitude) {
  coordinates <- function(longitude, latitude) {
    longitude <- longitude * pi / 180
    latitude <- latitude * pi / 180
    cbind(cos(latitude) * cos(longitude),
      cos(latitude) * sin(longitude), sin(latitude))
  }
  if (!length(longitude)) return(numeric())
  if (!length(stop_longitude)) return(rep(Inf, length(longitude)))
  distance <- RANN::nn2(coordinates(stop_longitude, stop_latitude),
    coordinates(longitude, latitude), k = 1)$nn.dists[, 1]
  2 * 6371008.8 * asin(pmin(1, distance / 2))
}
