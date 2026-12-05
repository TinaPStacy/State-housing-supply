#' Harmonize householders, age populations and occupancy within one year.
#' @param year 2000 Census or an available annual ACS year.
#' @return State totals and eight population/householder age groups.
load_shortage_year <- function(year) {
  decennial <- year == 2000
  dataset <- if (decennial) '2000/dec/sf1' else paste0(year, '/acs/acs1')
  groups <- if (decennial) c('P012', 'H016', 'H003', 'H005')
    else c('B01001', 'B25007', 'B25002', 'B25004')
  tables <- lapply(groups, function(group) download_shortage_table(dataset, group))
  dictionaries <- lapply(groups, function(group) shortage_dictionary(dataset, group))
  state_ids <- sort(tables[[1]]$state)
  tables <- lapply(tables, function(table) table[match(state_ids, table$state), ])
  numeric_column <- function(table, variable) {
    value <- as.numeric(table[[variable]])
    stopifnot(length(value) == 51, all(is.finite(value)), all(value >= 0))
    value
  }
  # The last label segment gives age; sums combine male/female and tenures.
  age_sum <- function(table, dictionary, pattern) {
    selected <- dictionary$variable[grepl(pattern, dictionary$label,
      ignore.case = TRUE)]
    stopifnot(length(selected) > 0)
    Reduce('+', lapply(selected, function(code) numeric_column(table, code)))
  }
  age_patterns <- c('15 to 17|18 and 19|20 years|21 years|22 to 24',
    '25 to 29|30 to 34', '35 to 39|40 to 44', '45 to 49|50 to 54',
    '55 to 59|60 and 61|62 to 64', '65 and 66|67 to 69|70 to 74',
    '75 to 79|80 to 84', '85 years and over')
  head_patterns <- c('15 to 24', '25 to 34', '35 to 44', '45 to 54',
    '55 to 64|55 to 59|60 to 64', '65 to 74', '75 to 84', '85 years and over')
  age_population <- sapply(age_patterns, function(pattern)
    age_sum(tables[[1]], dictionaries[[1]], pattern))
  householders <- sapply(head_patterns, function(pattern)
    age_sum(tables[[2]], dictionaries[[2]], pattern))
  stock <- numeric_column(tables[[3]], if (decennial) 'H003001' else 'B25002_001E')
  occupied <- numeric_column(tables[[3]], if (decennial) 'H003002' else 'B25002_002E')
  vacant <- numeric_column(tables[[3]], if (decennial) 'H003003' else 'B25002_003E')
  seasonal <- age_sum(tables[[4]], dictionaries[[4]], 'seasonal')
  stopifnot(all(stock == occupied + vacant),
    all(rowSums(householders) == occupied), all(seasonal <= vacant),
    all(age_population > 0), all(householders <= age_population))
  list(year = year, state_fips = state_ids, stock = stock,
    occupied = occupied, vacant = vacant, seasonal = seasonal,
    population = age_population, householders = householders)
}

#' Estimate a historical-benchmark gap without attributing it to rent costs.
#' @param current Harmonized state population and housing for one year.
#' @param benchmark Harmonized 2000 Census measurements.
#' @return Auditable gap, components, and vacancy sensitivity for every state.
estimate_annual_shortage <- function(current, benchmark) {
  stopifnot(identical(current$state_fips, benchmark$state_fips),
    all(is.finite(current$population)), all(current$population >= 0))
  rate <- benchmark$householders / benchmark$population
  historical_households <- rowSums(current$population * rate)
  potential_households <- pmax(current$occupied, historical_households)
  vacancy <- (benchmark$vacant - benchmark$seasonal) /
    (benchmark$stock - benchmark$seasonal)
  required <- function(vacancy_rate) {
    potential_households / (1 - vacancy_rate) + current$seasonal
  }
  target <- required(vacancy)
  signed_gap <- target - current$stock
  lower <- pmax(0, required(pmax(0, vacancy - 0.01)) - current$stock)
  upper <- pmax(0, required(pmin(0.99, vacancy + 0.01)) - current$stock)
  # Component identity: latent households plus target nonseasonal vacancies
  # less existing nonseasonal vacancies equals the signed stock gap.
  additional_households <- potential_households - current$occupied
  vacancy_gap <- potential_households * vacancy / (1 - vacancy) -
    (current$vacant - current$seasonal)
  stopifnot(all(abs(signed_gap - additional_households - vacancy_gap) < 1e-6))
  data.frame(state_fips = current$state_fips, period = current$year,
    observed_stock = current$stock, occupied_households = current$occupied,
    seasonal_homes = current$seasonal,
    historical_households = historical_households,
    potential_households = potential_households,
    additional_households = additional_households,
    target_nonseasonal_vacancy = vacancy,
    vacancy_gap = vacancy_gap, required_stock = target,
    signed_gap = signed_gap, shortage = pmax(0, signed_gap),
    lower = lower, upper = upper, benchmark_year = 2000,
    status = 'provisional_historical_benchmark_not_cost_adjusted',
    range_type = 'vacancy_plus_minus_one_percentage_point_not_confidence',
    model_version = 'shortage_0.1', source = 'Census 2000 SF1 and annual ACS')
}
