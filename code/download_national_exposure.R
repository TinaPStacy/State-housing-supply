.libPaths(c('renv/library', .libPaths()))
source('code/R/calibration_data.R')
source('code/R/national_data.R')
source('code/R/shortage_data.R')
stopifnot(requireNamespace('RANN', quietly = TRUE))
lookup <- read.csv('data/state_lookup.csv', colClasses = 'character')
federal_rights <- 'Public US Census federal statistical and geographic data'
acs_reader <- function(source_url) {
  result <- NULL
  for (attempt in 1:4) {
    result <- tryCatch(read_shortage_api(source_url),
      error = function(error) NULL)
    if (!is.null(result)) break
    Sys.sleep(attempt * 2)
  }
  stopifnot(is.matrix(result), nrow(result) > 1)
  rows <- as.data.frame(result[-1, , drop = FALSE])
  names(rows) <- result[1, ]
  rows
}
state_variables <- c('NAME', 'B25024_001E', 'B25024_002E', 'B25024_003E',
  'B25034_001E', 'B25034_002E', 'B25034_003E')
state_url <- paste0('https://api.census.gov/data/2024/acs/acs5?get=',
  paste(state_variables, collapse = ','), '&for=state:*')
state_context <- cache_national_table('acs2024_state_exposure.csv',
  state_url, acs_reader,
  federal_rights)

stop_endpoint <- paste0('https://services.arcgis.com/xOi1kZaI0eWDREZv/',
  'arcgis/rest/services/NTAD_National_Transit_Map_Stops/FeatureServer/0/query')
transit_pages <- list()
offset <- 0L
repeat {
  source_url <- public_query_url(stop_endpoint, list(f = 'json',
    where = paste("stop_type LIKE '%0%' OR stop_type LIKE '%1%' OR",
      "stop_type LIKE '%2%'"), outFields = '*', returnGeometry = 'false',
    orderByFields = 'OBJECTID', resultRecordCount = 2000,
    resultOffset = offset))
  rows <- cache_national_table(sprintf('rail/stops_%06d.csv', offset),
    source_url, read_arcgis_attributes,
    'BTS NTM public data; retain BTS, agency attribution and feed licenses')
  transit_pages[[length(transit_pages) + 1]] <- rows
  if (nrow(rows) < 2000) break
  offset <- offset + nrow(rows)
}
stops <- do.call(rbind, transit_pages)
types <- strsplit(stops$stop_type, ';', fixed = TRUE)
stops <- stops[vapply(types, function(value) {
  any(value %in% c('0', '1', '2'))
}, logical(1)), ]
agency_endpoint <- sub('Stops/FeatureServer/0/query',
  'Agencies/FeatureServer/0/query', stop_endpoint, fixed = TRUE)
stop_agencies <- strsplit(stops$ntd_id, ';', fixed = TRUE)
agency_ids <- sort(unique(unlist(stop_agencies)))
batches <- split(agency_ids, ceiling(seq_along(agency_ids) / 20))
agencies <- do.call(rbind, lapply(seq_along(batches), function(index) {
  ids <- paste(sprintf("'%s'", batches[[index]]), collapse = ',')
  agency_url <- public_query_url(agency_endpoint, list(f = 'json',
    where = paste0('NTD_ID IN (', ids, ')'),
    outFields = 'NTD_ID,Agency_Name,License', returnGeometry = 'false'))
  cache_national_table(sprintf('rail/agencies_rail_%02d.csv', index),
    agency_url, read_arcgis_attributes,
    'BTS NTM public agency records and feed licenses')
}))
agency_keys <- agencies$NTD_ID
agency_names <- agencies$Agency_Name
key_match <- match(unlist(stop_agencies), agency_keys)
stopifnot(!anyNA(key_match))
eligible <- vapply(stop_agencies, function(ids) {
  names <- agency_names[match(ids, agency_keys)]
  any(ids != '30057' & !grepl(
    'amtrak|intercity rail|alaska railroad|via rail', names,
    ignore.case = TRUE))
}, logical(1))
stops <- stops[eligible, ]
points <- unique(stops[c('stop_lon', 'stop_lat')])
points[] <- lapply(points, as.numeric)

base_endpoint <- paste0('https://tigerweb.geo.census.gov/arcgis/rest/',
  'services/Census2020/tigerWMS_Census2020/MapServer/')
state_geometry_url <- public_query_url(paste0(base_endpoint, '80/query'),
  list(f = 'geojson', where = '1=1', outFields = 'STATE,NAME,HU100',
    outSR = 4326, maxAllowableOffset = 0.05, returnGeometry = 'true'))
geometry_reader <- function(source_url) {
  response <- curl::curl_fetch_memory(source_url)
  stopifnot(response$status_code == 200)
  geometry <- sf::st_read(rawToChar(response$content), quiet = TRUE)
  rows <- sf::st_drop_geometry(geometry)
  rows$geometry_wkt <- sf::st_as_text(sf::st_geometry(geometry), digits = 12)
  rows
}
states <- cache_national_table('state_geometry.csv', state_geometry_url,
  geometry_reader, federal_rights)
states <- states[states$STATE %in% lookup$state_fips, ]
stopifnot(nrow(states) == 51)
geometries <- sf::st_as_sfc(states$geometry_wkt, crs = 4326)
offset <- 0L
repeat {
  source_url <- public_query_url(paste0(base_endpoint, '8/query'),
    list(f = 'json', where = 'HU100 > 0',
      outFields = 'STATE,GEOID,HU100', orderByFields = 'GEOID',
      returnGeometry = 'false', resultRecordCount = 50000,
      resultOffset = offset))
  rows <- cache_national_table(sprintf('bg2020_%06d.csv', offset),
    source_url, read_arcgis_attributes, federal_rights)
  if (nrow(rows) < 50000) break
  offset <- offset + nrow(rows)
}
dir.create('data/cleaned/national/rail', recursive = TRUE,
  showWarnings = FALSE)
for (state_fips in lookup$state_fips) {
  index <- match(state_fips, states$STATE)
  bounds <- sf::st_bbox(geometries[index])
  local_stops <- points[points$stop_lon >= bounds['xmin'] - 0.1 &
    points$stop_lon <= bounds['xmax'] + 0.1 &
    points$stop_lat >= bounds['ymin'] - 0.1 &
    points$stop_lat <= bounds['ymax'] + 0.1, ]
  pages <- list()
  if (nrow(local_stops)) {
    batches <- split(seq_len(nrow(local_stops)),
      ceiling(seq_len(nrow(local_stops)) / 500))
    for (batch_index in seq_along(batches)) {
      batch <- local_stops[batches[[batch_index]], ]
      geometry <- jsonlite::toJSON(list(points = unname(as.matrix(batch)),
        spatialReference = list(wkid = 4326)), auto_unbox = TRUE)
      offset <- 0L
      repeat {
        parameters <- list(f = 'json',
          where = paste0("STATE = '", state_fips, "' AND HU100 > 0"),
          geometry = geometry, geometryType = 'esriGeometryMultipoint',
          inSR = 4326, distance = 3218.688, units = 'esriSRUnit_Meter',
          spatialRel = 'esriSpatialRelIntersects',
          outFields = 'GEOID,STATE,COUNTY,HU100,INTPTLON,INTPTLAT',
          orderByFields = 'GEOID', returnGeometry = 'false',
          resultRecordCount = 50000, resultOffset = offset)
        endpoint <- paste0(base_endpoint, '10/query')
        identity <- paste0(endpoint, '#POST=',
          jsonlite::toJSON(parameters, auto_unbox = TRUE))
        reader <- function(source_url) {
          parts <- strsplit(source_url, '#POST=', fixed = TRUE)[[1]]
          stopifnot(length(parts) == 2)
          query <- jsonlite::fromJSON(parts[2], simplifyVector = FALSE)
          response <- post_national_query(parts[1], query)
          if (!length(response$features)) {
            return(data.frame(GEOID = character(), STATE = character(),
              COUNTY = character(), HU100 = character(),
              INTPTLON = character(), INTPTLAT = character()))
          }
          response$features$attributes
        }
        rows <- cache_national_table(sprintf(
          'rail/blocks_%s_%02d_%06d.csv', state_fips, batch_index, offset),
          identity, reader, federal_rights)
        pages[[length(pages) + 1]] <- rows
        if (nrow(rows) < 50000) break
        offset <- offset + nrow(rows)
      }
    }
  }
  if (length(pages)) {
    blocks <- unique(do.call(rbind, pages))
    stopifnot(!anyDuplicated(blocks$GEOID))
    blocks$nearest_rail_meters <- spherical_nearest(
      as.numeric(blocks$INTPTLON), as.numeric(blocks$INTPTLAT),
      local_stops$stop_lon, local_stops$stop_lat)
  } else {
    blocks <- data.frame(GEOID = character(), STATE = character(),
      COUNTY = character(), HU100 = character(), INTPTLON = character(),
      INTPTLAT = character(), nearest_rail_meters = numeric())
  }
  write.csv(blocks, paste0('data/cleaned/national/rail/blocks_',
    state_fips, '.csv'), row.names = FALSE)
  bg_url <- paste0('https://api.census.gov/data/2024/acs/acs5?get=',
    paste(state_variables[-1], collapse = ','),
    '&for=block%20group:*&in=state:', state_fips,
    '&in=county:*&in=tract:*')
  cache_national_table(paste0('acs2024_bg_', state_fips, '.csv'), bg_url,
    acs_reader, federal_rights)
  cat('State rail catchments and construction context:', state_fips, '\n')
}
