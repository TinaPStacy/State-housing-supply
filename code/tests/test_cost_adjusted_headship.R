source('code/R/cost_adjusted_headship.R')

# Deterministic synthetic cells verify arithmetic, not empirical validity.
cells <- expand.grid(log_rent = log(c(400, 600, 900, 1200)),
  age_group = c('young', 'older'), income_index = c(-1, 0, 1))
cells$population <- 1000
cells$householders <- cells$population * stats::plogis(
  3 - 0.6 * cells$log_rent + 0.8 * (cells$age_group == 'older') +
    0.2 * cells$income_index)
model <- fit_headship_model(cells, c('age_group', 'income_index'))
unchanged <- cost_adjusted_headship(model, cells, cells$log_rent)
adjusted <- cost_adjusted_headship(model, cells, cells$log_rent - log(1.2))
stopifnot(all(abs(unchanged$additional_households) < 1e-8),
  all(adjusted$additional_households > 0),
  all(adjusted$target_rate <= 1))

# A base-year gap can be positive; it is not forced to zero by normalization.
gap <- headship_stock_gap(c(100, 100), c(0.1, 0.1), c(5, 5), c(110, 120))
stopifnot(abs(gap$required_stock[1] - (100 / 0.9 + 5)) < 1e-10,
  gap$shortage[1] > 0, gap$signed_gap[2] < 0, gap$shortage[2] == 0)

target <- data.frame(age_group = c('young', 'older'),
  population = c(200, 300), householders = c(40, 150))
reference <- data.frame(age_group = c('older', 'young', 'young'),
  population = c(100, 100, 300), householders = c(60, 20, 120))
standardized <- reference_headship(target, reference, 'age_group')
stopifnot(all.equal(standardized$target_rate, c(0.35, 0.6)),
  all.equal(standardized$additional_households, c(30, 30)))
fails <- function(expression) inherits(try(expression, silent = TRUE),
  'try-error')
stopifnot(fails(reference_headship(target, reference[1, ], 'age_group')),
  fails(cost_adjusted_headship(model, cells, cells$log_rent + 1)),
  fails(headship_stock_gap(100, 1, 0, 100)))
cat('Cost-adjusted and reference-headship arithmetic checks passed.\n')
