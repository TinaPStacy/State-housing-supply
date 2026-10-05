source("code/R/accounting.R")
stopifnot(all(accounting_permits(100, 0, 0.1, 3) == 0),
  identical(accounting_permits(100, 1, 1, 3), c(300, 0, 0, 0, 0)),
  abs(sum(accounting_permits(100, 1, 0.1, 3)) -
    300 * (1 - 0.9 ^ 5)) < 1e-8,
  inherits(try(accounting_permits(100, NA, 0.1, 3), silent = TRUE),
    "try-error"))
message("Accounting tests passed: no exposure, depletion, missing inputs.")
