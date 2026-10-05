# Source is a Census workbook; only the extracted CSV is stored in the repo.
source_root <- "https://www2.census.gov/programs-surveys/popest/tables/"
source_paths <- c(
  "2010-2020/intercensal/housing/nst-est2020int-hu.xlsx",
  "2020-2025/housing/totals/NST-EST2025-HU.xlsx"
)
for (source_path in source_paths) {
  destination <- file.path("data/raw",
    sub("xlsx$", "csv", basename(source_path)))
  if (!file.exists(destination)) {
    python_path <- Sys.which("python3")
    if (!nzchar(python_path)) python_path <- Sys.which("python")
    if (!nzchar(python_path)) stop("Python 3 is required for extraction.")
    result <- system2(python_path, c("code/census_table_to_csv.py",
      paste0(source_root, source_path), destination))
    if (result != 0) stop("Census table extraction failed.")
  }
  metadata <- read.csv(sub("csv$", "metadata.csv", destination))
  stopifnot(unname(tools::md5sum(destination)) == metadata$csv_md5)
}
