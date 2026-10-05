# State Housing Supply

## Overview

Task history, October 5: archived authorized Census tables as CSV,
verified source checksums and state-to-national totals, audited the 2020
boundary, and generated 1,020 state/model/horizon baseline candidates.
Baseline tests and candidate uniqueness/coverage checks passed.

**Estimation update, October 5, 2026:** The first all-state baseline audit
now runs on a single Census PEP vintage, separately from the mixed-vintage
ACS display. Four models are compared at one- through five-year horizons.
Results remain research diagnostics because the available history supports
only one five-year test per state. See `output/estimation/README.md`.
Initial study-specific effects are in `data/effect_extraction.csv`;
none has yet been approved as a transferable state policy coefficient.

Authorized direct Census downloads now extend the analysis through 2025.
Official housing tables are supplied as XLSX; the extractor reads them
in memory and stores CSV values and provenance, with no Excel data files
in the repository. Four preliminary baseline candidates per state extend
to 2030 in `output/estimation/current_baseline_candidates.csv`. These are
research alternatives, not validated no-new-policy projections.

A reproducible housing-policy research tool with an R pipeline and a
SvelteKit website. Historical coverage includes all 50 states and DC. Pennsylvania remains the first calibration target. The three benchmark scenarios
are missing middle, transit-oriented density, and parking reform.

The homepage is a four-chapter introduction (about two minutes), with a
state choice, everyday examples, and a skip option. Its three takeaways are
that supply affects choices, development takes time, and local context
matters. Four dashboard steps progressively reveal history, baseline,
policy controls, and comparisons. The HCI+ reference project is unchanged.

**Current status: research preview, not a validated policy simulator.**
Historical Census levels are available for all 50 states and DC. The earlier Pennsylvania baseline has been withdrawn: ACS totals use different Population Estimates Program vintages and cannot yet support comparable annual changes. Forecasts require a consistent series.
Policy effects are not calibrated. Missing results appear as not yet
estimated. No policy effects are invented or added together.

See `output/project_specification.md`, `output/model_and_assumptions.md`,
and `output/research_status.md` for specifications and remaining work.
The original challenge brief is in `project_details.txt`.

## Data Availability

Archived PEP housing API vintages 2014-2018 are stored as
`data/raw/pep_housing_YYYY.csv`, with corresponding `.metadata.csv` files
containing exact endpoints, retrieval dates, and checksums. Variables are
HUEST, state, DATE_ or DATE_CODE, and STNAME or GEONAME. Access year: 2026.
These are public Census federal statistical data, legitimately retrieved
for redistribution under the Census reuse policy below. They support
historical validation, not current housing levels.

New public source tables (access year 2026):

| Exact source filename | Archived CSV | Coverage |
|---|---|---|
| NST-EST2025-HU.xlsx | data/raw/NST-EST2025-HU.csv | 2020-2025 |
| nst-est2020int-hu.xlsx | data/raw/nst-est2020int-hu.csv | 2010-2020 |

Source URLs:
https://www2.census.gov/programs-surveys/popest/tables/2020-2025/housing/totals/NST-EST2025-HU.xlsx
https://www2.census.gov/programs-surveys/popest/tables/2010-2020/intercensal/housing/nst-est2020int-hu.xlsx

The Census Bureau supplies these public federal statistical tables.
Legitimate access and redistribution follow the Census reuse policy below.
Whole first-worksheet values, including source notes, are archived as CSV.
Each matching `.metadata.csv` records source and converted-file checksums.
The analysis uses state names, July 1 housing counts, and April benchmark
counts. `data/cleaned/pep_housing_segmented.csv` retains source vintages.

`data/raw/pep_housing_2019.csv` contains public Census PEP Vintage 2019
API responses (HUEST, NAME, DATE_CODE, DATE_DESC, and state). It covers
July 1, 2010-2019 for all 50 states and DC. Access year: 2026.
`data/pep_source_manifest.csv` records the exact endpoint, retrieval date,
and checksum, which is checked on reuse. These federal statistical data
were legitimately retrieved and may be redistributed with Census
attribution under the Census reuse policy linked below.
`data/cleaned/pep_housing_2019.csv` is the corresponding analysis panel.
This older vintage is for method development, not current forecasting.

Public Census ACS one-year API data cover 19 releases, 2005–2024, excluding
2020. Raw responses are stored as `data/raw/acs1_YYYY.csv`. The exact source
table is B25001 (Housing Units), not a downloadable source filename.
Variables are NAME, B25001_001E, B25001_001M, and state. The source is the
U.S. Census Bureau; access year is 2026. `data/source_manifest.csv` lists
each filename, endpoint, vintage, access date, variables, and checksum.

Example API endpoint (append the locally stored key for retrieval):
https://api.census.gov/data/2024/acs/acs1?get=NAME,B25001_001E,B25001_001M&for=state:*

These are publicly released federal statistical data, retrieved legitimately
through the API with a user-supplied key. Census attribution is retained.
They may be redistributed under the Census reuse policy:
https://www.census.gov/about/policies/copyright.html
The key is stored only in ignored `.Renviron`, never in public assets.

`data/cleaned/acs1_history.csv` assembles the state histories.
`data/evidence_inventory.csv` is an original screening inventory with links
to public research, not redistributed paper text or calibrated estimates.
Tina's Land-Use Reforms and Housing Costs paper is excluded.

No private or restricted datasets are included. HUD–USPS data remain a
potential validation source, pending reproducible acquisition and sharing
rights. Census housing units are the agreed fallback, and are not labeled
as postal addresses. Never splice the two measures into an unlabeled series.

## Instructions for Replicators

Run `Rscript code/run_estimation.R` to reproduce the full research step,
including archived-vintage validation and tests. This does not alter the
website. First retrieval needs the locally stored API key; checked-in
CSV caches support offline reruns.

After the baseline audit below, run `Rscript code/estimate_current_baseline.R`
to reproduce revised historical tests and current forecast candidates.
Python 3 (tested with 3.14, no third-party libraries) must be on PATH for
the source-table conversion. All statistical estimation remains in R.
This adds less than 10 MB and takes seconds with cached inputs.

For the new, separate baseline audit, run
`Rscript code/estimate_baseline.R`, then
`Rscript code/tests/test_baseline_audit.R` from the root. Existing R
dependencies suffice. Outputs are `output/estimation/baseline_errors.csv`
and `output/estimation/baseline_scores.csv`. Retrieval takes a network
request on the first run; cached estimation takes seconds and uses less
than 10 MB of additional storage. This research script does not publish
numbers into the website.

1. Work from the repository root. Install the R and Node versions below.
2. Run `Rscript code/bootstrap.R` to restore the project-local R library.
3. For fresh retrieval, set CENSUS_API_KEY in ignored `.Renviron`.
   Existing cached public CSVs allow reproduction without another API call.
4. Run `Rscript code/main.R` for the targets pipeline, then
   `Rscript code/create_manifest.R` for provenance and R dependencies.
5. Run `Rscript code/tests/test_models.R` for model checks.
6. From `code/app`, run `npm ci`, then `npm run dev`. Open the printed
   local address, normally http://127.0.0.1:5173.
7. Run `npm run check`, `npm test`, and `npm run build`.
8. Install the test browser with `npx playwright install chromium`, then
   run `npm run test:e2e`.
9. `npm run release:check` deliberately fails until validated Pennsylvania
   results exist for all three benchmarks. A build is not empirical approval.

On this machine Rscript is at
`C:/Program Files/R/R-4.6.0/bin/Rscript.exe`. In PowerShell invoke a quoted
path with `&`. All project paths are relative to the repository root.
To force fresh API retrieval, archive existing raw CSVs and invalidate the
raw_files target first. Do not overwrite a published vintage without review.

## List of Exhibits

No final manuscript exists. Current development exhibits are:

| Exhibit | Output filename | Producing script | Note |
| --- | --- | --- | --- |
| Historical stock | output/publication/history.csv | code/R/publish.R (line 6) | Pennsylvania ACS |
| Baseline projection | output/publication/projections.csv | code/R/baseline.R (line 49) | Exploratory |
| Forecast backtests | output/publication/backtests.csv | code/R/baseline.R (line 23) | Three- and five-year errors |
| Website previews | output/previews/*.png | code/app/scripts/capture-preview.mjs (line 1) | Development screenshots |

The Svelte Chart component renders historical and projection CSVs. Website
users can export an SVG chart. Policy-summary CSVs currently contain headers
only because no policy estimate has passed validation.

## Requirements

| Requirement | Tested configuration |
| --- | --- |
| OS | Windows; other operating systems not verified |
| R | 4.6.0; dependency versions in renv.lock |
| JavaScript | Node 24.18.0, npm 11.16.0; package-lock.json pins dependencies |
| Core packages | targets, jsonlite, quadprog, renv; Svelte 5, SvelteKit 2, D3 |
| Memory | Peak usage not measured; no large geographic analysis yet |
| Runtime | Initial data/pipeline run about 13 seconds after installation; network-dependent |
| Storage | Raw data about 34 KB; dependencies and test browser require additional space |

R reports locale and package-build-version warnings on this machine; the
pipeline and model checks pass. The R dependency inventory is
`output/r_dependency_inventory.csv`. The website CycloneDX SBOM is
`output/software_bill_of_materials.json` (regenerate with `npm run sbom`).

## Code Description

- `code/main.R` executes `_targets.R` from extraction to publication.
- `code/R/data.R` retrieves and validates Census annual housing-unit data.
- `code/R/baseline.R` compares recent and damped trends using held-out years.
- `code/R/publish.R` writes publication CSVs and website data assets.
- `code/R/synthetic_control.R` fits convex controls and donor sensitivity.
  No original empirical policy evaluation is claimed.
- `code/R/scenarios.R` handles joint draws, exposure, lags, and net stock.
  Its policy inputs remain uncalibrated.
- `code/app` contains SvelteKit pages, charts, data validation, and tests.
- `code/create_manifest.R` writes source and R dependency inventories.

## Folder Structure

```text
State-housing-supply/
|-- data/
|   |-- raw/                 # Public API response CSVs
|   |-- cleaned/             # Prepared annual series
|   |-- evidence_inventory.csv
|   `-- source_manifest.csv
|-- code/
|   |-- R/                   # Analysis functions
|   |-- app/                 # SvelteKit frontend and browser tests
|   |-- tests/               # R model tests
|   |-- bootstrap.R
|   `-- main.R
|-- output/
|   |-- publication/         # Website-ready CSVs
|   |-- previews/            # Rendered screenshots
|   `-- *.md                 # Methods, specification, research status
|-- _targets.R
|-- renv.lock
|-- project_details.txt
|-- AGENTS.md
|-- LICENSE
`-- README.md
```

The original blank `.empty` files are retained. Dependencies, credentials,
build caches, restricted data folders, and browser-test artifacts are ignored.

## Validation and Interpretation

The baseline compares a five-observation recent slope with damping of 0.9.
Rolling historical forecast mean absolute percentage errors are about 0.81%
(three years) and 1.01% (five years) for the selected damped model, compared
with 0.91% and 1.23% for the recent trend. These are exploratory backtests,
not a guarantee of future accuracy. Error ranges are not confidence intervals.

Completed checks: R calendar-gap, exposure, completion-lag, and known-effect
synthetic-control tests; three data-contract tests; four browser tests;
Svelte type checks; static production build; desktop screenshot inspection.
Browser tests cover mobile overflow, state persistence, question branching,
keyboard map selection, unavailable results, and research pages.

The empirical release gate correctly rejects the incomplete policy results.
Remaining work includes local treatment/donor panels, policy screening,
placebo and spillover analysis, synthetic difference-in-differences, existing
policy mapping, all three calibrations, joint uncertainty, independent
replication, final slide deck, and five-minute demo video. See research_status.

## Repository and Release Status

Private repository: https://github.com/TinaPStacy/State-housing-supply

The original skeleton was uploaded through the connected GitHub account.
Local and remote initial commits have separate histories. A fetch attempt
still returns Repository not found with command-line credentials. Local work
has not been pushed, and no histories were overwritten. Reconcile access and
histories before the next Git upload. Repository visibility was not changed.

Code uses MIT, permitted by the challenge rules checked October 4, 2026.
Source datasets and dependencies retain their own terms. Public repository
conversion and website deployment require Tina's release authorization.

## Documentation Workflow

Update this README after every completed task. Keep data, dependencies,
reproduction steps, exhibits, status, and limitations current. Append a dated
entry. Keep inputs and tabular outputs as CSV and use API retrieval code.

## References

- https://housingchallenge.turnout.rocks/handbook.html
- https://housingchallenge.turnout.rocks/rules.html
- https://worldbank.github.io/wb-reproducible-research-repository/guidance_note_wb.html
- Individual study links are in data/evidence_inventory.csv.

## Task History

### 2026-10-04: Repository setup and challenge brief

Created data, code, and output with blank `.empty` files. Saved project
brief and Tina's instructions, established the README reproducibility
sections, initialized local Git, and uploaded the seven-file skeleton to
the private repository through the connected account. Recorded the separate
local/remote histories and command-line authentication limitation.

### 2026-10-04: Research and analysis foundation

Added the candidate evidence inventory, parking feasibility assessment,
project specification, scenario comparison, and Model and Assumptions
Overview. Retrieved 19 ACS annual releases through the API, cached CSVs,
compared baseline models, and generated Pennsylvania exploratory outputs.
Added targets workflow, renv lockfile, model arithmetic, and model tests.
The Census key remains ignored and absent from publication outputs.

### 2026-10-04: Guided SvelteKit website

Built a six-chapter introduction with three takeaways, state selection,
interactive everyday examples, a skip option, and question-based dashboard
entry points. Moved the explorer off the homepage. Four dashboard steps
mirror the introduction. Added methods, evidence, downloads, URL persistence,
and accessible alternatives. No policy estimates are fabricated.

### 2026-10-04: Verification and local preview

R tests, three contract tests, four browser tests, Svelte checks, and static
build pass. Fixed an initial hydration interaction uncovered by browser
testing. Reviewed desktop screenshots and mobile overflow. Generated
provenance and dependency inventories. Verified that the empirical release
gate blocks unvalidated scenarios. Opened a local preview; did not publish.

### 2026-10-04: Clarified slide five's illustration

Labeled the housing-capacity illustration as before and after on the same
lot. Separated it from the local-context discussion with a divider and
heading, and stacked the urban and rural examples to remove the misleading
alignment between four homes and rural areas.

## Latest task: design, review, and national coverage (2026-10-04)

Shortened the introduction to four slides, added clearly fictional household
examples and licensed neighborhood photographs, and applied lavender and
baby blue colors. Photo attribution, source URLs, and license verification
are recorded in data/photo_credits.csv. Photographs do not depict the
fictional households or their homes.

Reviewed REVIEW.md and recorded addressed and pending items in
output/review_response.md. Historical levels now cover all 50 states and
DC. Points represent separate Census vintages, not construction counts.
National causal estimates and forecasts remain pending. Earlier baseline
backtests are development diagnostics, not validated release results.

Repository remains private. Local previews have not been published.

Validation: Svelte checks, three data checks, production build, and four
browser tests passed. GitHub authentication is working; the earlier access
limitation recorded in task history is resolved.

### 2026-10-05: Estimation and archived-vintage validation

Archived Census source tables and historical API releases with checksums.
Built all-state baseline candidates through 2030 and separated benchmark
revisions from forecast-growth errors. The complete cached research run
and tests pass. Documented the decision to retain candidate models without
claiming validated policy effects or uncertainty bands in
output/estimation/validation_decision.md. No website results were changed.
