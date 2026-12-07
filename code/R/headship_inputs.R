#' Compute a weighted quantile without expanding survey weights.
#' @param values Finite observations.
#' @param weights Positive sampling weights.
#' @param probability Quantile in [0,1].
#' @return One observed value.
headship_quantile <- function(values, weights, probability = 0.5) {
  stopifnot(length(values) > 0, length(values) == length(weights),
    all(is.finite(values)), all(weights > 0))
  ordered <- order(values)
  values[ordered][which(cumsum(weights[ordered]) /
    sum(weights) >= probability)[1]]
}

#' Build a common structural-quality design for both Census samples.
#' @param rentals Harmonized rental-unit observations.
#' @return Numeric matrix without an intercept (absorbed by area).
headship_quality_matrix <- function(rentals) {
  data <- data.frame(
    bedrooms = factor(pmin(5, rentals$bedrooms), levels = 0:5),
    building_size = factor(rentals$building_size, levels = 1:10),
    age_band = factor(rentals$age_band, levels = 1:3),
    rooms = pmin(9, rentals$rooms),
    plumbing_missing = as.numeric(rentals$complete_plumbing == 2),
    kitchen_missing = as.numeric(rentals$complete_kitchen == 2))
  stopifnot(!anyNA(data))
  model.matrix(~ bedrooms + building_size + age_band + rooms +
    plumbing_missing + kitchen_missing, data)[, -1, drop = FALSE]
}

#' Harmonize adult population controls and aggregate weighted cells.
#' @param persons Harmonized adult person records.
#' @return Weighted cells and area demographic support information.
headship_person_cells <- function(persons) {
  persons <- persons[persons$age >= 15 & persons$weight > 0, ]
  required <- c('age', 'sex', 'personal_income', 'education_group',
    'employment_group', 'marital_group', 'weight', 'householder', 'puma')
  stopifnot(!anyNA(persons[required]))
  persons$age_group <- cut(persons$age,
    c(14, 24, 34, 44, 54, 64, 74, 84, Inf), labels = FALSE)
  persons$income_group <- cut(persons$personal_income,
    c(-Inf, 0, 9999, 24999, 49999, Inf), labels = FALSE)
  persons$population <- persons$weight
  persons$householders <- persons$weight * persons$householder
  persons$squared_weight <- persons$weight ^ 2
  persons$sample_count <- 1L
  grouping <- c('puma', 'age_group', 'sex', 'income_group',
    'education_group', 'employment_group', 'marital_group')
  quantities <- c('population', 'householders', 'squared_weight',
    'sample_count')
  table <- data.table::as.data.table(persons[c(grouping, quantities)])
  cells <- as.data.frame(table[, lapply(.SD, sum), by = grouping,
    .SDcols = quantities])
  areas <- aggregate(persons[c('population', 'householders')],
    persons['puma'], sum)
  workers <- persons[persons$age >= 25 & persons$age <= 54 &
    persons$employment_group == 1 & persons$personal_income > 0, ]
  areas$median_worker_income <- vapply(areas$puma, function(puma) {
    selected <- workers[workers$puma == puma, ]
    stopifnot(nrow(selected) >= 20)
    headship_quantile(selected$personal_income, selected$weight)
  }, numeric(1))
  stopifnot(abs(sum(cells$population) - sum(persons$weight)) < 1e-6,
    abs(sum(cells$householders) - sum(persons$householders)) < 1e-6)
  list(cells = cells, areas = areas)
}

#' Calculate within-area sufficient statistics for a rent regression.
#' @param rentals Harmonized cash-rent observations with positive weights.
#' @return Cross-products and weighted area means for common quality terms.
headship_rent_statistics <- function(rentals) {
  rentals <- rentals[rentals$weight > 0 & rentals$gross_rent > 0 &
    is.finite(rentals$gross_rent), ]
  stopifnot(nrow(rentals) > 0, !anyNA(rentals$puma))
  design <- headship_quality_matrix(rentals)
  weights <- rentals$weight
  outcome <- log(rentals$gross_rent)
  sum_weights <- rowsum(weights, rentals$puma, reorder = TRUE)[, 1]
  mean_design <- rowsum(design * weights, rentals$puma,
    reorder = TRUE) / sum_weights
  mean_outcome <- rowsum(outcome * weights, rentals$puma,
    reorder = TRUE)[, 1] / sum_weights
  indices <- match(rentals$puma, names(sum_weights))
  centered_design <- design - mean_design[indices, , drop = FALSE]
  centered_outcome <- outcome - mean_outcome[indices]
  weighted_design <- centered_design * sqrt(weights)
  xx <- crossprod(weighted_design)
  xy <- crossprod(weighted_design, centered_outcome * sqrt(weights))[, 1]
  terms <- colnames(design)
  cross_products <- expand.grid(term_row = terms, term_col = terms,
    stringsAsFactors = FALSE)
  cross_products$value <- as.vector(xx)
  outcome_products <- data.frame(term = terms, value = xy)
  means <- data.frame(puma = names(sum_weights), sum_weights,
    mean_log_rent = unname(mean_outcome),
    rental_sample = as.numeric(table(rentals$puma)[names(sum_weights)]),
    mean_design, check.names = FALSE)
  list(xx = cross_products, xy = outcome_products, means = means)
}
