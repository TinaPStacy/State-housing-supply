# State Housing Supply

## Overview

A reproducible state housing research tool built with R and SvelteKit.
The local website shows Census housing history for all 50 states and DC,
plus evidence for missing middle, transit density, and parking reforms.
The four-slide introduction leads to two dashboard views: state overview
and reform evidence. The repository remains private.

The primary publication pipeline now uses revised Census PEP history,
with separate 2010-2019 and 2020-2025 segments. It does not publish policy
estimates or baseline candidates. Research forecasts remain unvalidated.
Archived-vintage errors are revision diagnostics, not model-selection
criteria. See output/estimation/validation_decision.md.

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

1. Install R 4.6.0, Node 24, and Python 3 (python3 or python on PATH).
2. From the root, run `Rscript code/bootstrap.R` to restore R dependencies.
3. Run `Rscript code/main.R`. The targets pipeline retrieves missing Census
   tables, verifies cached source checksums, prepares the segmented series,
   evaluates research models, and publishes only historical observations.
   The cached public data support reruns without a key or network access.
4. Run `Rscript code/tests/run_offline.R` for all analytical tests without
   retrieval or Python. Tests use the checked-in source CSVs.
5. In code/app, run `npm ci`, `npm run check`, `npm test`, and
   `npm run build`. Start the local preview with `npm run dev`.
6. Install Chromium once (`npx playwright install chromium`) and run
   `npm run test:e2e` from code/app for browser tests.
7. Optional research: run `Rscript code/run_estimation.R`, then
   `Rscript code/revision_diagnostics.R`. Archived API retrieval requires
   CENSUS_API_KEY in ignored .Renviron only when a cache is missing.

The empirical release check deliberately fails until independent evidence
signoff is implemented and validated policy results exist. A build is not
scientific release approval. CI configuration runs offline analytical and
app tests after dependency installation; remote execution is not yet verified.

## List of Exhibits

No final manuscript exists. Current development exhibits are:

| Exhibit | Output filename | Producing script | Note |
| --- | --- | --- | --- |
| Historical stock | output/publication/history.csv | code/R/publish.R (line 6) | All-state segmented PEP |
| Revision bias | output/estimation/revision_bias_diagnostics.csv | code/revision_diagnostics.R (line 1) | Diagnostic only |
| Website previews | output/previews/*.png | code/app/scripts/capture-preview.mjs (line 1) | Local screenshots |

The chart shows annual stock changes, omitting the 2020 boundary. It exports
an SVG with title, source, and legend. Forecast and policy-summary CSVs
contain only headers because no estimate has passed release validation.

## Requirements

| Requirement | Tested configuration |
| --- | --- |
| OS | Windows; other operating systems not verified |
| R | 4.6.0; dependency versions in renv.lock |
| JavaScript | Node 24.18.0, npm 11.16.0; package-lock.json pins dependencies |
| Core packages | targets, jsonlite, quadprog, renv; Svelte 5, SvelteKit 2, D3 |
| Memory | Peak usage not measured; no large geographic analysis yet |
| Runtime | Initial data/pipeline run about 13 seconds after installation; network-dependent |
| Storage | Raw tables are under 1 MB; dependencies and browser need additional space |

R reports locale and package-build-version warnings on this machine; the
pipeline and model checks pass. The R dependency inventory is
`output/r_dependency_inventory.csv`. The website CycloneDX SBOM is
`output/software_bill_of_materials.json` (regenerate with `npm run sbom`).

## Code Description

- `code/main.R` executes `_targets.R` from extraction to publication.
- `code/R/data.R` retains the legacy ACS extraction for archival research.
- `code/R/housing_tables.R` prepares the active PEP tables.
- `code/R/accounting.R` implements uncalibrated redevelopment arithmetic.
- `code/R/baseline_audit.R` compares four research baseline models using held-out years.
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

Five-year baseline validation remains incomplete. Archived-vintage errors
reflect method changes and revisions, not just forecasting error. No model
or uncertainty interval is selected for release. The fixed revised series
also offers only one five-year origin per state and uses hindsight revisions.

Checks cover exposure, completion lags, synthetic-control arithmetic,
forecast leakage, revision decomposition, source parsing, publication,
accounting depletion, scenario contracts, and browser navigation.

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

### 2026-10-05: Second-review implementation

Replaced the active ACS forecast pipeline with segmented PEP history,
removed withdrawn public backtests, consolidated forecasting, added a fixed
state lookup, portable Python discovery, and header-based table parsing.
Added offline source/publication/accounting tests, signed revision-bias
outputs, scenario contract tests, CI and security workflow configuration.
The dashboard now has two useful views, annual stock-change bars, printable
briefs, self-contained chart labels, base-aware links, and filtered evidence.
No hypothetical coefficient was promoted to a state policy estimate.
See output/review_response.md for verification and unresolved research work.

## AI, licenses, and release responsibilities

OpenAI Codex assisted with code, documentation, research screening, and
interface development. No pretrained model weights or embeddings are
included. The team must review, explain, and independently reproduce the
work before submission. External services include Census data endpoints
and source websites; dependency and data terms are documented separately.

MIT was selected for a short, permissive code license that supports reuse.
Photographs are excluded from the MIT grant and retain Unsplash terms;
see LICENSE and data/photo_credits.csv. Data retain their source terms.

The challenge's dependency rule requires organizer clarification for GPL
analysis tools, including R and several locked packages. No compliance
claim is made. Dependabot and CodeQL configuration files are present, but
repository security settings, private-repository eligibility, zero-alert
status, and workflow execution have not been verified. R is outside the
configured CodeQL language coverage. Before submission, export GitHub's
SBOM and supplement its coverage with the R dependency inventory. The
current npm SBOM is a development artifact, not the required final export.


Validation for the second review: the offline R tests, four JavaScript
contract tests, four browser tests, Svelte checks, and static build pass.
Desktop previews were inspected and mobile overflow checked. Remote CI,
CodeQL execution, organizer clarification, and scientific release remain
pending. REVIEW.md was preserved as supplied.

### 2026-10-05: Scrolling introduction and focused dashboard

Replaced the introductory card deck with a visual scrolling story and one
fictional household example using the existing licensed photograph. The
100-lot illustration shows three lots replacing one home with four each:
12 homes built, three replaced, and nine net additions. Counts and timing
are explicitly illustrative, not empirical estimates. The graphic responds
to scrolling in either direction without automatic animation or sliders.

The dashboard now has four focused slides: housing stock, annual change,
reform projections, and additional homes. The final two remain explicitly
not yet estimated. State and slide persist in shareable URLs, including
browser back navigation and legacy overview/reforms links. Sources, data
alternatives, downloads, sharing, and printing are in a details disclosure.
The new StockChart component separates Census source segments at 2020.

Validation: four browser tests and four data-contract tests passed; Svelte
checks reported zero errors or warnings, and the static build passed.
Desktop and mobile screenshots were inspected. Research methods, CSV
contracts, and empirical release gates are unchanged. Forecast rendering
and reform selection still require validated publication results. Local
preview only; no website deployment or repository visibility change.

### 2026-10-05: Three neighborhood mechanisms and chart proportions

Replaced the 100-lot teaching example with a shared 3-by-3 neighborhood
component. Separate missing-middle, transit-density, and parking examples
show before/after/net additions without summing policy effects. Parking
removal is explicitly conditional on housing already being allowed.
The dashboard policy selector connects each illustration to existing
research summaries and evidence links; state impacts remain unestimated.
Policy selection persists in the URL and browser history.

Added 18 percent headroom to the historical line-chart scale, increased
axis-label sizes, fitted desktop charts to their column, and retained
contained scrolling for readable mobile charts. Adjusted the conceptual
comparison chart's spacing. Browser tests cover all three mechanisms,
reverse scrolling, policy selection persistence, and mobile navigation.
Screenshots were reviewed on desktop and mobile. No empirical coefficients
or data contracts changed. These examples are not projected state impacts.


### 2026-10-05: Introductory comparison-chart correction

Moved both scenario labels clear of their lines, labeled housing stock,
and added a vertical bracket showing extra homes at the same future date.
Both paths retain a common starting point. The illustration remains
explicitly non-empirical. Checked the rendered desktop and mobile layouts.

### 2026-10-05: General-audience opening

Replaced the fictional Maya example with a direct introduction connecting
housing choices to commuting, family, and household budgets. Retained the
licensed neighborhood photo and the affordability qualification. Removed
the fictional-character disclaimer and checked the opening copy in source.

### 2026-10-06: State map and comparative growth

Added a compact expandable schematic state map, including DC, synchronized
with the dropdown and shareable URL. Replaced the repeated neighborhood
illustration on dashboard slide 3 with 2020–2025 housing-stock growth for
the selected state and United States. National growth uses summed state
levels, not an average of state growth rates. Both endpoints use Census
Vintage 2025. The national rate is explicitly a comparison, not a target.
Policy evidence selection now appears with the pending impact slide.
No population, vacancy, or household-need benchmark is implied.

Validation: Svelte check passed without warnings, four browser tests passed,
and the static build passed. Benchmark research and source links are saved
in output/housing_adequacy_options.md. Peer comparisons are proposed, not
implemented; a causal synthetic control requires a specific reform and
pretreatment validation. Previously removed forecast overlays and horizon
tables remain dependent on validated estimates.

### 2026-10-06: National housing-per-resident reference

The opening dashboard chart compares actual housing stock with state
population multiplied by the national housing-per-resident rate, 2020–2025.
Both series use Census Vintage 2025 July 1 estimates. All 50 states and DC
are covered; Puerto Rico is excluded consistently from both totals. The
latest difference is reported in units and percent of the reference stock.
Pennsylvania in 2025: 5,882,221 actual units versus 5,664,976 reference units,
a difference of 217,245 units (3.8 percent above the reference).

This is a descriptive ratio calculation, not a regression, causal effect,
or housing-need target. Resident population includes group quarters; stock
includes vacant and seasonal housing. The chart explicitly labels its
nonzero vertical-axis minimum. Earlier history remains in the historical
CSV and annual-change slide. No older population vintage is spliced in.

Data Availability addition (public): source filename and stored raw file
`NST-EST2025-ALLDATA.csv` in `data/raw/`, Census Population Estimates Program,
accessed 2026. Source URL:
https://www2.census.gov/programs-surveys/popest/datasets/2020-2025/state/totals/NST-EST2025-ALLDATA.csv
The complete public CSV is cached; the calculation uses SUMLEV, STATE,
and POPESTIMATE2020 through POPESTIMATE2025. Census federal public data are
public domain and may be redistributed; no private or licensed third-party
inputs are included. Metadata records retrieval time, URL, and CSV checksum.

Replication: run `Rscript code/build_population_reference.R` from the repo
root, or run the existing targets workflow. The raw CSV is downloaded once
and cached content is checksum-verified thereafter. The script requires
only base R plus Python if the existing housing raw CSVs are absent.
`code/R/population_reference.R` implements extraction, reconciliation, and
publication. Output is `output/publication/population_reference.csv`, copied
to `code/app/static/data/population_reference.csv`. Existing input files
are unchanged. This adds under 0.2 MB of CSV data and takes seconds when
cached. The reference CSV is downloadable from dashboard Details and data.

Exhibit: national-rate housing comparison, `population_reference.csv`,
produced by `code/build_population_reference.R` (line 9), rendered by
`code/app/src/lib/StockChart.svelte`. The model assumes the national rate
includes the selected state. Demographic adjustment remains future work.

Validation: R reconciliation and invalid-input tests passed, six JavaScript
contract tests and four browser tests passed, Svelte reported zero errors
and warnings, and the static build passed. The targets pipeline reproduced
the three new targets successfully (existing locale/package-version
warnings remain). Desktop and mobile preview screenshots were saved.

### 2026-10-06: Restored opening and closing invitation

Restored "A home that fits your life" and the short everyday-benefits
opening, without fictional characters. Preserved one continuous scrolling
introduction, the neighborhood housing imagery, and the interactive state
charts. Strengthened purple accents while retaining baby blue. Added a
closing page after the final state-impact slide with a national outlook,
illustrative homes, and a state map/dropdown leading back to exploration.
The closing copy keeps the pending-estimates qualification visible.

Title correction: the owner clarified that "A home that fits your life"
was not the requested earlier title. Restored the immediately preceding
heading temporarily while the intended wording is identified. Stronger
purple accents and the closing exploration page are complete. Five browser
tests, Svelte checks, and the static build passed for the layout changes.

### 2026-10-06: Warmer opening photograph

Replaced the opening streetscape with Gustavo Fring's licensed Pexels
photo of a smiling family outside apartment buildings (photo 4127436).
Source and license: https://www.pexels.com/photo/4127436/ and
https://www.pexels.com/license/, accessed October 6, 2026. The photo is
stored as code/app/static/images/family-walking.jpg and credited in
photo_credits.csv. Pexels permits website use; the image retains Pexels
terms, is excluded from the MIT code license, and implies no endorsement.
Visually inspected the downloaded image. Original title remains unresolved;
the saved Git versions and retained homepage preview contain later titles.

### 2026-10-06: Selected opening title

Set the homepage heading and browser title to the owner's chosen wording,
"More homes. More possibilities." Verified both occurrences in source.
The rejected opening photograph still needs a replacement selection.

### 2026-10-06: Warm-white palette previews

Changed the page background from lavender to warm white, as selected by
the owner. Added a compact Try colors control with purple/baby-blue,
navy/teal, and plum/sage accent choices. Purple/baby-blue is the default.
The selection persists locally across pages. Shared color variables update
charts and illustrations together. This control is for design comparison.

### 2026-10-06: Friendlier heading typography

Applied Trebuchet MS to the title, headings, and wordmark for a rounder,
more personable appearance. Kept body copy and chart labels in the existing
readable sans serif. Verified Trebuchet is installed locally; fallback
fonts are specified and no external font request or dependency is added.

### 2026-10-06: Commit preparation

Reviewed the accumulated storytelling, palette, state-navigation, and
national-rate comparison changes for the requested commit and push.
Verified the GitHub repository remains private and main has no remote
divergence. Scanned proposed text files for credential patterns (none
found). Offline R tests passed, with existing locale warnings. Made SVG
exports resolve palette colors so downloaded charts remain self-contained.
The opening photo remains provisional because the owner rejected its
building setting; no replacement has been selected. Policy estimates remain
unvalidated. All previews remain local.
Final pre-commit checks: Svelte reported zero errors or warnings, all six
JavaScript data tests and five browser tests passed, and the production
build passed. Git whitespace check passed with Windows CRLF recognized.
Raw Census bytes and their recorded checksums were preserved.
