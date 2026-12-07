.libPaths(c('renv/library', .libPaths()))
source('code/R/calibration_data.R')
stopifnot(requireNamespace('sf', quietly = TRUE))

city_sources <- list(
  philadelphia = list(endpoint = paste0(
    'https://services.arcgis.com/fLeGjb7u4uXqeF9q/arcgis/rest/services/',
    'Zoning_BaseDistricts/FeatureServer/0/query'),
    fields = 'objectid,code,zoninggroup', object_id = 'objectid',
    rule_field = 'code'),
  pittsburgh = list(endpoint = paste0(
    'https://services1.arcgis.com/YZCmUqbcsUpOKfj7/arcgis/rest/services/',
    'PGHWebZoning/FeatureServer/0/query'),
    fields = 'OBJECTID,zon_new,full_zoning_type,status,municode',
    object_id = 'OBJECTID', rule_field = 'zon_new'))

geometry_reader <- function(source_url) {
  response <- curl::curl_fetch_memory(source_url,
    handle = curl::new_handle(timeout = 120))
  if (response$status_code != 200) stop('Zoning geometry API request failed.')
  geometries <- sf::st_read(rawToChar(response$content), quiet = TRUE)
  stopifnot(nrow(geometries) > 0, sf::st_crs(geometries)$epsg == 4326)
  result <- sf::st_drop_geometry(geometries)
  result$geometry_wkt <- sf::st_as_text(sf::st_geometry(geometries),
    digits = 16)
  result
}

for (city in names(city_sources)) {
  definition <- city_sources[[city]]
  count_url <- public_query_url(definition$endpoint,
    list(f = 'json', where = '1=1', returnCountOnly = 'true'))
  count_reader <- function(source_url) {
    data.frame(records = read_calibration_json(source_url)$count)
  }
  count_rows <- cache_calibration_table(
    paste0('zoning/', city, '_count.csv'), count_url, count_reader,
    paste('City of', city, 'base zoning record count'),
    'Public API record-count fact; retain city attribution')
  expected_count <- as.integer(count_rows$records)
  pages <- list()
  offset <- 0L
  while (offset < expected_count) {
    source_url <- public_query_url(definition$endpoint, list(
      f = 'geojson', where = '1=1', outFields = definition$fields,
      outSR = 4326, returnGeometry = 'true',
      orderByFields = definition$object_id, resultOffset = offset,
      resultRecordCount = 2000))
    page_rows <- cache_calibration_table(
      sprintf('zoning/%s_%05d.csv', city, offset), source_url,
      geometry_reader, paste('City of', city, 'current base zoning'),
      paste('Public city API for analysis; retain city attribution.',
        'Raw geometry redistribution not certified; cache is ignored.'))
    pages[[length(pages) + 1]] <- page_rows
    # Servers may return fewer records than requested. Advance by the
    # received count, then verify the final total and unique IDs.
    offset <- offset + nrow(page_rows)
  }
  zoning_rows <- do.call(rbind, pages)
  stopifnot(nrow(zoning_rows) == expected_count,
    !anyDuplicated(zoning_rows[[definition$object_id]]))
  zoning_rows$zone_code <- zoning_rows[[definition$rule_field]]
  zoning_rows$source_city <- city
  dir.create('data/cleaned', recursive = TRUE, showWarnings = FALSE)
  write.csv(zoning_rows, paste0('data/cleaned/', city, '_zoning_geometry.csv'),
    row.names = FALSE, na = '')
  cat(city, 'zone polygons:', nrow(zoning_rows), '\n')
  print(sort(table(zoning_rows$zone_code), decreasing = TRUE)[1:10])
}
