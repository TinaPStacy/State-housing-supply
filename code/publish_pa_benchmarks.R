# Publish only the documented Pennsylvania planning model, independently
# of the all-state exploratory sandbox.
destination <- 'code/app/static/data'
model_files <- c('pa_benchmark_comparison.csv', 'pa_benchmark_paths.csv',
  'pa_benchmark_sensitivity.csv', 'pa_baseline_paths.csv',
  'pa_measured_inputs.csv', 'pa_source_coefficient_sensitivity.csv')
for (filename in model_files) {
  stopifnot(file.copy(file.path('output/calibration', filename),
    file.path(destination, filename), overwrite = TRUE))
}
stopifnot(file.copy('data/pa_benchmark_evidence.json',
  file.path(destination, 'pa_benchmark_evidence.json'), overwrite = TRUE),
  file.copy('data/pa_benchmark_parameters.csv',
    file.path(destination, 'pa_benchmark_parameters.csv'), overwrite = TRUE))
