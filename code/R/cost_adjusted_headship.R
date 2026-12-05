#' Check harmonized population cells used for headship estimation.
#' @param cells Data frame with population, householders, and covariates.
#' @param covariates Additional required column names.
#' @return Invisibly returns TRUE when cell counts and covariates are valid.
validate_headship_cells <- function(cells, covariates = character()) {
  required <- c('population', 'householders', covariates)
  stopifnot(is.data.frame(cells), nrow(cells) > 0,
    all(required %in% names(cells)),
    !anyNA(cells[required]),
    all(is.finite(cells$population)),
    all(is.finite(cells$householders)),
    all(cells$population > 0), all(cells$householders >= 0),
    all(cells$householders <= cells$population))
  invisible(TRUE)
}

#' Fit a conditional headship model to harmonized population cells.
#' @param cells Weighted population and householder counts by covariate cell.
#' @param controls Names of demographic and economic controls, excluding rent.
#' @return A quasibinomial logit model, not a causal rent elasticity estimate.
#' @details Rent must be an area-level standardized rent, assigned to both
#' householders and nonhouseholders. Do not use each person's actual rent.
#' Quasibinomial point estimation accepts weighted cell counts. Its default
#' standard errors do not implement a complex survey design.
fit_headship_model <- function(cells, controls) {
  stopifnot(length(controls) > 0, !anyDuplicated(controls),
    !any(controls %in% c('population', 'householders', 'log_rent')))
  validate_headship_cells(cells, c('log_rent', controls))
  stopifnot(all(is.finite(cells$log_rent)),
    length(unique(cells$log_rent)) > 1)
  model_formula <- stats::reformulate(c('log_rent', controls),
    response = 'cbind(householders, population - householders)')
  model <- stats::glm(model_formula, data = cells,
    family = stats::quasibinomial(link = 'logit'))
  if (!model$converged || anyNA(stats::coef(model))) {
    stop('Headship model did not converge or has unidentified terms.')
  }
  model
}

#' Adjust observed headship using a specified lower-cost counterfactual.
#' @param model Fitted headship model containing log_rent.
#' @param cells Target-year cells with observed counts and model covariates.
#' @param target_log_rent Explicit target rent, in the same real-dollar basis.
#' @return Observed and counterfactual rates and additional households by cell.
#' @details Preserves observed headship, adding the model-predicted change.
#' This is a conditional scenario; causal interpretation requires separate
#' identification. Targets cannot raise rent, and unsupported predictions fail.
cost_adjusted_headship <- function(model, cells, target_log_rent) {
  validate_headship_cells(cells, 'log_rent')
  stopifnot(length(target_log_rent) == nrow(cells),
    all(is.finite(target_log_rent)),
    all(target_log_rent <= cells$log_rent))
  rent_coefficient <- stats::coef(model)['log_rent']
  if (!is.finite(rent_coefficient) || rent_coefficient >= 0) {
    stop('No negative conditional rent relationship: review specification.')
  }
  counterfactual <- cells
  counterfactual$log_rent <- target_log_rent
  fitted_actual <- stats::predict(model, cells, type = 'response')
  fitted_target <- stats::predict(model, counterfactual, type = 'response')
  observed_rate <- cells$householders / cells$population
  target_rate <- observed_rate + fitted_target - fitted_actual
  if (any(!is.finite(target_rate)) || any(target_rate < -1e-10) ||
      any(target_rate > 1 + 1e-10)) {
    stop('Counterfactual rates outside [0, 1]; review target and support.')
  }
  data.frame(observed_rate = observed_rate, target_rate = target_rate,
    target_householders = cells$population * target_rate,
    additional_households = cells$population * target_rate -
      cells$householders)
}

#' Standardize reference-population headship to target population cells.
#' @param cells Target-year demographic cells with population and householders.
#' @param reference_cells Independently selected comparable reference cells.
#' @param matching_variables Demographic cell identifiers for standardization.
#' @return Target cell rates, or a failure if reference coverage is incomplete.
#' @details Reference-market selection and minimum effective sample sizes
#' must be justified before calling this function. No missing cell is imputed.
reference_headship <- function(cells, reference_cells, matching_variables) {
  stopifnot(length(matching_variables) > 0,
    !anyDuplicated(matching_variables))
  validate_headship_cells(cells, matching_variables)
  validate_headship_cells(reference_cells, matching_variables)
  reference_totals <- stats::aggregate(
    reference_cells[c('population', 'householders')],
    reference_cells[matching_variables], sum)
  reference_totals$reference_rate <- reference_totals$householders /
    reference_totals$population
  target <- cells[matching_variables]
  target$cell_order <- seq_len(nrow(cells))
  matched <- merge(target,
    reference_totals[c(matching_variables, 'reference_rate')],
    by = matching_variables, all.x = TRUE, sort = FALSE)
  matched <- matched[order(matched$cell_order), ]
  if (nrow(matched) != nrow(cells) || anyNA(matched$reference_rate)) {
    stop('Reference population does not cover every target demographic cell.')
  }
  observed_rate <- cells$householders / cells$population
  target_rate <- pmax(observed_rate, matched$reference_rate)
  data.frame(observed_rate = observed_rate, target_rate = target_rate,
    target_householders = cells$population * target_rate,
    additional_households = cells$population * target_rate -
      cells$householders)
}

#' Convert counterfactual households to a housing-stock gap.
#' @param target_households Total counterfactual occupied households.
#' @param target_vacancy Explicit nonseasonal vacancy target, share of stock.
#' @param seasonal_homes Seasonal housing units, excluded from vacancy target.
#' @param observed_stock Total observed housing units including seasonal homes.
#' @return Required stock, signed gap and positive shortage.
headship_stock_gap <- function(target_households, target_vacancy,
  seasonal_homes, observed_stock) {
  values <- list(target_households, target_vacancy, seasonal_homes,
    observed_stock)
  stopifnot(length(unique(lengths(values))) == 1, length(observed_stock) > 0,
    all(is.finite(unlist(values))), all(target_households >= 0),
    all(target_vacancy >= 0 & target_vacancy < 1),
    all(seasonal_homes >= 0), all(observed_stock >= seasonal_homes))
  required_stock <- target_households / (1 - target_vacancy) + seasonal_homes
  signed_gap <- required_stock - observed_stock
  data.frame(required_stock = required_stock, signed_gap = signed_gap,
    shortage = pmax(0, signed_gap))
}
