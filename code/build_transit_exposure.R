.libPaths(c('renv/library', .libPaths()))
source('code/R/transit_exposure.R')
blocks <- read.csv('data/cleaned/pa_2020_housing_block_points.csv',
  colClasses = 'character')
blocks$housing_units <- as.numeric(blocks$housing_units)
stops <- read.csv('data/cleaned/pa_rail_stop_candidates.csv',
  colClasses = 'character')
distances <- rail_block_distances(blocks, stops)
summary_rows <- lapply(c(0.25, 0.5, 1), function(radius) {
  selected <- distances$nearest_rail_meters <= radius * 1609.344
  data.frame(state_fips = '42', radius_miles = radius,
    housing_units_near_rail = sum(distances$housing_units[selected]),
    state_housing_units_2020 = sum(distances$housing_units),
    share_of_state_housing = sum(distances$housing_units[selected]) /
      sum(distances$housing_units),
    blocks_near_rail = sum(selected),
    allocation = '2020_block_internal_point',
    regulatory_eligibility = 'not_implied_by_proximity',
    stop_vintage = paste(sort(unique(stops$download_date)), collapse = ';'))
})
summary_table <- do.call(rbind, summary_rows)
stopifnot(all(diff(summary_table$housing_units_near_rail) >= 0),
  all(summary_table$share_of_state_housing >= 0),
  all(summary_table$share_of_state_housing <= 1))
dir.create('output/calibration', recursive = TRUE, showWarnings = FALSE)
write.csv(summary_table, 'output/calibration/pa_transit_reach.csv',
  row.names = FALSE)
near_blocks <- distances[is.finite(distances$nearest_rail_meters), ]
write.csv(near_blocks, 'data/cleaned/pa_blocks_near_rail.csv',
  row.names = FALSE)
print(summary_table)

# Weight the geographic footprint by recent housing, not all existing stock.
# ACS year-built counts describe surviving homes, not a permit pipeline.
block_groups <- read.csv('data/cleaned/pa_calibration_block_groups.csv',
  colClasses = 'character')
block_groups$recent_homes <- as.numeric(block_groups$B25034_002E) +
  as.numeric(block_groups$B25034_003E)
distances$block_group <- substr(distances$GEOID, 1, 12)
totals <- aggregate(housing_units ~ block_group, distances, sum)
group_match <- match(block_groups$geoid, totals$block_group)
unmatched <- is.na(group_match)
flow_rows <- lapply(c(0.25, 0.5, 1), function(radius) {
  selected <- distances$nearest_rail_meters <= radius * 1609.344
  near_totals <- aggregate(housing_units ~ block_group,
    distances[selected, ], sum)
  near_match <- match(totals$block_group, near_totals$block_group)
  near_housing <- near_totals$housing_units[near_match]
  near_housing[is.na(near_match)] <- 0
  fractions <- near_housing / totals$housing_units
  assigned <- fractions[group_match]
  assigned[unmatched] <- 0
  total_recent <- sum(block_groups$recent_homes)
  recent_near <- sum(block_groups$recent_homes * assigned)
  unknown_recent <- sum(block_groups$recent_homes[unmatched])
  data.frame(state_fips = '42', radius_miles = radius,
    recent_homes_near_rail_proxy = recent_near,
    recent_homes_state = total_recent,
    unknown_recent_homes = unknown_recent,
    recent_housing_share_lower = recent_near / total_recent,
    recent_housing_share_upper = (recent_near + unknown_recent) /
      total_recent,
    allocation = 'ACS_BG_recent_homes_times_2020_block_housing_fraction',
    legal_exposure = 'separate_assumption_not_measured_by_proximity')
})
flow_table <- do.call(rbind, flow_rows)
stopifnot(all(flow_table$recent_housing_share_lower >= 0),
  all(flow_table$recent_housing_share_upper <= 1),
  all(diff(flow_table$recent_housing_share_lower) >= 0))
write.csv(flow_table, 'output/calibration/pa_transit_construction_proxy.csv',
  row.names = FALSE)
print(flow_table)
