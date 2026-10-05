if (!requireNamespace("targets", quietly = TRUE)) {
  stop("Run Rscript code/bootstrap.R from the repository root first.")
}
targets::tar_make()
