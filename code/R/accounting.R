#' Translate explicit redevelopment assumptions into incremental permits.
#' @param eligible_stock Baseline homes eligible for a reform.
#' @param binding_share Share where the existing rule constrains development.
#' @param annual_take_up Share of remaining constrained sites used each year.
#' @param net_units Net additional units per project after replacement losses.
#' @param years Number of full implementation years, default five.
#' @return Annual additional permitted units. Parameters are not calibrated.
accounting_permits <- function(eligible_stock, binding_share,
  annual_take_up, net_units, years = 5L) {
  inputs <- c(eligible_stock, binding_share, annual_take_up, net_units, years)
  stopifnot(length(inputs) == 5, all(is.finite(inputs)),
    eligible_stock >= 0, binding_share >= 0, binding_share <= 1,
    annual_take_up >= 0, annual_take_up <= 1, net_units >= 0,
    years >= 1, years == as.integer(years))
  remaining_sites <- eligible_stock * binding_share
  permits <- numeric(years)
  for (year_index in seq_len(years)) {
    projects <- remaining_sites * annual_take_up
    permits[year_index] <- projects * net_units
    remaining_sites <- remaining_sites - projects
  }
  permits
}
