# Run from the repository root after API extraction.
raw_files <- list.files("data/raw", pattern = "^acs1_[0-9]+.csv$",
  full.names = TRUE)
manifest <- do.call(rbind, lapply(raw_files, function(path) {
  year <- sub(".*acs1_([0-9]+).csv", "\\1", path)
  data.frame(
    filename = basename(path), source_table = "ACS 1-year B25001",
    source = "U.S. Census Bureau", availability = "public_with_api_key",
    source_url = paste0("https://api.census.gov/data/", year,
      "/acs/acs1?get=NAME,B25001_001E,B25001_001M&for=state:*"),
    access_date = "2026-10-04", vintage = year,
    variables = "NAME;B25001_001E;B25001_001M;state",
    rights = "Public federal statistical data; Census attribution retained",
    rights_url = "https://www.census.gov/about/policies/copyright.html",
    md5 = unname(tools::md5sum(path)), stringsAsFactors = FALSE
  )
}))
write.csv(manifest, "data/source_manifest.csv", row.names = FALSE)
lock <- jsonlite::fromJSON("renv.lock", simplifyVector = FALSE)
packages <- do.call(rbind, lapply(names(lock$Packages), function(name) {
  data.frame(name = name, version = lock$Packages[[name]]$Version,
    ecosystem = "CRAN", source = "renv.lock")
}))
write.csv(packages, "output/r_dependency_inventory.csv", row.names = FALSE)
