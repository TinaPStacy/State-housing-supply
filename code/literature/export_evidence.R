# Export the curated nested JSON to CSV for an evidence-to-parameter table.
# Run from the repository root: Rscript code/literature/export_evidence.R

if (!requireNamespace("jsonlite", quietly = TRUE)) {
  stop("Install jsonlite using the repository dependency setup.")
}

review_path <- file.path("data", "literature")
review <- jsonlite::fromJSON(
  file.path(review_path, "evidence_review.json"),
  simplifyVector = FALSE
)

#' Format an optional scalar or list for a tabular evidence field.
#' @param field_value An optional value from the curated JSON.
#' @return A character scalar, or NA when the value is absent.
format_field <- function(field_value) {
  if (is.null(field_value) || length(field_value) == 0) {
    return(NA_character_)
  }
  paste(unlist(field_value), collapse = " | ")
}

evidence_rows <- list()
study_rows <- list()

for (study in review$studies) {
  study_rows[[length(study_rows) + 1]] <- data.frame(
    study_id = study$study_id,
    title = study$publication$title,
    authors = format_field(study$publication$authors),
    venue = study$publication$venue,
    publication_type = study$publication$publication_type,
    publication_date = study$publication_date_recorded,
    doi = format_field(study$publication$doi),
    literature_role = study$literature_role,
    review_depth = study$review_depth,
    reviewed_version = study$reviewed_version,
    reviewed_url = study$reviewed_url,
    summary = study$summary,
    limitations = format_field(study$limitations),
    stringsAsFactors = FALSE
  )

  for (effect in study$estimates) {
    evidence_rows[[length(evidence_rows) + 1]] <- data.frame(
      effect_id = effect$effect_id,
      study_id = study$study_id,
      evidence_family = study$evidence_family,
      title = study$publication$title,
      parameter_id = effect$parameter_role,
      outcome = effect$outcome,
      value = format_field(effect$value),
      range = format_field(effect$range),
      range_type = format_field(effect$range_type),
      reported_treated_level = format_field(effect$reported_treated_level),
      reported_control_level = format_field(effect$reported_control_level),
      derivation = format_field(effect$derivation),
      unit = effect$unit,
      denominator = effect$denominator,
      window = effect$window,
      follow_up_years = format_field(effect$follow_up_years),
      evidence_type = effect$evidence_type,
      uncertainty_status = effect$uncertainty$status,
      standard_error = format_field(effect$uncertainty$standard_error),
      t_statistic = format_field(effect$uncertainty$t_statistic),
      p_value = format_field(effect$uncertainty$p_value),
      confidence_level = format_field(effect$uncertainty$confidence_level),
      confidence_interval = format_field(
        effect$uncertainty$confidence_interval
      ),
      source_locator = effect$source_locator,
      source_url = effect$source_url,
      reviewed_version = study$reviewed_version,
      review_depth = study$review_depth,
      calibration_status = effect$calibration_status,
      selected_for_model = effect$selected_for_model,
      transferability = study$transferability,
      limitations = format_field(study$limitations),
      stringsAsFactors = FALSE
    )
  }
}

utils::write.csv(
  do.call(rbind, evidence_rows),
  file.path(review_path, "evidence_to_parameter.csv"),
  row.names = FALSE, na = "", fileEncoding = "UTF-8"
)
utils::write.csv(
  do.call(rbind, study_rows),
  file.path(review_path, "study_inventory.csv"),
  row.names = FALSE, na = "", fileEncoding = "UTF-8"
)

cat(length(study_rows), "studies and", length(evidence_rows),
  "evidence rows exported.\n")
