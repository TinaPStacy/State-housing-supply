source("code/R/satellite.R")

# Tile naming matches a published LINZ tile; the point is its NW corner.
corner <- terra::project(terra::vect(cbind(174.42665, -36.25957),
  crs = "EPSG:4326"), "EPSG:2193")
corner_xy <- terra::crds(corner)
corner_template <- terra::rast(terra::ext(corner_xy[1], corner_xy[1] + 10,
  corner_xy[2] - 10, corner_xy[2]), resolution = 1, crs = "EPSG:2193")
stopifnot(identical(linz_tile_names(corner_template), "AY30_1000_4543"),
  is.null(overview_option(0.6, 0.75)),
  identical(overview_option(0.075, 0.75), "OVERVIEW_LEVEL=2"),
  identical(utm_crs(-75.18), "EPSG:32618"),
  identical(utm_crs(-122.67), "EPSG:32610"))

# The published tables are internally consistent and traceable.
sites <- read.csv("data/satellite_sites.csv", colClasses = "character")
story <- read.csv("data/satellite_story.csv", colClasses = "character")
effects <- read.csv("data/literature/evidence_to_parameter.csv",
  colClasses = "character")
studies <- read.csv("data/literature/study_inventory.csv",
  colClasses = "character")
frames <- read.csv("data/raw/satellite/frames.metadata.csv",
  colClasses = "character")
inventory <- read.csv("data/evidence_inventory.csv", colClasses = "character")
known_ids <- c(effects$effect_id, studies$study_id, inventory$study_id)
story_frames <- paste0(story$site_id, "_", story$year, ".webp")
stopifnot(!anyDuplicated(sites$site_id),
  all(sites$source %in% c("naip", "linz")),
  all(abs(as.numeric(sites$center_lat)) <= 90),
  all(abs(as.numeric(sites$center_lon)) <= 180),
  all(as.numeric(sites$width_m) >= 300),
  all(as.numeric(sites$width_m) <= 5000),
  all(story$site_id %in% sites$site_id),
  !anyDuplicated(story[c("site_id", "step")]),
  all(nzchar(story$alt_text)),
  all(sites$evidence_id %in% known_ids),
  all(story$evidence_id[nzchar(story$evidence_id)] %in% known_ids),
  all(story_frames %in% frames$web_frame),
  all(file.exists(file.path("code/app/static/images/satellite",
    story_frames))))
# Every site shows two years, at least one after its reform. Houston (1998)
# and Seattle (1994) reformed before the imagery begins.
stopifnot(all(sites$reform_group %in% c("missing_middle", "transit_density",
  "parking", "code_rewrite", "adu", "development_fees")))
for (site_id in sites$site_id) {
  years <- as.integer(story$year[story$site_id == site_id])
  reform_year <- as.integer(sites$reform_year[sites$site_id == site_id])
  stopifnot(length(unique(years)) >= 2, any(years > reform_year))
}
message("Satellite tests passed: tile names, overviews, story tables.")
