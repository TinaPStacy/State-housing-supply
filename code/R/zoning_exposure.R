#' Apply reviewed base-district rules, preserving unknown classifications.
#' @param city City source identifier.
#' @param zone_codes Character vector of official district codes.
#' @param rules Reviewed pattern and classification table.
#' @return Rule-status table; no missing district becomes zero exposure.
classify_zoning_rules <- function(city, zone_codes, rules) {
  selected_rules <- rules[rules$city == city, ]
  normalized <- gsub('-', '', toupper(zone_codes), fixed = TRUE)
  if (city == 'pittsburgh') normalized <- toupper(zone_codes)
  result <- data.frame(zone_code = zone_codes,
    missing_middle_base_rule = 'unknown', transit_base_rule = 'unknown',
    source_url = '', stringsAsFactors = FALSE)
  matches_per_code <- integer(length(zone_codes))
  for (index in seq_len(nrow(selected_rules))) {
    rule <- selected_rules[index, ]
    selected <- grepl(rule$pattern, normalized)
    matches_per_code[selected] <- matches_per_code[selected] + 1L
    result$missing_middle_base_rule[selected] <- rule$missing_middle_base_rule
    result$transit_base_rule[selected] <- rule$transit_base_rule
    result$source_url[selected] <- rule$source_url
  }
  stopifnot(all(matches_per_code <= 1))
  result
}

#' Assign base zoning to Census housing-block internal points.
#' @param blocks Housing block table with INTPTLON and INTPTLAT.
#' @param zoning_rows CSV attributes with geometry_wkt and zone_code.
#' @param city City source identifier.
#' @param rules Reviewed base-district classification table.
#' @return Assignment for points within the city's mapped zoning footprint.
#' @details Base zoning is a proxy. Overlays, variances, bonuses, master
#' plans and parcel capacity are not inferred from a block point.
assign_block_zoning <- function(blocks, zoning_rows, city, rules) {
  stopifnot(requireNamespace('sf', quietly = TRUE))
  zones <- sf::st_as_sf(zoning_rows, wkt = 'geometry_wkt', crs = 4326)
  zones <- sf::st_make_valid(zones)
  extent <- sf::st_bbox(zones)
  longitude <- as.numeric(blocks$INTPTLON)
  latitude <- as.numeric(blocks$INTPTLAT)
  in_extent <- longitude >= extent['xmin'] & longitude <= extent['xmax'] &
    latitude >= extent['ymin'] & latitude <= extent['ymax']
  candidate_blocks <- blocks[in_extent, ]
  points <- sf::st_as_sf(candidate_blocks,
    coords = c('INTPTLON', 'INTPTLAT'), crs = 4326, remove = FALSE)
  # Project both geometries to the same state-plane system for topology.
  points <- sf::st_transform(points, 2272)
  zones <- sf::st_transform(zones, 2272)
  intersections <- sf::st_intersects(points, zones)
  candidate_blocks$zone_code <- vapply(intersections, function(indices) {
    codes <- unique(zoning_rows$zone_code[indices])
    if (length(codes) == 1) codes else NA_character_
  }, character(1))
  candidate_blocks$intersecting_zone_count <- lengths(intersections)
  candidate_blocks$source_city <- city
  candidate_blocks <- candidate_blocks[
    candidate_blocks$intersecting_zone_count > 0, ]
  assignments <- classify_zoning_rules(city, candidate_blocks$zone_code,
    rules)
  candidate_blocks$missing_middle_base_rule <-
    assignments$missing_middle_base_rule
  candidate_blocks$transit_base_rule <- assignments$transit_base_rule
  candidate_blocks$rule_source_url <- assignments$source_url
  candidate_blocks$coverage_type <- 'base_district_block_point_proxy'
  candidate_blocks
}
