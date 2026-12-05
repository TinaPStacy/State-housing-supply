#' Account for housing need under explicit household and vacancy targets.
#' @param target_households Households under a specified cost counterfactual.
#' @param target_vacancy Target all-unit vacancy share, not rental vacancy.
#' @param observed_stock Consistent stock for the same geography and date.
#' @return Signed gap and positive shortage. This function estimates no inputs.
housing_shortage_accounting <- function(target_households, target_vacancy,
  observed_stock) {
  stopifnot(length(target_households) == length(target_vacancy),
    length(target_households) == length(observed_stock),
    length(observed_stock) > 0,
    all(is.finite(c(target_households, target_vacancy, observed_stock))),
    all(target_households >= 0), all(observed_stock >= 0),
    all(target_vacancy >= 0 & target_vacancy < 1))
  required_stock <- target_households / (1 - target_vacancy)
  signed_gap <- required_stock - observed_stock
  data.frame(required_stock = required_stock,
    required_vacant = required_stock - target_households,
    signed_gap = signed_gap, shortage = pmax(0, signed_gap))
}
