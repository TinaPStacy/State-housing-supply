library(targets)
source("code/R/housing_tables.R")
source("code/R/baseline_audit.R")
source("code/R/publish.R")
source("code/R/population_reference.R")
tar_option_set(packages = "jsonlite", seed = 42026)
list(
  tar_target(source_files, {
    source("code/download_housing_tables.R", local = new.env())
    c("data/raw/nst-est2020int-hu.csv", "data/raw/NST-EST2025-HU.csv",
      "data/raw/nst-est2020int-hu.metadata.csv",
      "data/raw/NST-EST2025-HU.metadata.csv", "data/state_lookup.csv")
  }, format = "file"),
  tar_target(history, {
    lookup <- read.csv(source_files[5], colClasses = "character")
    earlier <- read_housing_table(source_files[1], 2010:2019, 2020L, lookup)
    current <- read_housing_table(source_files[2], 2020:2025, 2025L, lookup)
    rbind(earlier$panel, current$panel)
  }),
  tar_target(population_files, download_population(), format = "file"),
  tar_target(population_reference,
    build_population_reference(history, population_files[1])),
  tar_target(reference_publication,
    publish_population_reference(population_reference), format = "file"),
  tar_target(research_backtests, lapply(split(history, history$vintage),
    audit_baseline_models)),
  tar_target(evidence_sources, c("data/evidence_inventory.csv",
    "data/effect_extraction.csv"), format = "file"),
  tar_target(evidence_publication, {
    destinations <- c("code/app/static/data/evidence.csv",
      "code/app/static/data/effects.csv")
    stopifnot(all(file.copy(evidence_sources, destinations, overwrite = TRUE)))
    destinations
  }, format = "file"),
  tar_target(publication, publish_results(history, "2026-10-05"),
    format = "file")
)
