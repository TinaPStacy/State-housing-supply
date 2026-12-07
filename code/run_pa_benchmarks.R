# Run from the repository root after code/bootstrap.R.
.libPaths(c('renv/library', .libPaths()))
steps <- c('code/build_exposure_context.R',
  'code/build_calibration_permits.R',
  'code/build_calibration_geography.R',
  'code/build_calibration_block_groups.R',
  'code/build_transit_exposure.R',
  'code/build_calibration_zoning.R',
  'code/build_zoning_exposure.R',
  'code/build_pa_benchmarks.R',
  'code/build_pa_evidence_map.R',
  'code/build_pa_benchmark_figures.R',
  'code/publish_pa_benchmarks.R',
  'code/build_pa_benchmark_report.R')
for (script in steps) {
  message('Running ', script)
  source(script, local = new.env(parent = globalenv()))
}
