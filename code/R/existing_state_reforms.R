#' Scale the incremental response to exclude verified existing rights.
#' The NC proxy is an upper estimate of remaining geographic eligibility;
#' it assumes recent construction mix represents future parking exposure.
existing_reform_scope <- function() {
  rules <- read.csv('data/existing_state_reforms.csv',
    colClasses = c(state_fips = 'character', effect_date = 'character'))
  stopifnot(!anyDuplicated(rules[c('state_fips', 'scenario')]))
  rules$remaining_scope <- 1
  rules$remaining_scope[rules$remaining_scope_method == 'zero'] <- 0
  coastal <- c('013', '015', '019', '029', '031', '041', '049', '053',
    '055', '073', '091', '095', '129', '133', '137', '139', '141',
    '143', '177', '187')
  housing <- read.csv('data/raw/national/acs2024_bg_37.csv',
    colClasses = c(county = 'character'))
  recent <- housing$B25034_002E + housing$B25034_003E
  stopifnot(all(coastal %in% housing$county), all(recent >= 0),
    all(is.finite(recent)), sum(recent) > 0)
  rules$remaining_scope[rules$remaining_scope_method ==
    'nc_coastal_recent_homes'] <- sum(recent[housing$county %in% coastal]) /
    sum(recent)
  rules
}

#' Apply once, to unadjusted national benchmark paths.
apply_existing_reform_scope <- function(paths, rules) {
  key <- paste(paths$state_fips, paths$scenario)
  index <- match(key, paste(rules$state_fips, rules$scenario))
  matched <- !is.na(index)
  paths$additional_net_homes[matched] <-
    paths$additional_net_homes[matched] * rules$remaining_scope[index[matched]]
  paths$status[matched] <- rules$policy_status[index[matched]]
  paths
}
