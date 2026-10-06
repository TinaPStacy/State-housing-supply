# Housing adequacy metrics: options (2026-10-06)

Recommendation: use a small set of distinct indicators, not a single
red/green housing-stock score. State totals can conceal local mismatches.

| Question | Metric | Interpretation and benchmark |
| --- | --- | --- |
| Is supply keeping pace? | Housing and population growth, indexed to a common year | Descriptive comparison, not a shortage estimate. Household size and suppressed migration matter. |
| Can people find a home? | Rental vacancy and homeowner vacancy, separately | Compare with state history and comparable markets, with sampling uncertainty. No universal optimal rate. Exclude seasonal and unavailable vacancies from available-home measures. |
| Can people afford housing? | Rent burden, especially over 50% of income | Established burden threshold; also report over 30%. Reflects incomes as well as supply. |
| How much housing is needed? | Potential households plus a vacancy allowance | A modeled target, requiring explicit household-formation, vacancy, geography, and timing assumptions. Not ready for the app. |

Units per person are useful context but have no universal healthy level.
Observed households equal occupied housing units, so units per household
mostly reflect vacancy and miss suppressed household formation. Family
counts omit people living alone and unrelated households. Potential
households are conceptually preferable for a need target but must be
estimated, including uncertainty. A national growth average is not a need
target. Do not apply a national gross vacancy target to state rental rates.

Suggested future sequence: housing versus population growth; available
rental homes; severe rent burden; policy evidence and projected additions.
Use matched dates and definitions, reproducible Census APIs, uncertainty
for survey estimates, and separate seasonal housing. Do not combine ACS
and PEP into an unlabeled time series. These are proposed additions, not
implemented data products.

Sources checked October 6, 2026:
- Census vacancy definitions:
  https://www.census.gov/housing/hvs/definitions.html
- Census household definitions:
  https://www.census.gov/programs-surveys/cps/technical-documentation/subject-definitions.html
- Census rent burden thresholds:
  https://www.census.gov/newsroom/press-releases/2024/renter-households-cost-burdened-race.html
- Freddie Mac potential household and vacancy methodology:
  https://www.freddiemac.com/research/insight/housing-supply-still-undersupplied

Implemented now: separate state and national 2020–2025 growth bars using
existing stock data, with no good/bad label. Further adequacy metrics need
new data acquisition and validation before display.
