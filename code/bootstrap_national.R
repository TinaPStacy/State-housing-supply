.libPaths(c('renv/library', .libPaths()))
if (!requireNamespace('RANN', quietly = TRUE)) {
  install.packages('RANN', repos = 'https://cloud.r-project.org',
    lib = 'renv/library')
}
lock <- jsonlite::fromJSON('renv.lock', simplifyVector = FALSE)
renv::snapshot(packages = unique(c(names(lock$Packages), 'RANN')),
  prompt = FALSE)
source('code/create_manifest.R')
