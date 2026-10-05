#' Read state observations and verify totals against the national row.
#' @param path Raw table converted to CSV.
#' @param years July 1 observation years.
#' @param vintage Release identifier.
#' @param state_lookup State name and FIPS lookup from the Census API.
#' @return Long state-year table and April benchmark counts.
read_housing_table <- function(path, years, vintage, state_lookup) {
  raw_table <- read.csv(path, header = FALSE, colClasses = "character",
    na.strings = "", check.names = FALSE)
  year_rows <- which(apply(raw_table, 1, function(row) {
    all(as.character(years) %in% row)
  }))
  stopifnot(length(year_rows) == 1)
  year_columns <- match(as.character(years), unlist(raw_table[year_rows, ]))
  stopifnot(!anyNA(year_columns))
  labels <- sub("^\\.", "", raw_table[[1]])
  state_rows <- match(state_lookup$state_name, labels)
  stopifnot(!anyNA(state_rows), !anyDuplicated(state_rows))
  national_row <- match("United States", labels)
  values <- lapply(year_columns, function(column) {
    local_values <- as.numeric(raw_table[state_rows, column])
    stopifnot(all(is.finite(local_values)), all(local_values > 0),
      sum(local_values) == as.numeric(raw_table[national_row, column]))
    local_values
  })
  panel <- do.call(rbind, lapply(seq_along(years), function(index) {
    data.frame(state_lookup, period = years[index], value = values[[index]],
      vintage = vintage, reference_date = paste0(years[index], "-07-01"))
  }))
  # Intercensal endpoint is April 2020; current table starts at that base.
  benchmark_columns <- which(vapply(raw_table, function(column) {
    any(grepl("April 1, 2020", column, fixed = TRUE), na.rm = TRUE)
  }, logical(1)))
  # The title may mention April 2020 in column 1; only numeric columns count.
  benchmark_column <- setdiff(benchmark_columns, 1L)
  stopifnot(length(benchmark_column) == 1)
  benchmark <- data.frame(state_lookup,
    april_2020 = as.numeric(raw_table[state_rows, benchmark_column]))
  list(panel = panel, benchmark = benchmark)
}
