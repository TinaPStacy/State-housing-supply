# Estimating a nonzero housing shortfall in 2000

Decision recorded December 5, 2026: use cost-adjusted household formation
as the primary approach and comparable-population headship as a sensitivity
analysis. This replaces the assumption that observed 2000 formation rates
represent adequate housing. Numerical estimates are not yet available.

## Primary specification

Estimate the probability that a person is a householder using weighted
population cells and a conditional logit model. Controls should cover age,
income, education, employment and family structure, with geographic controls
where identified. Use household-population residents age 15 or older.
Exclude group quarters and consistently define one householder per occupied
housing unit. Reconcile weighted counts to Census totals before publication.

Assign an area-level, quality-standardized rent measure to every person,
including people who do not currently head households. Actual rent paid by
existing householders cannot stand in for the price facing all potential
households. Rent and income must use consistent geographic and dollar bases.

Choose an explicit lower-cost rent counterfactual informed by comparable
markets, with overlap checks and documented market selection. Do not use
2000's observed costs as the adequate-cost target. The exact reference
markets and target cost remain to be estimated and reviewed. A 30-percent
rent-to-income rule is not automatically a household-formation coefficient.

Add the model-predicted headship change under the cost counterfactual to
each cell's observed headship. Aggregate counterfactual households to states.
Preserving observed rates avoids treating the model's baseline fitting error
as unmet housing demand. Reject unsupported predictions and nonnegative
conditional rent effects for specification review rather than reversing signs.

The estimated association between rent and headship is not automatically
causal. Local amenities, migration and simultaneous supply and demand can
confound it. Test specifications, assess common support, and distinguish a
conditional scenario from an identified causal cost response.

## Comparable-population sensitivity

Select reference markets using explicit affordability and comparability
criteria, independent of unusually high headship outcomes. Standardize their
weighted headship rates to Pennsylvania's demographic composition. Match
age and economic characteristics, and assess family-structure sensitivity.
Do not treat every shared household as involuntary. Fail on uncovered cells
rather than silently applying national averages. Set minimum effective sample
sizes before extraction and model estimation. If the approaches use the same
reference markets, their agreement is not independent validation.

## Convert households to housing units

For each state and year, calculate:

`required_stock = target_households / (1 - target_nonseasonal_vacancy)
                  + seasonal_homes`

`signed_gap = required_stock - observed_stock`

Report the signed gap and `shortage = max(0, signed_gap)`. Select a vacancy
target independently of the presumption that 2000 was adequate. Match its
definition to the nonseasonal stock denominator. Neither approach supplies
the vacancy target automatically. Do not use a rental-only vacancy rate for
the entire stock. Evaluate plausible vacancy targets separately from model
and survey uncertainty, and label sensitivity ranges accordingly.

Estimate 2000 and subsequent years on a harmonized basis. Do not add a fixed
base-year deficit to the existing series. Hold the target-year population
fixed initially; endogenous migration is a separate counterfactual. A unit
shortfall is distinct from the number of cost-burdened households.

## Data and acquisition status

The existing repository has state-level 2000 SF1 counts, not the required
person-level covariates, common-support information or quality-adjusted rent
measure. The public Census microdata API documents ACS samples from 2005,
not the 2000 decennial sample. Official 2000 PUMS files exist as downloads.
IPUMS USA provides another API route, requiring account registration and a
locally configured API key. On December 5, 2026, the user approved scripted
official Census downloads as an exception to the repository's API-only rule.
Acquisition and harmonization are pending. No key should be pasted into chat
or committed.

No microdata have been acquired. No license or redistribution certification
is made for an unacquired extract. Save authorized raw and harmonized inputs
as CSV under data/, with acquisition code, dictionaries, source manifest,
sample identifiers, access dates, checksums and rights documentation. Never
commit IPUMS extracts without verifying the applicable redistribution terms.

## Implementation and validation status

`code/R/cost_adjusted_headship.R` supplies conditional model fitting,
observed-rate-preserving cost adjustments, weighted reference-cell
standardization and seasonal-aware stock accounting. It requires real,
harmonized inputs and explicit targets. It does not choose reference markets,
estimate a causal elasticity, implement survey-design inference or publish
website data. Complex-survey uncertainty and independent empirical validation
remain required. The existing website retains its labeled historical series.

Run `Rscript code/tests/test_cost_adjusted_headship.R` for deterministic
synthetic checks of unchanged-cost identity, positive base-year gaps, seasonal
accounting, weighted reference rates and missing-support failures. These
verify arithmetic only. They cannot validate an empirical shortfall estimate.
The test is included in `code/tests/run_offline.R`. Uses base R, no new package.

## Sources

- [Census microdata API coverage](https://www.census.gov/data/developers/data-sets/census-microdata-api.html)
- [Census 2000 PUMS documentation](https://www2.census.gov/programs-surveys/decennial/2000/technical-documentation/complete-tech-docs/pums.pdf)
- [IPUMS API access requirements](https://developer.ipums.org/docs/v2/get-started/)
- [IPUMS USA API support](https://developer.ipums.org/docs/v2/apiprogram/apis/microdata/)
- [Freddie Mac methodology](https://www.freddiemac.com/research/insight/housing-supply-still-undersupplied)

Freddie Mac's framework is a reference for cost-adjusted formation, not a
claim of replication. Its use of 2000 housing costs as a benchmark does not
itself estimate constraints already present in 2000.
