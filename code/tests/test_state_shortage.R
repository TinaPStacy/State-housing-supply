source('code/R/state_shortage.R')
check <- housing_shortage_accounting(c(90, 90), c(0.1, 0.1), c(95, 105))
stopifnot(all(check$required_stock == 100),
  all(check$required_vacant == 10),
  all(check$signed_gap == c(5, -5)),
  sum(check$shortage) == 5, sum(check$signed_gap) == 0)
stopifnot(inherits(try(housing_shortage_accounting(NA, 0.1, 100),
  silent = TRUE), 'try-error'),
  inherits(try(housing_shortage_accounting(90, 1, 100),
    silent = TRUE), 'try-error'))
cat('State shortage accounting checks passed.\n')
