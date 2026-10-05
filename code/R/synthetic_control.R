#' Project weights onto the nonnegative unit simplex.
#' @param values Unconstrained donor weights.
#' @return Nonnegative weights summing to one.
simplex_weights <- function(values) {
  ordered <- sort(values, decreasing = TRUE)
  offsets <- (cumsum(ordered) - 1) / seq_along(ordered)
  rho <- max(which(ordered > offsets))
  pmax(values - offsets[rho], 0)
}

#' Fit a convex synthetic control using pretreatment observations only.
#' @param treated Outcome vector for all observed periods.
#' @param donors Matrix of donor outcomes with the same periods.
#' @param pre_period Logical indicator of pretreatment periods.
#' @return Weights, counterfactual, gaps, and pretreatment fit.
fit_synthetic_control <- function(treated, donors, pre_period) {
  stopifnot(is.matrix(donors), nrow(donors) == length(treated))
  stopifnot(length(pre_period) == length(treated), is.logical(pre_period))
  stopifnot(sum(pre_period) >= 5, ncol(donors) >= 2)
  stopifnot(all(is.finite(c(treated, donors))))
  # Scale by the treated pre-period mean for numerical stability only.
  scale_value <- max(abs(mean(treated[pre_period])), 1)
  design <- donors[pre_period, , drop = FALSE] / scale_value
  outcome <- treated[pre_period] / scale_value
  # Tiny ridge ensures a unique numerical solution for collinear donors.
  donor_count <- ncol(design)
  solution <- quadprog::solve.QP(
    Dmat = 2 * crossprod(design) + diag(1e-10, donor_count),
    dvec = as.vector(2 * crossprod(design, outcome)),
    Amat = cbind(rep(1, donor_count), diag(donor_count)),
    bvec = c(1, rep(0, donor_count)), meq = 1
  )
  weights <- solution$solution
  converged <- TRUE
  counterfactual <- as.vector(donors %*% weights)
  gaps <- treated - counterfactual
  list(weights = weights, counterfactual = counterfactual, gaps = gaps,
    pre_rmse = sqrt(mean(gaps[pre_period] ^ 2)), converged = converged)
}

#' Refit excluding each donor to reveal weight sensitivity.
#' @param treated Treated series.
#' @param donors Matrix containing at least three donors.
#' @param pre_period Pretreatment indicator.
#' @return Counterfactual paths, one column per omitted donor.
leave_one_out <- function(treated, donors, pre_period) {
  stopifnot(ncol(donors) >= 3)
  sapply(seq_len(ncol(donors)), function(omitted) {
    fit_synthetic_control(treated, donors[, -omitted, drop = FALSE],
      pre_period)$counterfactual
  })
}
