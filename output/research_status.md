# Research and release status

Last reviewed: October 5, 2026.

## New estimation work

The prior mixed-vintage baseline is withdrawn. A separate PEP Vintage
2019 API panel now supports four-model historical forecast comparisons
for every state and DC. Results and limitations are documented in
`output/estimation/README.md`. Direct Census downloads were subsequently
authorized. Revised intercensal and Vintage 2025 tables are now archived
as CSV, with national-total checks and an explicit benchmark-boundary
audit. Current baseline candidates run through 2030 for every state.
These do not yet establish validated no-new-policy or reform effects.

Initial source-specific findings are recorded in
`data/effect_extraction.csv`, preserving outcomes and denominators.
Lower Hutt's permitting response is not a percentage stock effect.
LA's reported lack of supply-rate response remains in the evidence base.
Buffalo parking provision cannot substitute for a housing supply effect.

## Completed

- Candidate inventory includes international cases and Yonah Freemark's
  NYC/Philadelphia research. Tina's excluded paper is not used.
- Public Census ACS API extraction runs using a locally stored key.
- Annual 2005–2024 observations are cached as CSV, excluding standard 2020
  ACS one-year estimates, which were not released.
- Research baseline candidates run; no model is selected for release.
- A SvelteKit introduction and progressively disclosed dashboard consume
  published CSV outputs.
- Synthetic-control and scenario arithmetic are implemented and tested
  separately from empirical calibration.

## Parking feasibility assessment

San Diego offers a geographically targeted 2019 policy, but subsequent
Complete Communities rules and statewide parking reform overlap its
five-year window. Historical eligibility maps and concurrent-policy
exposure must be established before defining treatment and donors.

Buffalo provides longer follow-up, but its Green Code altered multiple
regulations. A citywide synthetic control would initially identify the
package. Do not label that coefficient a parking-only effect.

Hartford and Seattle remain secondary candidates. Exact treatment timing,
historical boundaries, transit eligibility, and other policy changes need
an audit. A current transit map is not a historical treatment map.

**Conclusion:** enough cases exist for investigation, but no clean
parking-specific calibration has yet been established. A favorable result
is not a criterion for selecting a design.

## Required before empirical release

1. Complete policy-design screening independently of effect extraction.
2. Record exact published-study versions, estimates, denominators,
   uncertainty, and follow-up in a reviewed extraction table.
3. Build local treatment and donor panels from reproducible API sources.
4. Register case-specific fit and exclusion criteria before looking at
   post-treatment gaps. Perform placebos and donor sensitivity.
5. Reconcile LA studies' outcomes, timing, and identification.
6. Map Pennsylvania policy exposure, transit, demand, and urbanicity.
7. Establish transportable effects or justified feasibility assumptions
   for all three scenarios, including rural evidence gaps and displacement.
8. Model existing policy implementation in the baseline explicitly.
9. Propagate joint uncertainty and publish evidence-coverage measures.
10. Independently reproduce results before preparing final submission media.

The earlier trend baseline and its ranges are withdrawn. No current
structural no-new-policy counterfactual is validated.

Git access was restored and histories reconciled on October 4.
The repository remains private and the website remains local.


## October 5 review remediation

The active targets pipeline and website now use segmented PEP history,
not mixed-vintage ACS. Archived-release tests are treated as revision
bias diagnostics. An accounting prototype is tested but has no calibrated
state exposures or response parameters. See output/review_response.md for
completed engineering work and remaining research and release decisions.

## October 6: Exploratory interface and shortage research

The local dashboard now includes research-reference what-if simulations
(Auckland permitting, Sao Paulo modeled stock, and a Swedish parking model).
These are assumption-driven illustrations, not validated state forecasts or
benchmark coefficients. Exposure is user-chosen, not mapped; timing,
demolition, and transfer assumptions are explicit. Empirical release gates
remain unchanged. See output/exploratory/README.md.

Freddie Mac's national and earlier state shortage methods were investigated.
The accounting function is tested, but cost-adjusted household formation and
state historical vacancy benchmarks are not estimated. Commercial inputs
prevent assuming exact open replication; a public-data adaptation is outlined
in output/state_shortage_methodology.md. No state shortage headline value has
been fabricated from the descriptive homes-per-person charts.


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
