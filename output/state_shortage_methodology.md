# State housing shortage: method investigation

Reviewed October 6, 2026. State estimates are not yet produced or validated.

## What Freddie Mac estimates

Freddie Mac's November 2024 estimate for Q3 2024 combines roughly 1 million
potential additional households with 2.7 million additional vacant homes.
Its counterfactual returns real rents to 2000 levels. An Oaxaca-Blinder
decomposition attributes part of differences in household formation to
housing costs, controlling for characteristics such as income, education,
age, race, marriage, and children. Adjusted headship rates are applied to
population in five-year age groups using CPS-ASEC/IPUMS. Rent inputs are
from RealPage. The vacancy target is 11.7%, based on 1994–2003, compared
with 10.1% observed in Q3 2024. It includes seasonal and off-market units.

Source: https://www.freddiemac.com/research/insight/housing-supply-still-undersupplied

Their February 2020 state study uses state vacancy deviations from a
stock-weighted national historical average, applied to its then-national
13% vacancy target. Historical state vacancies came from Moody's for
1970–2000. Age-specific adjusted household formation is applied to each
state, with household totals reconciled across survey systems. The report
also explores migration. It estimates 2018 conditions, not current gaps.

Source: https://www.freddiemac.com/research/insight/20200227-the-housing-supply-shortage

## Accounting identity

For state s, desired households H*_s, target vacancy rate v*_s, and actual
housing stock K_s:

    required_stock_s = H*_s / (1 - v*_s)
    signed_gap_s = required_stock_s - K_s
    shortage_s = max(0, signed_gap_s)

The difficult estimation is H* and v*, not the subtraction. Required vacant
homes must be computed against the target stock, not added using an
inconsistent denominator. Preserve signed gaps in research outputs. Sum
positive state gaps separately from the signed national balance because
homes in one state cannot meet demand in another. A state aggregate can
also conceal local shortages and unusable units.

## Recommended public-data adaptation

1. Use public Census microdata to estimate household formation by age and
   state. Count householders per person, not householders per household.
   Harmonize group-quarters exclusions, survey universes, weights, and
   the treatment of teenagers before estimating rates. Pool years or use
   partial pooling for small states; publish effective sample sizes.
2. Estimate a household-formation counterfactual holding measured
   demographics and incomes fixed while replacing housing costs with
   a documented historical affordability benchmark. Public ACS rent
   measures can replace RealPage, but represent a different rent universe.
   Verify historical coverage before choosing the benchmark. The 2000
   benchmark requires harmonized Census/CPS inputs, not a nonexistent
   ACS 2000 one-year series. A simple return to historical headship rates
   is a sensitivity check, not proof all change was caused by housing costs.
3. Build state vacancy benchmarks using public historical Census/HVS
   data, separately examining for-rent, for-sale, seasonal, and other
   vacancies. Use stable historical windows and show alternatives. Never
   apply 11.7% to every state without accounting for composition. Do not
   confuse the rental vacancy rate with all vacant homes divided by stock.
4. Reconcile household and stock totals within the same survey universe
   and year before using the accounting identity. ACS, CPS, HVS, and PEP
   totals differ. Use explicit calibration factors rather than subtracting
   incompatible totals. Do not combine 2024 household demand with 2025
   stock without a documented update.
5. Report sampling uncertainty and benchmark sensitivity separately.
   Bootstrap or replicate-weight the formation model; show the impact
   of alternative rent and vacancy benchmarks. Assess endogeneity of
   rents and migration. This is a conditional model, not a causal count
   of people prevented from forming households.
6. Compare national aggregation with published estimates without forcing
   the state estimates to sum to 3.7 million. Backtest where feasible and
   compare state findings to local market evidence before promotion.

## Reproduction constraints and status

The public articles do not supply a complete runnable replication package
or full coefficients in the material inspected. Commercial RealPage rent
and Moody's historical inputs cannot be assumed redistributable here.
An exact replication is therefore not currently reproducible from this
repository. The public-data adaptation is feasible research work, but it
changes measurement and needs estimation and validation before publication.
Existing Census stock/population and rent-burden inputs are available.
Microdata harmonization, cost-adjusted formation estimation, historical
vacancy targets, and uncertainty remain outstanding.

code/R/state_shortage.R implements the accounting layer and rejects missing
inputs. It does not invent target households or vacancy benchmarks.

## Dashboard headline contract

After validation, the first state panel should show:

    Estimated housing shortfall: [rounded central estimate] homes
    [reference year] | [sensitivity range]

An expandable explanation separates homes for potential households from
vacancy needs. Round to thousands (or hundreds for small states), not units.
Where no positive gap is estimated, say that explicitly, without claiming
every local market has enough housing. Until these inputs are ready, show
the shortage as not yet estimated, never a homes-per-person gap relabeled
as missing homes. The national-average and 90th-percentile lines remain
descriptive context only.


## October 7, 2026: implemented annual historical benchmark

This update supersedes earlier statements that no state counts are available.
The new counts are provisional historical benchmarks, not cost-adjusted
Freddie Mac replications or release-ready causal estimates.

Coverage: 50 states and DC, 2010–2024 except 2020 (714 observations).
The standard 2020 ACS one-year release is unavailable. No interpolation or
2025 extrapolation is used. Census 2000 provides each state's age-specific
headship rates in eight groups (15–24 through 85+) and nonseasonal vacancy
rate. Annual ACS provides current populations, households and housing.

For state s and year t:
- Historical households = sum of age population(t) × headship rate(2000).
- Potential households = max(observed households, historical households).
- Vacancy target = (vacant2000 − seasonal2000) / (stock2000 − seasonal2000).
- Required homes = potential households / (1 − vacancy target)
  + current seasonal homes.
- Signed gap = required homes − observed stock; displayed gap = max(0, gap).

The CSV preserves signed gaps, components, required stock, and assumptions.
Ranges vary only vacancy by ±1 percentage point, not sampling error or
uncertainty about headship. The population denominator includes group quarters
in both sources. Changing marriage, preferences, migration, institutional
living, survey weights and population controls can move these estimates.
The year 2000 is a transparent reference, not proven housing-market balance.
Aggregate state gaps do not identify local needs or capture interstate
migration that scarcity may have prevented. Existing seasonal homes are
retained, not assumed available for year-round households.

Pennsylvania 2024: 49,343 homes (rounded headline 49,000), vacancy sensitivity
0–111,709. Sum of positive state gaps: 4,991,500, not Freddie Mac's 3.7 million.
Do not calibrate these estimates to that total or interpret them as equivalent.
Annual ACS stock is used throughout this calculation; Census PEP stock remains
separate in the progress and per-resident charts.

Reproduce from the repository root with
`Rscript code/build_state_shortages.R`. Inputs cache in `data/raw/shortage/`;
checksums verify raw table reuse. Run `Rscript code/tests/run_offline.R`.
Outputs: `output/publication/state_shortages.csv`, the matching app CSV,
and the rounded 2024 snapshot `output/state_shortages_2024.md`.

Sources: https://api.census.gov/data/2000/dec/sf1.html and
https://api.census.gov/data/2024/acs/acs1.html (substitute year for earlier ACS).
Raw filenames: `2000_dec_sf1_{P012,H016,H003,H005}.csv` and
`{year}_acs_acs1_{B01001,B25007,B25002,B25004}.csv`, with `.metadata.csv`
and `_dictionary.csv` companions. These API responses have no upstream file
name; local filenames identify dataset and table. All estimate variables in
these groups, NAME and state are retained; margins of error are not included.
Public US Census federal data, accessed October 2026, lawfully downloaded
through the public API and redistributable as federal statistical data.
Metadata records public request URL, retrieval UTC and checksum, without keys.
Existing R/jsonlite and app dependencies suffice; no new dependency added.
