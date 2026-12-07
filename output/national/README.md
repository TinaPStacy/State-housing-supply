# State Housing Navigator estimates

The website compares a baseline with five independent reform scenarios
for 2027–2031. The 2000 and 2024 housing shortfalls are estimates for those
years. The annual historical series uses a separate reference method.

To reproduce the state comparisons, install the locked R dependencies
with `code/bootstrap.R`. Run `code/download_national_headship.R`,
`code/prepare_national_pums.R`, `code/build_national_headship_inputs.R`,
`code/build_national_headship_models.R`, `code/download_national_local_stock.R`,
`code/build_national_shortfalls.R`,
and `code/build_national_peer_shortfalls.R` in that order. The Census API
requires a local `CENSUS_API_KEY`. Never commit it. The revised 2000 Census
samples are public federal files and are downloaded directly from Census.
The downloader records source URLs and checksums. Allow several gigabytes
for the original files and parsed caches.

`state_shortfalls.csv` reports the sum of positive Census PUMA gaps in
`shortfall` and the earlier net method in `statewide_net_shortfall`.
`local_shortfalls.csv` records the central components by PUMA and year.
The cheaper-peer comparison retains the statewide aggregation method.

Run `code/download_national_permits.R` and
`code/download_national_exposure.R` for permit and rail exposure inputs.
Reproduce Pennsylvania's separate local calibration with
`code/run_pa_benchmarks.R`, then run `code/build_national_benchmarks.R`
and `code/publish_national_benchmarks.R`. The latter copies checked CSVs
to the website. Source URLs and access metadata are saved next to each
cache. Transit feed licensing and attribution are recorded in the BTS
agency inputs. The website publishes aggregate counts and shares.

Inputs include Census 2000 SF1, ACS 2024 tables and microdata, Census
Population Estimates and Building Permits Survey data, FRED CPI and state
permits, Census TIGERweb geography, and the BTS National Transit Map.
`code/app/static/data/national_benchmark_exposure.csv` records the state
proxies and the unresolved share of recent homes without 2020 housing
weights. `data/pa_benchmark_parameters.csv` documents source estimates
and transfer, construction cost, completion and other assumptions.

Interpret the resulting values as conditional scenarios. The rent model
estimates an association, and the reform inputs do not identify the
impact of a particular state bill. Additional ADU and fee assumptions
are recorded in `data/additional_benchmark_parameters.csv`. The ADU
reference comes from California's 2025 E-1 release (26,648 added in 2024)
and ACS 2024 five-year detached housing stock. Fee scenarios use an
assumed cost response and fee cut, conditional on maintaining services.

Run `code/download_parking_housing_mix.R` to reproduce the ACS 2024
five-year B25127 weights. `data/parking_benchmark_parameters.csv` records
the shares and assumed responses by structure type. The cost model and
capacity model use separate portions of baseline construction. The low
case replicates the former cost-only scenario.
