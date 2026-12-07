#' Construct the same demographic design in both study years.
#' @param cells Weighted person cells.
#' @param include_marital Whether to include marital-status controls.
#' @return Design matrix without the absorbed state intercept.
national_headship_design <- function(cells, include_marital = TRUE) {
  data <- data.frame(age_group = factor(cells$age_group, levels = 1:8),
    sex = factor(cells$sex, levels = 1:2),
    income_group = factor(cells$income_group, levels = 1:5),
    education_group = factor(cells$education_group, levels = 1:3),
    employment_group = factor(cells$employment_group, levels = 1:3),
    marital_group = factor(cells$marital_group, levels = 1:3),
    log_rent = cells$log_rent)
  controls <- c('age_group', 'sex', 'income_group', 'education_group',
    'employment_group', 'log_rent')
  if (include_marital) controls <- c(controls, 'marital_group')
  stopifnot(!anyNA(data))
  model.matrix(reformulate(controls), data)[, -1, drop = FALSE]
}

#' Fit a weighted binomial logit with absorbed state intercepts.
#' @param chunks List of state cells and numeric design matrices.
#' @param tolerance Convergence tolerance for coefficients and intercepts.
#' @param maximum_iterations Maximum IRLS iterations.
#' @return Coefficients, state intercepts and conditional cluster errors.
#' @details Weighted within transformations avoid a nationwide dense dummy
#' matrix. The point estimates match binomial GLM with state fixed effects.
fit_national_headship <- function(chunks, tolerance = 1e-8,
  maximum_iterations = 75) {
  terms <- colnames(chunks[[1]]$design)
  coefficients <- setNames(rep(0, length(terms)), terms)
  intercepts <- vapply(chunks, function(chunk) {
    qlogis(sum(chunk$householders) / sum(chunk$population))
  }, numeric(1))
  log_likelihood <- function(coefficients, intercepts, chunks) {
    sum(vapply(seq_along(chunks), function(index) {
      chunk <- chunks[[index]]
      eta <- as.numeric(chunk$design %*% coefficients) + intercepts[index]
      sum(chunk$householders * eta - chunk$population *
        (pmax(eta, 0) + log1p(exp(-abs(eta)))))
    }, numeric(1)))
  }
  previous_likelihood <- log_likelihood(coefficients, intercepts, chunks)
  converged <- FALSE
  for (iteration in seq_len(maximum_iterations)) {
    information <- matrix(0, length(terms), length(terms),
      dimnames = list(terms, terms))
    right_hand <- setNames(rep(0, length(terms)), terms)
    mean_design <- matrix(0, length(chunks), length(terms))
    mean_working <- numeric(length(chunks))
    for (index in seq_along(chunks)) {
      chunk <- chunks[[index]]
      eta <- as.numeric(chunk$design %*% coefficients) + intercepts[index]
      probability <- pmin(1 - 1e-8, pmax(1e-8, plogis(eta)))
      weights <- chunk$population * probability * (1 - probability)
      working <- eta + (chunk$householders -
        chunk$population * probability) / weights
      mean_design[index, ] <- colSums(chunk$design * weights) / sum(weights)
      mean_working[index] <- sum(working * weights) / sum(weights)
      centered <- sweep(chunk$design, 2, mean_design[index, ], '-')
      weighted <- centered * sqrt(weights)
      information <- information + crossprod(weighted)
      right_hand <- right_hand + as.numeric(crossprod(weighted,
        (working - mean_working[index]) * sqrt(weights)))
    }
    proposed <- as.numeric(solve(information, right_hand))
    proposed_intercepts <- mean_working - as.numeric(mean_design %*% proposed)
    step <- 1
    repeat {
      next_coefficients <- coefficients + step * (proposed - coefficients)
      next_intercepts <- intercepts + step *
        (proposed_intercepts - intercepts)
      likelihood <- log_likelihood(next_coefficients, next_intercepts, chunks)
      if (likelihood >= previous_likelihood - 1e-6) break
      step <- step / 2
      if (step < 1e-6) stop('Headship IRLS did not improve likelihood.')
    }
    change <- max(abs(c(next_coefficients - coefficients,
      next_intercepts - intercepts)))
    coefficients <- next_coefficients
    intercepts <- next_intercepts
    previous_likelihood <- likelihood
    if (change < tolerance) {
      converged <- TRUE
      break
    }
  }
  if (!converged) stop('National headship model did not converge.')
  names(coefficients) <- terms
  information[] <- 0
  meat <- information
  clusters <- 0L
  for (index in seq_along(chunks)) {
    chunk <- chunks[[index]]
    eta <- as.numeric(chunk$design %*% coefficients) + intercepts[index]
    probability <- plogis(eta)
    weights <- chunk$population * probability * (1 - probability)
    centered <- sweep(chunk$design, 2,
      colSums(chunk$design * weights) / sum(weights), '-')
    information <- information + crossprod(centered * sqrt(weights))
    scores <- rowsum(centered *
      (chunk$householders - chunk$population * probability), chunk$puma)
    meat <- meat + crossprod(scores)
    clusters <- clusters + nrow(scores)
  }
  bread <- solve(information)
  variance <- bread %*% meat %*% bread * clusters / (clusters - 1)
  list(coefficients = coefficients, intercepts = intercepts,
    conditional_se = sqrt(diag(variance)), converged = converged,
    iterations = iteration, clusters = clusters,
    log_likelihood = previous_likelihood)
}
