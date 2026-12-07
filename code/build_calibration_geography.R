# Run from the repository root. No policy effect is estimated by this file.
.libPaths(c('renv/library', .libPaths()))
source('code/R/calibration_data.R')

transit_endpoint <- paste0(
  'https://services.arcgis.com/xOi1kZaI0eWDREZv/arcgis/rest/services/',
  'NTAD_National_Transit_Map_Stops/FeatureServer/0/query')
block_endpoint <- paste0(
  'https://tigerweb.geo.census.gov/arcgis/rest/services/Census2020/',
  'tigerWMS_Census2020/MapServer/10/query')
rights_census <- 'Public US Census federal data; attribution retained'
rights_transit <- paste('BTS NTM public data; retain BTS and agency credit;',
  'NTD-required feeds are public domain; legacy feeds may be CC BY 3.0 US')

# Include bordering stations because catchments may cross state boundaries.
transit_parameters <- list(f = 'json',
  where = paste('stop_lon > -81 AND stop_lon < -74 AND',
    'stop_lat > 39.5 AND stop_lat < 42.5 AND',
    "(stop_type LIKE '%0%' OR stop_type LIKE '%1%' OR",
    "stop_type LIKE '%2%')"),
  outFields = '*', returnGeometry = 'false', orderByFields = 'OBJECTID',
  resultRecordCount = 2000)
transit_pages <- list()
offset <- 0L
repeat {
  query <- c(transit_parameters, resultOffset = offset)
  source_url <- public_query_url(transit_endpoint, query)
  rows <- cache_calibration_table(
    sprintf('ntm_rail_candidates_%05d.csv', offset), source_url,
    read_arcgis_attributes, 'BTS National Transit Map Stops', rights_transit)
  transit_pages[[length(transit_pages) + 1]] <- rows
  if (nrow(rows) < 2000) break
  offset <- offset + 2000L
}
transit <- do.call(rbind, transit_pages)
stopifnot(!anyDuplicated(transit$OBJECTID))
route_types <- strsplit(transit$stop_type, ';', fixed = TRUE)
keep <- vapply(route_types, function(types) {
  any(types %in% c('0', '1', '2'))
}, logical(1))
transit <- transit[keep, ]
agency_endpoint <- sub('Stops/FeatureServer/0/query',
  'Agencies/FeatureServer/0/query', transit_endpoint, fixed = TRUE)
agency_ids <- paste(sprintf("'%s'", sort(unique(transit$ntd_id))),
  collapse = ',')
agency_url <- public_query_url(agency_endpoint, list(f = 'json',
  where = paste0('NTD_ID IN (', agency_ids, ')'), outFields = '*',
  returnGeometry = 'false'))
agencies <- cache_calibration_table('ntm_rail_candidate_agencies.csv',
  agency_url, read_arcgis_attributes, 'BTS NTM agency lookup', rights_transit)
stopifnot(all(transit$ntd_id %in% agencies$NTD_ID))
transit$agency_name <- agencies$Agency_Name[
  match(transit$ntd_id, agencies$NTD_ID)]

# Census block internal points are more granular than tract centroids.
# Housing counts are geographic reach, not newly eligible zoning capacity.
block_parameters <- list(f = 'json', where = "STATE = '42' AND HU100 > 0",
  outFields = paste('OBJECTID,GEOID,STATE,COUNTY,HU100,POP100,',
    'INTPTLON,INTPTLAT', sep = ''), returnGeometry = 'false',
  orderByFields = 'OBJECTID', resultRecordCount = 50000)
block_pages <- list()
offset <- 0L
repeat {
  source_url <- public_query_url(block_endpoint,
    c(block_parameters, resultOffset = offset))
  rows <- cache_calibration_table(
    sprintf('pa_2020_blocks_%06d.csv', offset), source_url,
    read_arcgis_attributes, 'Census 2020 TIGERweb blocks', rights_census)
  block_pages[[length(block_pages) + 1]] <- rows
  if (nrow(rows) < 50000) break
  offset <- offset + 50000L
}
blocks <- do.call(rbind, block_pages)
stopifnot(!anyDuplicated(blocks$GEOID), all(blocks$STATE == '42'))
blocks$housing_units <- as.numeric(blocks$HU100)
stopifnot(all(is.finite(blocks$housing_units)),
  all(blocks$housing_units > 0))

dir.create('data/cleaned', recursive = TRUE, showWarnings = FALSE)
write.csv(transit, 'data/cleaned/pa_rail_stop_candidates.csv',
  row.names = FALSE, na = '')
write.csv(blocks, 'data/cleaned/pa_2020_housing_block_points.csv',
  row.names = FALSE, na = '')
cat('Rail candidate stop records:', nrow(transit), '\n')
cat('Populated housing blocks:', nrow(blocks), '\n')
cat('Census 2020 housing units:', sum(blocks$housing_units), '\n')
print(unique(transit[c('ntd_id', 'agency_name')]))
