# First estimation pass

October 5, 2026. These are research diagnostics, not dashboard projections.

Run `Rscript code/run_estimation.R` for the complete estimation and test
sequence. See `validation_decision.md` for the current assessment.
Archived API vintages 2014-2018 provide vintage-conditioned tests.
`vintage_forecast_errors.csv`, `vintage_forecast_scores.csv`, and
`vintage_national_scores.csv` preserve results. Release lags are unmodeled.

Run `Rscript code/estimate_baseline.R` from the repository root, then
`Rscript code/tests/test_baseline_audit.R`.

The Census PEP Vintage 2019 API supplies July 1 housing totals for
2010-2019. Each state's ten observations belong to the same release.
The API response is archived as CSV with a retrieval date and checksum.
No ACS releases are spliced into this series.

Four models are evaluated for every state and DC: no change, drift from
the first training observation, a five-observation linear trend, and
that trend damped by 0.9 per year. Forecasts anchor at the final observed
stock. Training requires at least five consecutive annual observations.
Horizons one through five are scored separately on identical observations.

Outputs are baseline_errors.csv and baseline_scores.csv. Errors preserve
state, origin, horizon, method, and vintage. Scores report mean absolute
percentage error and evaluation counts. There is only one five-year
evaluation per state. This is insufficient to calibrate five-year
uncertainty or choose a model confidently. Overlapping forecast errors
are dependent. The fixed vintage contains revisions unavailable in real
time, so this is retrospective evaluation, not a real-time forecast test.

No current forecast or uncertainty range is released from these files.
Direct Census downloads were authorized on October 5. The current housing
tables are distributed as XLSX rather than CSV. The extraction helper
reads the source in memory and archives worksheet values as CSV, retaining
headers and notes. No Excel file is stored in the repository. Metadata
records the source URL, source SHA-256, retrieval timestamp, and CSV MD5.
Cached data must pass the checksum check before reuse.

## Updated series and current candidates

Run `Rscript code/estimate_current_baseline.R`. This requires Python 3
(tested with 3.14, standard library only) on PATH for source extraction.
R performs data preparation and estimation. Run estimate_baseline.R first
to create the Census state/FIPS lookup. No additional R package is needed.

Sources: NST-EST2025-HU.xlsx (Vintage 2025, July 2020-2025) and
nst-est2020int-hu.xlsx (revised intercensal July 2010-2019). Their CSV
conversions are stored in data/raw with matching metadata CSV files.
The old 2019-vintage audit is retained for comparison and superseded by
revised_baseline_errors.csv and revised_baseline_scores.csv.

All 51 state/DC totals sum exactly to the U.S. control in every year.
The common April 2020 benchmark differs slightly between the two sources
for some states (Pennsylvania: 7 units; maximum absolute difference:
16 units). census_boundary_audit.csv preserves every discrepancy.
Training and forecast evaluation remain within each segment. We do not
interpret those differences as construction or silently smooth the join.
The long CSV explicitly retains the vintage and July 1 reference date.

current_baseline_candidates.csv contains four model paths for each state,
anchored at July 1, 2025 and extending through July 1, 2030. There is no
selected model, uncertainty band, or policy estimate. The no-change case
is a benchmark. The three trend models are sensitivity alternatives.
They do not yet account explicitly for ongoing implementation of existing
policies or for changing economic conditions. Forecast horizons are from
the observation date, not from a hypothetical reform implementation year.

Pennsylvania's 2025 source estimate is 5,882,221 units. Its 2030 candidates
are 6,016,767 (drift), 6,017,440 (recent trend, rounded), and 5,981,893
(damped trend, rounded). The no-change benchmark is 5,882,221.
The spread between models is not a confidence interval.

The revised older segment supplies one five-year evaluation per state;
the 2020-2025 segment supplies only one one-year evaluation after requiring
five training observations. Older archived vintages and further validation
are needed before selecting a model and calibrating forecast uncertainty.

The separate data/effect_extraction.csv records initial published findings
with outcome and denominator. These are not US state effect coefficients.
The next calibration tasks are completion timing, eligible local exposure,
existing policy restrictions, and transfer/displacement assumptions.
Parking still needs housing-outcome identification or an explicit
development-feasibility model. No missing estimate is encoded as zero.

Source documentation:
https://api.census.gov/data/2019/pep/housing/variables.html
https://www.census.gov/data/developers/data-sets/popest-popproj/popest.html
https://www.census.gov/data/tables/time-series/demo/popest/2020s-total-housing-units.html
