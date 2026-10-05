# Run from the repository root. Dependencies stay inside this project.
dir.create("renv/library", recursive = TRUE, showWarnings = FALSE)
.libPaths(c(normalizePath("renv/library"), .libPaths()))
required_packages <- c("renv", "targets", "jsonlite", "quadprog")
missing_packages <- setdiff(required_packages, rownames(installed.packages()))
if (length(missing_packages)) {
  install.packages(missing_packages, repos = "https://cloud.r-project.org")
}
if (file.exists("renv.lock")) {
  renv::restore(library = "renv/library", prompt = FALSE)
} else {
  renv::snapshot(
    packages = required_packages, prompt = FALSE
  )
}
