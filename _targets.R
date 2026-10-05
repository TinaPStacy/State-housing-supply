library(targets)
source("code/R/data.R")
source("code/R/baseline.R")
source("code/R/publish.R")
tar_option_set(packages = "jsonlite", seed = 42026)
list(
  tar_target(raw_files, pull_census_history(), format = "file"),
  tar_target(history, prepare_history(raw_files)),
  tar_target(backtests, backtest_baseline(history)),
  tar_target(baseline, build_baseline(history, backtests)),
  tar_target(publication, publish_results(history, backtests, baseline),
    format = "file")
)
