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
  tar_target(peer_publication, {
    population_files
    source("code/build_peer_states.R", local = new.env())
    c("output/publication/peer_states.csv",
      "code/app/static/data/peer_states.csv")
  }, format = "file"),
  tar_target(pressure_publication, {
    source("code/build_housing_pressure.R", local = new.env())
    c("output/publication/housing_pressure.csv",
      "code/app/static/data/housing_pressure.csv")
  }, format = "file"),
  tar_target(simulation_inputs, c("data/simulation_references.csv",
    "code/R/exploratory_simulation.R", "code/build_exploratory_simulation.R"),
    format = "file"),
  tar_target(exploratory_publication, {
    publication
    simulation_inputs
    source("code/build_exploratory_simulation.R", local = new.env())
    c("output/exploratory/sandbox_baseline.csv",
      "output/exploratory/sandbox_responses.csv",
      "code/app/static/data/sandbox_baseline.csv",
      "code/app/static/data/sandbox_responses.csv",
      "code/app/static/data/simulation_references.csv")
  }, format = "file"),
  tar_target(shortage_inputs, c("code/build_state_shortages.R",
    "code/R/annual_shortage.R", "code/R/shortage_data.R",
    list.files("data/raw/shortage", full.names = TRUE)), format = "file"),
  tar_target(shortage_publication, {
    shortage_inputs
    source("code/build_state_shortages.R", local = new.env())
    c("output/publication/state_shortages.csv",
      "code/app/static/data/state_shortages.csv")
  }, format = "file"),
  tar_target(research_backtests, lapply(split(history, history$vintage),
    audit_baseline_models)),
  tar_target(evidence_sources, c("data/evidence_inventory.csv",
    "data/effect_extraction.csv", "data/satellite_sites.csv",
    "data/satellite_story.csv"), format = "file"),
  tar_target(evidence_publication, {
    destinations <- c("code/app/static/data/evidence.csv",
      "code/app/static/data/effects.csv",
      "code/app/static/data/satellite_sites.csv",
      "code/app/static/data/satellite_story.csv")
    stopifnot(all(file.copy(evidence_sources, destinations, overwrite = TRUE)))
    destinations
  }, format = "file"),
  tar_target(publication, publish_results(history, "2026-10-05"),
    format = "file")
)
