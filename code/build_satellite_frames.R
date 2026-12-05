# Build the aerial image frames for the homepage case studies.
# Run from the repository root: Rscript code/build_satellite_frames.R
# Optional arguments rebuild only the named sites, for example:
# Rscript code/build_satellite_frames.R houston_spring_branch
# Downloads only the pixels inside each frame from public, keyless sources
# (USDA NAIP via Microsoft Planetary Computer; LINZ via AWS Open Data).
# Not part of tar_make() because it needs a network connection and several
# minutes; the outputs it writes are committed.

source("code/R/satellite.R")

sites <- read.csv("data/satellite_sites.csv", colClasses = "character")
story <- read.csv("data/satellite_story.csv", colClasses = "character")
only_sites <- commandArgs(trailingOnly = TRUE)
for (column in c("center_lat", "center_lon", "width_m", "height_m",
  "resolution_m")) {
  sites[[column]] <- as.numeric(sites[[column]])
}

#' Parse "year=collection | year=collection" into a named vector.
parse_linz_collections <- function(text) {
  pairs <- strsplit(trimws(strsplit(text, "|", fixed = TRUE)[[1]]), "=")
  stats::setNames(vapply(pairs, `[`, "", 2), vapply(pairs, `[`, "", 1))
}

frames <- list()
for (index in seq_len(nrow(sites))) {
  site <- sites[index, ]
  if (length(only_sites) > 0 && !site$site_id %in% only_sites) next
  years <- sort(unique(story$year[story$site_id == site$site_id]))
  collections <- if (site$source == "linz") {
    parse_linz_collections(site$linz_collections)
  } else {
    character()
  }
  for (year in years) {
    message("Building ", site$site_id, " ", year)
    frames[[length(frames) + 1]] <- build_site_frame(
      site, as.integer(year),
      linz_collection = unname(collections[year])
    )
  }
}

# Provenance for every published frame; raw GeoTIFF crops stay local.
frame_metadata <- do.call(rbind, frames)
metadata_path <- "data/raw/satellite/frames.metadata.csv"
if (length(only_sites) > 0 && file.exists(metadata_path)) {
  kept <- read.csv(metadata_path, colClasses = "character")
  kept <- kept[!kept$site_id %in% only_sites, ]
  frame_metadata[] <- lapply(frame_metadata, as.character)
  frame_metadata <- rbind(kept, frame_metadata)
}
frame_metadata <- frame_metadata[order(frame_metadata$site_id,
  frame_metadata$year), ]
write.csv(frame_metadata, metadata_path, row.names = FALSE, na = "")

# Publish the site and story tables beside the other evidence tables.
for (directory in c("output/publication", "code/app/static/data")) {
  file.copy("data/satellite_sites.csv",
    file.path(directory, "satellite_sites.csv"), overwrite = TRUE)
  file.copy("data/satellite_story.csv",
    file.path(directory, "satellite_story.csv"), overwrite = TRUE)
}
