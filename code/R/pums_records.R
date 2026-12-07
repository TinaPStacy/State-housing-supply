#' Parse one state's revised 2000 PUMS into verified CSV caches.
#' @param input_path Official fixed-width source file.
#' @param state_fips Two-character state identifier.
#' @param layout Selected official field positions.
#' @param directory Output directory for parsed CSVs.
#' @return Paths to housing and person CSVs.
parse_national_pums <- function(input_path, state_fips, layout, directory) {
  dir.create(directory, recursive = TRUE, showWarnings = FALSE)
  paths <- file.path(directory, paste0('pums2000_', state_fips,
    c('_housing.csv', '_persons.csv')))
  metadata_path <- file.path(directory,
    paste0('pums2000_', state_fips, '_parser.metadata.csv'))
  source_metadata <- read.csv(paste0(input_path, '.metadata.csv'))
  input_md5 <- unname(tools::md5sum(input_path))
  parser_md5 <- unname(tools::md5sum('code/R/pums_records.R'))
  stopifnot(input_md5 == source_metadata$md5)
  if (all(file.exists(c(paths, metadata_path)))) {
    metadata <- read.csv(metadata_path)
    if (all(metadata$input_md5 == input_md5) &&
        all(metadata$parser_md5 == parser_md5) &&
        all(metadata$csv_md5 == unname(tools::md5sum(paths)))) return(paths)
  }
  temporary <- paste0(paths, '.partial')
  initialized <- c(FALSE, FALSE)
  housing_persons <- 0
  person_records <- 0
  connection <- file(input_path, open = 'r')
  on.exit(close(connection), add = TRUE)
  repeat {
    records <- readLines(connection, n = 100000, warn = FALSE)
    if (!length(records)) break
    types <- substr(records, 1, 1)
    sizes <- nchar(records, type = 'bytes')
    stopifnot(all(types %in% c('H', 'P')),
      all(sizes[types == 'H'] %in% c(266, 316)),
      all(sizes[types == 'P'] %in% c(314, 316)))
    for (index in 1:2) {
      record_type <- c('H', 'P')[index]
      selected <- records[types == record_type]
      if (!length(selected)) next
      fields <- layout[layout$record_type == record_type, ]
      result <- lapply(seq_len(nrow(fields)), function(field) {
        trimws(substr(selected, fields$begin[field], fields$end[field]))
      })
      names(result) <- fields$variable
      result <- as.data.frame(result, stringsAsFactors = FALSE)
      character_fields <- c('serialno', 'puma', 'super_puma', 'msa')
      for (field in setdiff(names(result), character_fields)) {
        result[[field]] <- as.integer(result[[field]])
      }
      if (record_type == 'H') {
        stopifnot(all(result$state == as.integer(state_fips)),
          all(result$sample == 5), !anyNA(result$persons))
        housing_persons <- housing_persons + sum(result$persons)
      } else person_records <- person_records + nrow(result)
      write.table(result, temporary[index], sep = ',', na = '',
        quote = TRUE, row.names = FALSE, eol = '\n',
        col.names = !initialized[index], append = initialized[index])
      initialized[index] <- TRUE
    }
  }
  stopifnot(all(initialized), housing_persons == person_records,
    all(file.copy(temporary, paths, overwrite = TRUE)))
  unlink(temporary)
  metadata <- data.frame(local_path = paths, input_md5, parser_md5,
    csv_md5 = unname(tools::md5sum(paths)), person_records,
    source_url = source_metadata$source_url,
    source_rights = 'Public US Census data; selected fields converted to CSV')
  write.csv(metadata, metadata_path, row.names = FALSE)
  paths
}
