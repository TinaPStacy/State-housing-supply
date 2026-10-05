source("code/R/housing_tables.R")
source("code/R/publish.R")
lookup <- read.csv("data/state_lookup.csv", colClasses = "character")
current <- read_housing_table("data/raw/NST-EST2025-HU.csv",
  2020:2025, 2025L, lookup)$panel
stopifnot(nrow(current) == 306,
  current$value[current$state_fips == "42" & current$period == 2025] ==
    5882221)
destination <- tempfile("publication_test_")
files <- publish_results(current, "2026-10-05", destination)
stopifnot(length(files) == 4,
  nrow(read.csv(file.path(destination, "projections.csv"))) == 0,
  read.csv(file.path(destination, "release.csv"))$generated_date ==
    "2026-10-05")
duplicate <- rbind(current, current[1, ])
stopifnot(inherits(try(publish_results(duplicate, "2026-10-05", destination),
  silent = TRUE), "try-error"))
message("Source table and publication tests passed.")
