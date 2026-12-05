# Descriptive state peers

Four peers are selected for each of the 50 states and DC. These are
descriptive comparisons, not synthetic controls or causal estimates.

Inputs are July 2020 population and Census region from the cached
NST-EST2025-ALLDATA.csv and 2019 ACS one-year per-capita income
(B19301_001E, nominal 2019 dollars). Using starting-period characteristics
avoids choosing peers based on subsequent housing growth. Population is
revised Vintage 2025, not a real-time 2020 information set.

Across all 51 geographies, standardize log population and log income by
subtracting their mean and dividing by their sample standard deviation.
Distance = sqrt(population z-score difference squared + income z-score
difference squared + 1 if Census regions differ). Choose the four smallest
distances, excluding the selected state, with FIPS as a deterministic tie
breaker. Region is a preference, not a strict boundary. This transparent
equal-weight rule is a design choice, not a statistically fitted model.

Compare each peer's percentage housing-stock growth from 2020 to 2025
using the same Census PEP Vintage 2025 as the selected state and US.
Neither housing growth nor policy adoption enters matching. Differences
in demographics, urbanization, prices, policy and seasonal homes remain.
DC and very large states may have weak matches. Income sampling error and
local living costs are not adjusted. Peers need not be reciprocal.

Reproduce from the repository root:
`Rscript code/build_peer_states.R`, or use `targets::tar_make()`.
Requires existing R/jsonlite and the Census API credential for an uncached
download. Credentials remain in ignored .Renviron. Cached CSVs permit
offline reproduction. Metadata stores the public URL and CSV checksum.

Public Census API dataset (no original downloadable filename):
https://api.census.gov/data/2019/acs/acs1?get=NAME,B19301_001E&for=state:*

Local file: data/raw/acs2019_state_income.csv. Access year: 2026.
Variables: NAME, B19301_001E, state. Public US federal government data,
legitimately accessed via the Census API and redistributable. Existing
population provenance remains in data/raw/NST-EST2025-ALLDATA.metadata.csv.
Published matches: output/publication/peer_states.csv, copied to app data.
No causal release status changes.
