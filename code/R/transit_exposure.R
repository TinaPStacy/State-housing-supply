#' Measure block-point proximity to qualifying rail stops without overlap.
#' @param blocks Census block internal points and housing counts.
#' @param stops BTS NTM stops with route types and coordinates.
#' @param maximum_miles Maximum radial catchment to evaluate.
#' @return Blocks with nearest qualifying stop distance in meters.
#' @details Uses a spherical great-circle distance with mean Earth radius.
#' Each block contributes housing once, even near several platforms/stops.
#' Internal points allocate all housing in a block to one point. This is a
#' geographic proxy, not a walking catchment or a measure of zoning rights.
rail_block_distances <- function(blocks, stops, maximum_miles = 1) {
  required <- c('GEOID', 'INTPTLON', 'INTPTLAT', 'housing_units')
  stopifnot(all(required %in% names(blocks)),
    !anyDuplicated(blocks$GEOID), maximum_miles > 0,
    all(c('ntd_id', 'stop_type', 'stop_lon', 'stop_lat') %in% names(stops)))
  types <- strsplit(stops$stop_type, ';', fixed = TRUE)
  qualifies <- vapply(types, function(value) {
    any(value %in% c('0', '1', '2'))
  }, logical(1))
  # PennDOT's Keystone intercity feed is excluded. SEPTA records at shared
  # stations remain included. NTM route type 2 alone does not distinguish
  # commuter rail from intercity rail.
  qualifies <- qualifies & stops$ntd_id != '30057'
  stops <- unique(stops[qualifies, c('stop_lon', 'stop_lat')])
  stopifnot(nrow(stops) > 0)
  longitude <- as.numeric(blocks$INTPTLON)
  latitude <- as.numeric(blocks$INTPTLAT)
  stop_longitude <- as.numeric(stops$stop_lon)
  stop_latitude <- as.numeric(stops$stop_lat)
  stopifnot(all(is.finite(c(longitude, latitude, stop_longitude,
    stop_latitude))), all(abs(latitude) <= 90))
  earth_radius <- 6371008.8
  radians <- pi / 180
  maximum_meters <- maximum_miles * 1609.344
  latitude_window <- maximum_meters / earth_radius / radians
  maximum_latitude <- max(abs(c(latitude, stop_latitude)))
  longitude_window <- latitude_window / cos(maximum_latitude * radians)
  nearest_meters <- rep(Inf, nrow(blocks))
  for (index in seq_len(nrow(stops))) {
    candidates <- which(abs(longitude - stop_longitude[index]) <=
      longitude_window & abs(latitude - stop_latitude[index]) <=
      latitude_window)
    if (!length(candidates)) next
    latitude_difference <- (latitude[candidates] - stop_latitude[index]) *
      radians
    longitude_difference <- (longitude[candidates] - stop_longitude[index]) *
      radians
    haversine <- sin(latitude_difference / 2) ^ 2 +
      cos(latitude[candidates] * radians) *
      cos(stop_latitude[index] * radians) *
      sin(longitude_difference / 2) ^ 2
    distance <- 2 * earth_radius * asin(pmin(1, sqrt(haversine)))
    nearest_meters[candidates] <- pmin(nearest_meters[candidates], distance)
  }
  blocks$nearest_rail_meters <- nearest_meters
  blocks
}
