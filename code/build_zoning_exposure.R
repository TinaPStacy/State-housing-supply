.libPaths(c('renv/library', .libPaths()))
source('code/R/zoning_exposure.R')
blocks <- read.csv('data/cleaned/pa_2020_housing_block_points.csv',
  colClasses = 'character')
blocks$housing_units <- as.numeric(blocks$housing_units)
near_blocks <- read.csv('data/cleaned/pa_blocks_near_rail.csv',
  colClasses = 'character')
blocks$nearest_rail_meters <- as.numeric(near_blocks$nearest_rail_meters[
  match(blocks$GEOID, near_blocks$GEOID)])
blocks$nearest_rail_meters[is.na(blocks$nearest_rail_meters)] <- Inf
rules <- read.csv('data/calibration_zoning_rules.csv',
  stringsAsFactors = FALSE)
city_assignments <- lapply(c('philadelphia', 'pittsburgh'), function(city) {
  zoning_rows <- read.csv(paste0('data/cleaned/', city,
    '_zoning_geometry.csv'), colClasses = 'character')
  assign_block_zoning(blocks, zoning_rows, city, rules)
})
assignments <- do.call(rbind, city_assignments)
stopifnot(!anyDuplicated(assignments$GEOID))
dir.create('output/calibration', recursive = TRUE, showWarnings = FALSE)
write.csv(assignments, 'data/cleaned/pa_city_block_zoning_proxy.csv',
  row.names = FALSE, na = '')
summaries <- do.call(rbind, lapply(unique(assignments$source_city),
  function(city) {
    rows <- assignments[assignments$source_city == city, ]
    near <- rows$nearest_rail_meters <= 804.672
    data.frame(city, housing_units_mapped = sum(rows$housing_units),
      single_unit_base_district_homes = sum(rows$housing_units[
        rows$missing_middle_base_rule == 'changed']),
      near_rail_homes = sum(rows$housing_units[near]),
      near_rail_changed_base_rule_homes = sum(rows$housing_units[
        near & rows$transit_base_rule == 'changed']),
      near_rail_already_permissive_homes = sum(rows$housing_units[
        near & rows$transit_base_rule == 'already_permissive']),
      near_rail_unknown_rule_homes = sum(rows$housing_units[
        near & rows$transit_base_rule == 'unknown']))
  }))
write.csv(summaries, 'output/calibration/pa_city_zoning_proxy.csv',
  row.names = FALSE)
print(summaries)

# Allocate ACS housing form and recent construction within each block group.
# This is a documented block-point proxy, not a parcel inventory.
block_groups <- read.csv('data/cleaned/pa_calibration_block_groups.csv',
  colClasses = 'character')
blocks$block_group <- substr(blocks$GEOID, 1, 12)
assignments$block_group <- substr(assignments$GEOID, 1, 12)
totals <- aggregate(housing_units ~ block_group, blocks, sum)
block_groups$total_homes <- as.numeric(block_groups$B25024_001E)
block_groups$single_unit_homes <- as.numeric(block_groups$B25024_002E) +
  as.numeric(block_groups$B25024_003E)
block_groups$recent_homes <- as.numeric(block_groups$B25034_002E) +
  as.numeric(block_groups$B25034_003E)
group_match <- match(block_groups$geoid, totals$block_group)
stopifnot(sum(block_groups$recent_homes[is.na(group_match)]) == 0)
fraction_by_group <- function(selected_rows, totals, group_match) {
  result <- rep(0, nrow(totals))
  if (nrow(selected_rows)) {
    selected_totals <- aggregate(housing_units ~ block_group,
      selected_rows, sum)
    matched <- match(totals$block_group, selected_totals$block_group)
    available <- !is.na(matched)
    result[available] <- selected_totals$housing_units[matched[available]] /
      totals$housing_units[available]
  }
  assigned <- result[group_match]
  assigned[is.na(group_match)] <- 0
  assigned
}
sf_changed <- fraction_by_group(assignments[
  assignments$missing_middle_base_rule == 'changed', ], totals, group_match)
sf_excluded <- fraction_by_group(assignments[
  assignments$missing_middle_base_rule == 'already_multiple', ],
  totals, group_match)
sf_unknown <- pmax(0, 1 - sf_changed - sf_excluded)
rail <- blocks$nearest_rail_meters <= 804.672
rail_total <- fraction_by_group(blocks[rail, ], totals, group_match)
changed_rail <- assignments$nearest_rail_meters <= 804.672 &
  assignments$transit_base_rule == 'changed'
excluded_rail <- assignments$nearest_rail_meters <= 804.672 &
  assignments$transit_base_rule == 'already_permissive'
rail_changed <- fraction_by_group(assignments[changed_rail, ],
  totals, group_match)
rail_excluded <- fraction_by_group(assignments[excluded_rail, ],
  totals, group_match)
rail_unknown <- pmax(0, rail_total - rail_changed - rail_excluded)
stopifnot(all(sf_changed + sf_excluded <= 1 + 1e-8),
  all(rail_changed + rail_excluded <= rail_total + 1e-8))
exposure <- data.frame(
  scenario = c('missing_middle', 'transit_density'),
  changed_quantity = c(sum(block_groups$single_unit_homes * sf_changed),
    sum(block_groups$recent_homes * rail_changed)),
  excluded_quantity = c(sum(block_groups$single_unit_homes * sf_excluded),
    sum(block_groups$recent_homes * rail_excluded)),
  unknown_quantity = c(sum(block_groups$single_unit_homes * sf_unknown),
    sum(block_groups$recent_homes * rail_unknown)),
  denominator = c(sum(block_groups$total_homes),
    sum(block_groups$recent_homes)),
  quantity_type = c('ACS_single_unit_homes_allocated_by_block_housing',
    'ACS_recent_homes_allocated_by_block_housing_near_rail'),
  limitation = 'base_rules_only_not_certified_parcel_eligibility')
exposure$changed_share <- exposure$changed_quantity / exposure$denominator
exposure$unknown_share <- exposure$unknown_quantity / exposure$denominator
exposure$excluded_share <- exposure$excluded_quantity / exposure$denominator
write.csv(exposure, 'output/calibration/pa_regulatory_exposure_proxy.csv',
  row.names = FALSE)
print(exposure[c('scenario', 'changed_quantity', 'excluded_quantity',
  'unknown_quantity', 'changed_share', 'unknown_share')])
