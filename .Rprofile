local({
  Sys.setenv(RENV_PATHS_ROOT = file.path(getwd(), "renv", "cache"))
  project_library <- file.path(getwd(), "renv", "library")
  if (dir.exists(project_library)) {
    .libPaths(c(project_library, .libPaths()))
  }
})
