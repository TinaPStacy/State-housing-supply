# State Housing Supply

The approved replacement shortage method uses cost-adjusted household
formation, with comparable-population headship as sensitivity analysis.
See [the specification and implementation status](output/shortage_2000_method.md).
Research functions are available, but microdata acquisition, cost and vacancy
targets, empirical estimation and validation remain pending. Website numbers
still use the historical benchmark and have not been replaced.

## Overview

The website makes one argument in five steps: the US is short of homes;
the shortage raises costs; selected reforms can allow more homes (illustrated with research
results and aerial images of six neighborhoods, grouped by reform); those
results can be scaled to each state; and combining reforms shows how much
of a state's shortfall they could close. See
[aerial case-study methods](output/satellite_case_studies.md).

Eligibility work: [exposure measurement design](output/exposure_measures.md)
and `code/build_exposure_context.R` establish the next data workflow.
Legal eligibility counts remain pending; ACS housing form is context only.

The proposed [benchmark policy definitions](output/benchmark_policy_definitions.md)
separate handbook requirements from design choices for missing middle,
transit density, and parking. These are discussion drafts, not calibrated
policy estimates.

Challenge references: [Official Rules](challenge_official_rules.md),
[Participant Handbook](challenge_participant_handbook.md), and
[revised submission plan](output/submission_plan.md). The references are
user-supplied October 25 copies; the Official Rules prevail.

A reproducible state housing research tool built with R and SvelteKit.
The local website shows Census housing history for all 50 states and DC,
plus evidence for missing middle, transit density, and parking reforms.
The scrolling introduction leads to state history, provisional historical
shortfall benchmarks, reform evidence, and exploratory simulations.
Repository visibility was verified as public on December 5, 2026.

A [literature review](data/literature/README.md) now contains 28 studies and
41 evidence records for the Pennsylvania scenarios. The structured JSON
separates causal, modeled and descriptive results and identifies outstanding
calibration needs. Four studies have limited-text coverage; no parameters
were selected. See the [findings](output/literature/review.md).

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

Aerial imagery (access year 2026), used for the homepage case studies:

| Source | Exact source | Local files | License |
|---|---|---|---|
| USDA National Agriculture Imagery Program (NAIP), via Microsoft Planetary Computer STAC (`naip` collection) | Item IDs and image URLs in `data/raw/satellite/frames.metadata.csv` | `code/app/static/images/satellite/{houston_shady_acres,seattle_ballard,new_york_far_rockaway,buffalo_larkinville,philadelphia_northern_liberties}_*.webp` | Public domain (US government work) |
| Toitū Te Whenua LINZ aerial imagery, AWS Open Data bucket `nz-imagery` (Auckland 2015–16 and 2024 surveys, 0.075 m) | Tile IDs and URLs in `data/raw/satellite/frames.metadata.csv` | `code/app/static/images/satellite/auckland_mt_roskill_*.webp` | CC BY 4.0, credit "Toitū Te Whenua LINZ" |

Search endpoints: https://planetarycomputer.microsoft.com/api/stac/v1/search
and https://nz-imagery.s3.ap-southeast-2.amazonaws.com/catalog.json. Bands
used: red, green and blue. Both sources were accessed without keys through
public APIs. NAIP is a US federal work and may be redistributed; LINZ
imagery may be redistributed under CC BY 4.0 with attribution, which the
site displays on each frame. Published frames are cropped (2 km by
1.5 km), resampled and contrast-stretched derivatives. Raw GeoTIFF crops
are written to `data/raw/satellite/<site>/` and ignored by Git because they
are large and fully reproducible.

`data/cleaned/acs1_history.csv` assembles the state histories.
`data/evidence_inventory.csv` is an original screening inventory with links
to public research, not redistributed paper text or calibrated estimates.
Tina's Land-Use Reforms and Housing Costs paper is excluded.

`data/literature/evidence_review.json` contains original research summaries
and selected numerical findings. The requested JSON is the authoritative
nested record; companion CSVs retain the project's tabular-storage convention.
`source_catalog.csv` identifies every publication DOI, source URL and version;
`crossref_metadata.csv` archives public Crossref API bibliographic metadata;
`retrieval_manifest.csv` records access timestamps, failed downloads and hashes.
All access occurred in 2026. Eighteen public PDFs are local reading copies,
ignored by Git; their redistribution rights are not certified. Article-specific
license metadata does not relicense the papers under MIT. The review includes
no restricted microdata. Details and reproduction steps are in the linked
literature README.

No private or restricted datasets are included. HUD–USPS data remain a
potential validation source, pending reproducible acquisition and sharing
rights. Census housing units are the agreed fallback, and are not labeled
as postal addresses. Never splice the two measures into an unlabeled series.

## Instructions for Replicators

1. Install R 4.6.0, Node 24, and Python 3 (python3 or python on PATH).
2. From the root, run `Rscript code/bootstrap.R` to restore R dependencies.
3. Run `Rscript code/main.R`. The targets pipeline retrieves missing Census
   tables, verifies cached source checksums, prepares the segmented series,
   evaluates research models, and publishes history, contextual benchmarks,
   and separately labeled exploratory simulations.
   The cached public data support reruns without a key or network access.
4. Run `Rscript code/tests/run_offline.R` for all analytical tests without
   retrieval or Python. Tests use the checked-in source CSVs.
5. In code/app, run `npm ci`, `npm run check`, `npm test`, and
   `npm run build`. Start the local preview with `npm run dev`.
6. Install Chromium once (`npx playwright install chromium`) and run
   `npm run test:e2e` from code/app for browser tests.
7. Optional: rebuild the aerial frames with
   `Rscript code/build_satellite_frames.R` (network required, about 15
   minutes; append site IDs to rebuild only those sites).
8. Optional research: run `Rscript code/run_estimation.R`, then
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
| Aerial case-study frames | code/app/static/images/satellite/*.webp | code/R/satellite.R (line 218), via code/build_satellite_frames.R | Homepage section 04 |
| Aerial frame provenance | data/raw/satellite/frames.metadata.csv | code/build_satellite_frames.R (line 56) | Item IDs, dates, checksums |
| Aerial site and story tables | output/publication/satellite_sites.csv, satellite_story.csv | code/build_satellite_frames.R (line 60) | Copied from data/ |
| Combined-reform simulator | Website chart; CSV download | code/app/src/lib/simulation.ts (line 48) | Assumption-driven |

The chart shows annual stock changes, omitting the 2020 boundary. It exports
an SVG with title, source, and legend. Forecast and policy-summary CSVs
contain only headers because no estimate has passed release validation.

## Requirements

| Requirement | Tested configuration |
| --- | --- |
| OS | Windows; other operating systems not verified |
| R | 4.6.0; dependency versions in renv.lock |
| JavaScript | Node 24.18.0, npm 11.16.0; package-lock.json pins dependencies |
| Core packages | targets, jsonlite, quadprog, renv, terra, magick, curl; Svelte 5, SvelteKit 2, D3 |
| Memory | Peak usage not measured; no large geographic analysis yet |
| Runtime | Initial data/pipeline run about 13 seconds after installation; network-dependent |
| Storage | Raw tables are under 1 MB; aerial web frames 2 MB; ignored raw aerial crops about 28 MB; dependencies and browser need additional space |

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
- `code/R/satellite.R` searches NAIP and LINZ imagery, reads only the
  pixels in each frame, aligns years, and writes WebP frames.
- `code/build_satellite_frames.R` builds all aerial frames and provenance.
- `code/app` contains SvelteKit pages, charts, data validation, and tests.
  `SatelliteScroller.svelte` is the aerial scroller; `Simulation.svelte`
  and `simulation.ts` combine reforms with an overlap assumption.
- `code/create_manifest.R` writes source and R dependency inventories.
- `code/literature/` retrieves public publication metadata and reading copies,
  prepares provenance, exports evidence CSVs in R, and validates the review.

## Folder Structure

```text
State-housing-supply/
|-- data/
|   |-- raw/                 # Public API response CSVs
|   |   `-- satellite/       # Aerial frame provenance (crops ignored)
|   |-- cleaned/             # Prepared annual series
|   |-- literature/          # Evidence JSON, CSVs and ignored reading copies
|   |-- evidence_inventory.csv
|   |-- satellite_sites.csv  # Aerial case-study sites
|   |-- satellite_story.csv  # Aerial case-study text
|   `-- source_manifest.csv
|-- code/
|   |-- R/                   # Analysis functions
|   |-- app/                 # SvelteKit frontend and browser tests
|   |-- tests/               # R model tests
|   |-- literature/          # Literature acquisition, export and validation
|   |-- bootstrap.R
|   `-- main.R
|-- output/
|   |-- publication/         # Website-ready CSVs
|   |-- previews/            # Rendered screenshots
|   |-- literature/          # Findings and calibration assessment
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

Repository: https://github.com/TinaPStacy/State-housing-supply

On December 5, 2026, Tina made the repository public, verified through the
connected GitHub account, and authorized a GitHub Pages research preview.
Local and remote main both resolve to f6ee1223 before the website update.
Command-line Git access now works, with push permission but no administration
permission. Tina enabled Pages with GitHub Actions as the publishing source.

Code uses MIT, permitted by the challenge rules checked October 4, 2026.
Source datasets and dependencies retain their own terms. Public repository
conversion and a research-preview deployment were authorized December 5.
The preview retains provisional estimates and is not an empirical release.
The hosted preview is live at
https://tinapstacy.github.io/State-housing-supply/.

### GitHub Pages preview

The manually triggered workflow `.github/workflows/pages.yml` checks and
builds the app, then uploads only `code/app/build` for Pages. It does not
publish on every push. It uses GitHub's
[custom workflow setup](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages).
In repository Settings, Pages, select GitHub Actions as the source. Run
"Website preview on GitHub Pages" from Actions when ready to publish.
The expected default address is
https://tinapstacy.github.io/State-housing-supply/.

To reproduce the hosted build in PowerShell from `code/app`:

```powershell
$env:BASE_PATH = '/State-housing-supply'
npm run build
npm run preview -- --port 5175
```

In another terminal, run the hosted-path browser check:

```powershell
node scripts/check-pages-preview.mjs http://127.0.0.1:5175/State-housing-supply/
```

It uses Playwright Chromium by default. Set `BROWSER_CHANNEL=msedge` to use
installed Edge. It checks direct routes, data and script requests, internal
navigation, palette persistence, chart color and browser errors.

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
claim is made. As of December 21, 2026, the repository is public and
GitHub reports successful CodeQL and Pages workflows for commit `99c6341`.
Offline tests passed for `4f7a26f`. R is outside the configured CodeQL
language coverage. The official GitHub SPDX SBOM was exported December
21 and is in `submission/`, along with R and workflow license inventories.
Owner verification of security settings and unresolved alerts remains pending. The npm SBOM supplements, but does not replace,
the official export. The analytical pipeline uses R; the static website
does not. Organizer clarification is needed for copyleft dependencies.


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

### 2026-10-06: Revised selected title

Updated the homepage heading and browser title to "Building a future with
more homes," following the owner's latest selection. Introductory copy
is unchanged. Verified both title occurrences in the page source.

### 2026-10-06: Published research examples in the introduction

Added concise linked examples to the three reform sections: Auckland's
approximately 21,800 additional permitted homes (JUE, 2023), São Paulo's
modeled 1.6% housing-stock gain (AEJ: Economic Policy, 2026), and Buffalo's
53% fewer parking spaces relative to former requirements (JAPA, 2021).
Labels distinguish broader reform packages, permits versus completions,
modeled versus observed effects, and parking versus housing outcomes.
Source versions, locators, denominators, and limitations are recorded in
output/intro_research_examples.md. These are illustrative evidence, not
state calibration coefficients or a comprehensive literature review.
Validation: Svelte checks returned zero errors and warnings; the production
build passed. A mobile layout check found no horizontal overflow. Screenshot
capture was unavailable.

### 2026-10-06: State sidebar, peer comparisons, and clearer copy

Moved the state dropdown and always-visible map into a sidebar. Replaced
numbered navigation with four questions and removed Back/Next buttons.
Shortened the stock-chart legend and national-rate explanation. The final
slide retains the link to the closing story.

Growth comparisons now show four peers selected using standardized log
population, log income per capita, and a Census-region mismatch penalty.
Housing outcomes do not enter selection. Pennsylvania peers are Illinois,
New York, Ohio, and Michigan. These are descriptive peers, not causal
controls. See output/peer_state_methods.md for the formula and limitations.

Data Availability addition: public 2019 ACS one-year API data, variables
NAME, B19301_001E, state, accessed 2026. Raw file:
data/raw/acs2019_state_income.csv (API response has no original filename).
Source: https://api.census.gov/data/2019/acs/acs1?get=NAME,B19301_001E&for=state:*
Public federal Census data, legitimately accessed and redistributable.
Metadata CSV records retrieval date and checksum. Reuses documented
Vintage 2025 population and region. Run Rscript code/build_peer_states.R
from the root, or targets::tar_make(); uses existing R/jsonlite dependencies.
An uncached download uses the locally configured Census key. Cached CSVs
support offline reproduction. Outputs are output/publication/peer_states.csv
and code/app/static/data/peer_states.csv. The growth exhibit is rendered by
code/app/src/lib/GrowthChart.svelte from these matches and history.csv.

Simplified Auckland and Sao Paulo intro text while retaining permitted-home
and economic-model wording. Replaced Buffalo's parking-space example with
Manville (2013), documenting thousands of homes from Los Angeles adaptive
reuse under a reform package including parking relief. Qualifications remain
in output/intro_research_examples.md; these examples are not calibration.

Validation: cached R peer reproduction passed (existing Windows locale
warnings only). Svelte checks returned zero errors and warnings. All seven
data tests and five browser tests passed, including peer labels, state
switching, question navigation, keyboard use, and mobile overflow checks.
Publication validation, production build, and Git whitespace check passed.

### 2026-10-06: Single-row chart legend

Placed both stock-chart legend entries on one horizontal row, with their
line samples beside the labels. Verified matching vertical coordinates and
sufficient separation within the SVG viewBox. Mobile keeps the existing
scrollable chart sizing; chart exports use the same layout.

### 2026-10-06: Scrolling story, context, and exploratory simulations

Reworked the introduction around why housing matters, evidence of a national
shortfall, three policy mechanisms with published examples, delivery delays,
and what users can do in the tool. The national figure is Freddie Mac's
3.7 million estimate for Q3 2024, not a current Census count. The dashboard
now scrolls through four questions with sticky desktop state controls and
jump links. Each question retains its own data section. State changes update
all charts. Added a one-row legend and a 90th-percentile homes-per-resident
reference (equal weights across 50 states, excluding DC), generated in R.
Neither comparison line estimates missing homes.

Added reproducible ACS 2024 renter cost-burden context for all states and DC.
Data Availability: public Census ACS one-year API, table B25070, variables
001E, 007E-011E, NAME and state, accessed 2026. API response has no source
filename; local file data/raw/acs2024_state_rent_burden.csv. Metadata records
URL, retrieval date, and checksum. Public federal data were legitimately
accessed and may be redistributed. Denominator excludes ratios not computed.
Source: https://api.census.gov/data/2024/acs/acs1/groups/B25070.html
Run Rscript code/build_housing_pressure.R from the root; existing R/jsonlite
requirements apply. The first download uses the ignored Census credential;
cached reproduction is offline. Output: output/publication/housing_pressure.csv.

Implemented a separate what-if simulator for three research reference cases,
with a trend comparator, year slider, additional-net-homes counter, horizon
table, and CSV download. Users must choose an assumed comparable-area share;
missing assumptions do not silently become zero. Transfer strength, delay,
completion, demolition, and displacement are explicit. R precomputes baseline
and normalized response paths, while the browser scales those paths using
chosen inputs. No causal estimation runs in the browser. These are conditional
illustrations, not calibrated state forecasts. No policy effects are combined.
Source-specific quantities and limitations remain visible in the methods.

Reproduce: Rscript code/build_exploratory_simulation.R. Inputs are published
housing history and data/simulation_references.csv. Outputs are in
output/exploratory/ (sandbox_baseline.csv and sandbox_responses.csv), with
copies for the preview app. This adds no R/JavaScript dependency. The targets
pipeline includes these stages. Empirical publication tables remain separate
and the empirical release gate remains closed. Model version: sandbox_0.1.
See output/exploratory/README.md for full assumptions and source references.

Exhibits: stock comparison from code/app/src/lib/StockChart.svelte; reform
illustration and horizon table from code/app/src/lib/Simulation.svelte.
Both are rendered in the local dashboard; downloadable simulation CSVs record
assumptions, source and exploratory status. code/tests/run_offline.R includes
new simulation and shortage-accounting checks.

### 2026-10-06: Freddie Mac state-shortage investigation

Reviewed Freddie Mac's 2024 national and 2020 state methods. Documented
household-formation counterfactuals, vacancy benchmarks, survey reconciliation,
and commercial-data constraints in output/state_shortage_methodology.md.
Added a tested accounting function in code/R/state_shortage.R. Target
households and state vacancy benchmarks are not yet estimated. A validated
state headline cannot yet be populated. Homes-per-resident comparisons are
not relabeled as shortage counts. The proposed headline uses a rounded count,
reference year, and sensitivity range once the public-data adaptation is
estimated and validated.

Validation: R offline checks passed, including permit delivery, zero exposure,
full displacement, missing inputs, and shortage accounting. The cached targets
pipeline reproduced eight updated targets (five unchanged), with existing
Windows locale and package-build-version warnings. Ten JavaScript data/model
tests and seven browser tests passed. Browser coverage includes scrolling,
state preservation, keyboard/mobile use, simulation controls, URL restoration,
and CSV download. Desktop and mobile screenshots were reviewed; mobile page
width stayed at 390px. Small-screen simulation charts now scroll horizontally
for legibility. The initial-load closing-page state reset was fixed.
Final Svelte checks returned zero errors/warnings and the production build
passed. The first dashboard section now reserves the requested shortage
headline, explicitly displaying not yet estimated until state demand and
vacancy inputs are validated.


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


### 2026-10-07 task history: annual state shortfall estimates

Implemented reproducible Census API extraction, 714 state-year estimates,
a selected-state headline, annual line chart with vacancy sensitivity,
accessible table, CSV download, and methodology. Retained the per-resident
comparison chart in Details. Added the calculation to the targets workflow.
Validated offline reproduction from cached inputs, all nine R test scripts,
11 JavaScript tests, Svelte checks (zero errors/warnings), production build,
and a browser test covering state changes, downloadable data, and mobile
visibility. Inspected the desktop chart screenshot. The first browser test
hit a stale development-server 500; restarting the local preview resolved it.
Remaining limitations: historical benchmark rather than cost-adjusted need;
no survey confidence intervals, no 2020 value, and no validated empirical
policy release. Repository remains private and preview local.


### 2026-10-25: Requirements, scope, and code review

Reviewed requirements, active pipeline, analytical functions, app contracts,
and repository status. See [the review](output/project_review_2026-10-25.md).
The prototype is not submission-ready: validated baseline and three state
reform scenarios remain pending. Freeze expansion of contextual analyses
until the Pennsylvania five-year comparisons are defensible.

Validation: all nine R test scripts and 11 JavaScript tests passed.
Svelte checks, build, and browser tests then failed on missing installed
dependency files. A clean build is not confirmed. Pipeline inspection marked
two shortage targets outdated. No full rerun, new data pull, or remote CI
verification was performed. Code review identified incomplete dependency
tracking and unchecked shortage dictionaries. Official rules could not be
retrieved during that review; the subsequent user-supplied copies are linked
above and inform the revised plan.

### 2026-10-25: Saved challenge references and revised submission plan

Saved the supplied Official Rules and Participant Handbook as root Markdown
references, with source notes and date. Reviewed baseline, benchmark scenario,
licensing, security and deliverable requirements. Updated the specification
and added output/submission_plan.md with a five-year Pennsylvania focus and
December 16 deadline. Original causal estimation and parcel mapping are not
mandatory. Registration confirmation and the R dependency-license question
remain open. No code, data, publication settings or submission were changed.

Validation: checked the saved rules against the attachment after removing
Markdown heading prefixes; checked handbook section and scenario coverage,
document links, and planning-document whitespace. No analytical rerun was
needed for documentation changes. Live organizer amendments remain unverified.

### 2026-10-25: Defined the three benchmark policy proposals

Added output/benchmark_policy_definitions.md, separating handbook requirements
from proposed entitlements, eligibility, baseline conditions, timing and
remaining inputs. Proposed six-unit missing middle, rail-oriented density,
and removal of residential parking minimums. Voluntary parking remains an
explicit assumption. Literature-to-parameter work is being handled separately;
no effect sizes or new datasets were introduced. Transit parameters and the
2027 start are proposals for discussion, not settled requirements.

Validation: checked definitions against the saved handbook and reviewed
baseline overlap, project-versus-stock denominators, replacement accounting,
and five-year timing. Consulted official USDOT/BTS sources for transit
proximity and candidate station data. No analytical code changed or tests
were rerun. Current Pennsylvania zoning and exposure remain to be established.

### 2026-10-25: Eligibility and exposure measurement workflow

Added output/exposure_measures.md, a header-only regulatory coverage CSV,
and code/build_exposure_context.R. The workflow separates geographic reach,
legal exposure, development opportunity and behavioral response. It defines
parcel-based missing-middle exposure, unique transit-area legal capacity,
and development-weighted parking exposure. Literature parameter work remains
separate. No eligibility share was invented or published to the app.

Data Availability (planned acquisition): public Census ACS 2024 five-year
B25024 API, estimates 001E-011E and margins of error 001M-003M, Pennsylvania
state/counties/county subdivisions. Source responses have no upstream filename.
Expected local raw names are data/raw/exposure/acs2024_5yr_pa_{state,county,
municipality}_B25024.csv with matching metadata CSVs; expected cleaned output
is data/cleaned/pa_exposure_housing_context.csv. Source documentation:
https://api.census.gov/data/2024/acs/acs5/groups/B25024.html. Census federal
statistical data reuse follows the existing Census rights statement. No data
were acquired in this task, so no access date or completed extraction is
certified. Uses existing R/jsonlite dependencies and the optional local key.
Run Rscript code/build_exposure_context.R from the root; not yet in targets.

Validation: R parsing passed. Live API retrieval failed in this environment
before any data were acquired (connection initialization failure). Geographic
coverage, count checks and full execution remain unverified. Existing outputs
were not rebuilt. The regulatory ledger contains no reviewed jurisdictions.

### 2026-10-25: Literature review for evidence-to-parameter mapping

Added `data/literature/` with a structured JSON review of 27 studies and
40 evidence records, companion CSV tables, Crossref API metadata, source
catalog, search log and retrieval manifest. Reviewed methods, results and
limitations for 20 studies and relevant sections of three reviews. Two studies
have abstract-only coverage and two have partial-text coverage. Saved 18
public PDF reading copies locally (58.3 MB including extracted text), ignored
by Git. Included 25 journal articles, one economics handbook chapter and one
separately identified Urban Institute report. Excluded the project owner's
specified paper and flagged working papers outside the published core.

Mapped evidence to nine parameter requirements, distinguished causal,
modeled and descriptive findings, retained nulls, and recorded version,
uncertainty and transfer limits. Verified that the Auckland 21,808-permit
aggregate covers 2016–2021 and Sao Paulo's final stock simulation covers ten
years. Added the findings and calibration assessment in output/literature/.
No existing simulation coefficients or application outputs were changed.

Validation: R CSV export and offline Python checks passed for identifiers,
publication dates, source/parameter joins, numerical fields, CSV agreement,
missing values and 18 cached PDF checksums. All model-selection flags remain
false. Acquisition failures remain recorded; final-version reconciliation,
four limited-text reviews, local Pennsylvania inputs and independent
extraction review remain unresolved. R completed with locale startup warnings.
No full analytical or website rerun was needed for this separate review.

### 2026-11-07: Aerial case studies and a clearer, single-message site

Added a scrolling aerial before-and-after section to the homepage, modeled
on the World Bank SDG Atlas time-lapses. Four neighborhoods, three frames
each: Auckland Mt Roskill (2015, 2017, 2024), Philadelphia Fishtown (2010,
2017, 2022), Houston Spring Branch (2012, 2016, 2022) and Los Angeles
Koreatown (2016, 2018, 2022). Imagery is public and keyless (NAIP via
Planetary Computer; LINZ via AWS Open Data). Sites were chosen from 18
screened candidates by visible new housing; the text says they are
illustrative. Portland was dropped for lack of pre-reform imagery. Added
Gray and Millsap (2020) to the literature review at abstract level for
Houston (28 studies, 41 records).

Reorganized the site around one message: there is a shortage, it raises
costs, proven reforms add homes, and here is what they could do in your
state. The homepage now has five short steps; text was cut and simplified.
The dashboard has two questions (shortfall; what reforms could add), with
growth, peer and per-resident charts moved into Details. The simulator now
combines reforms: effects are added, with every reform after the largest
discounted by an overlap assumption (default 50%). It shows extra homes as
stacked bars against the estimated shortfall and states a one-sentence
takeaway. The 25% comparable-area share is now a default rather than a
required first choice. The closing page was removed.

Validation: offline R tests (including new aerial tests), the literature
review validator, svelte-check, 13 Node tests (new combined-reform and
aerial-data tests) and the production build with data validation passed.
Pages were checked in a browser at desktop and phone widths. Playwright
Chromium was then installed and all 7 browser tests pass. Frames were
widened to 2.4 km by 1.8 km (about 4.3 km², 2 m pixels) at the owner's
request; aerial assets total 4.2 MB. Unresolved: the overlap discount and the comparison of
simulated homes with the shortfall (different methods) are assumptions
needing review; Kāinga Ora public building is visible in the Auckland
frames (disclosed); the parking example on the homepage (Los Angeles) differs
from the simulator's parking reference (Hägersten, Sweden).

### 2026-11-07: Aerial sites chosen from a candidate gallery, grouped by reform

Screened 32 candidate neighborhoods in seven cities at 2 km by 1.5 km and
shared a private swipe-to-compare review gallery (scratch output, not in
the repository). At the owner's direction the homepage now shows six
sites grouped by the homepage's reforms: more homes per lot (Houston
Shady Acres, Seattle Ballard, Auckland Mt Roskill), homes near transit
(New York Far Rockaway), parking reform (Buffalo Larkinville) and
rewriting the whole code (Philadelphia Northern Liberties). Each site has
two frames and two cards. Replaced the city tabs with one continuous
scroll and a pinned chapter bar for jumping between reforms and places.
Added `reform_group` to `data/satellite_sites.csv`. Checks now require
two years per site with at least one after the reform, because Houston
(1998) and Seattle (1994) reformed before the imagery begins; the text
says so.

Validation: offline satellite R tests, 13 Node tests, svelte-check, the
production build and all 7 Playwright browser tests passed; the section
was checked in the browser. Unresolved: 13 frames from earlier choices
remain in `code/app/static/images/satellite/` because an automated safety
check blocked their deletion; remove the files not named in
`data/satellite_story.csv`. Older raw crops also remain in the
ignored `data/raw/satellite/` folder.

### 2026-12-05: Local website preview

Started the existing SvelteKit website locally at http://127.0.0.1:5174/
and opened the preview in Codex. Port 5173 was already occupied. No website
source, data, or model parameters were changed; no public deployment occurred.

Validation: homepage returned HTTP 200 after restarting the preview outside
the sandbox network. Browser opening was queued by Codex.


### 2026-12-05: Fixed reform chart scale and pastel colors

The state reform chart now fixes its y-axis maximum at the estimated state
shortfall as coverage and other assumptions change. The exact maximum is
always labeled. States without a positive shortfall use a fixed maximum
response envelope. Bars exceeding the scale are capped with an explanatory
note; numerical totals remain available. Reform colors are purple, light
pink and baby blue, shared by the chart, legend and policy selector.

Validation: Svelte checks passed with zero errors or warnings; all 13
JavaScript tests passed. A new browser regression passed in installed Edge,
checking unchanged axis labels at 10%, 50% and zero coverage while totals
change. Visually reviewed output/previews/fixed-state-axis.png. Playwright's
bundled Chromium was unavailable, so Edge was used for browser verification.


### 2026-12-05: Interpolated display year and working palette controls

Added a display-only 2020 shortfall and sensitivity bounds, calculated as
the midpoint of 2019 and 2021. A hollow marker, dashed bridge and table label
identify interpolation. Source CSVs and analytical estimates are unchanged.
Updated the methods explanation. Connected reform fills and swatches to
palette variables, retaining purple, light pink and baby blue as default.
Disabled palette buttons until hydration and preference restoration finish,
preventing early clicks from being lost.

Validation: 14 JavaScript tests passed, including all-state interpolation,
source immutability and missing-endpoint checks. Browser checks passed in
Edge for the labeled 2020 point and palette changes persisting after reload.

### 2026-12-05: Clarified the 2000 shortfall benchmark

Inspected code/R/annual_shortage.R. Using 2000's own headship and vacancy
rates mechanically yields a zero central gap in that base year; this does
not establish adequate housing. Discussed alternative cost-adjusted household
formation, demographic reference-group, needs-accounting and structural
price/supply approaches. No replacement benchmark or numerical correction was
selected. Historical unmet affordability and aggregate unit scarcity remain
distinct concepts. Sources reviewed: Freddie Mac Housing Supply: Still
Undersupplied by Millions of Units (https://www.freddiemac.com/research/insight/housing-supply-still-undersupplied),
HUD CHAS 2000 examples (https://www.huduser.gov/portal/datasets/cp/chas/InterestingTables.pdf),
and Corinth-Dante's 2022 working paper (https://docs.iza.org/dp15447.pdf).


### 2026-12-05: Approved shortage method and research implementation

Recorded cost-adjusted household formation as primary and comparable-population
headship as sensitivity in output/shortage_2000_method.md. Added base-R
research functions for conditional headship fitting, cost counterfactuals,
reference-cell standardization and seasonal-aware housing accounting. Added
synthetic tests to the offline suite; the focused test passed. R emitted
locale startup warnings. No empirical estimates or website data were changed.

2000 microdata acquisition and harmonization, cost and vacancy targets,
survey-design inference and empirical validation remain pending. Clarified
that the saved Official Rules require automated authoritative acquisition
(section 7(b)(iv)), not API-only retrieval. A scripted Census file download
can meet that acquisition requirement; API-only is a stricter repository
instruction. The user subsequently approved official Census downloads;
acquisition remains pending.

### 2026-12-05: Palette coverage and hosted preview preparation

Connected remaining stock-comparison and neighborhood colors, page accents,
hover states and notices to palette variables. Added color chips and a
selection status. All three options now update the same visual system.
Clarified the causal-evidence rationale and weaker standalone housing-supply
evidence for parking reform. Retained the populated evidence page under the
clearer Research label. Added Stacy family credits for Tina, Brian, Tuli and
Caleb.

Added environment-configured deployment paths, a manual GitHub Pages
workflow and a reusable production-site browser check. Validation: Svelte
check found zero errors or warnings; 14 JavaScript tests passed; Edge
verified all palettes, chart lines, accents and persistence. The production
build and four-route check passed under /State-housing-supply/, with no
local failed responses or browser errors. Public visibility and Pages
activation require owner sign-in; they have not yet been changed.

### 2026-12-05: Uploaded the tested preview setup

Pushed commit 059feb0 to origin/main without replacing remote history.
The commit includes the palette fixes, methods and credits, shortage research
functions and the manual Pages workflow. The focused base-R headship checks
also passed, with locale startup warnings. Owner sign-in remains necessary
for public visibility and Pages activation. No hosted site is live yet.

### 2026-12-05: Published and checked GitHub Pages

Tina made the repository public and enabled GitHub Actions for Pages.
Dispatched the manual workflow on commit 00702d7. Both build and deployment
passed in [run 47534422252](https://github.com/TinaPStacy/State-housing-supply/actions/runs/47534422252).
The [hosted research preview](https://tinapstacy.github.io/State-housing-supply/)
is live. Ran the production browser check against the live URL in Edge:
all four routes, internal navigation, local asset and data responses,
state charts, saved palette selection and chart color passed, with no
browser errors. The website continues to label provisional shortfalls and
exploratory reform illustrations; the replacement 2000 estimate is pending.

### 2026-12-05: Background and font previews

Expanded the appearance menu with independent background choices (warm white,
white, soft lavender, light pink and baby blue) and font choices (current
style, Arial/Helvetica, Georgia and Comic Sans). Choices persist locally
across visits and work with each graph palette. The header follows the page
background. Fonts use system families with fallbacks and require no external
font service; availability varies by device.

Validation: Svelte check passed with zero errors or warnings, and the static
build passed under the GitHub Pages subpath. Verified all four font choices
in the browser and visually reviewed Comic Sans on light pink and the soft
lavender background. Updated an existing palette-test locator to account for
the additional selection-status messages.
The production route and saved-palette browser check also passed after
restarting the local production preview for the new build.

### 2026-12-05: Selected the default visual style

Selected soft lavender with Comic Sans as requested. Retained the purple,
light pink and baby blue graph palette, with deep purple for page accents
and dark text for readability. Other appearance choices remain available;
saved visitor preferences can override these defaults. The shortage chart
labels now follow the selected font. System-font availability still varies
by device.
Validation: Svelte check passed with zero errors or warnings. Applied the
combination in the local browser and confirmed purple palette, lavender
background (rgb 243, 238, 249) and Comic Sans selection.
Published the selected defaults in commit ef8c52d through successful Pages
run 47536389117. The production browser check then passed against the live
site, covering all four routes, assets/data, state charts and saved palette
selection, with no browser errors.

### 2026-12-05: Georgia base font and quieter background options

Changed the default body and heading font to Georgia. Started a new local
font-preference version so an earlier Comic Sans selection does not override
the requested default; subsequent font choices still persist. Added
Parchment (#f7f2e9), Sage mist (#eef4ef) and Cool stone (#f1f2f4) to the
background preview menu. Retained lavender as the default background while
these alternatives are being considered.

Validation: Svelte check passed with zero errors or warnings. In the local
browser, verified Georgia and the computed colors for all three added
backgrounds, then restored soft lavender for the user's preview.

### 2026-12-05: Affordability story and website improvements

The homepage and Research page now explain moving chains, citing Mast
and Bratu, Harjunen, and Saarimaa. Research starts with this story and
then explains why land-use reforms alone are insufficient. A new
Affordability for all page covers public and assisted housing for
households with extremely low incomes (including incomes below 30
percent of AMI), construction and operating costs, insurance,
property-management training, household financial stability, income
inequality and inclusion, financing gaps, ADUs, and providers of
different sizes. New prose uses person-centered language.

The website uses plum and sage, cool stone, and Georgia by default.
Prior preview color/background preferences are superseded once; future
choices persist. All 50 states and DC have labeled hexagon buttons with
keyboard selection. A static train icon replaces the transit line and
dot. Before/after controls remain visible with the aerial images.
Street photographs illustrate completed housing in Auckland, Seattle,
and Buffalo. They do not identify a reform's causal effect. Seattle and
Buffalo photos are outside the featured aerial neighborhoods, and
Auckland's public housing project also reflects public investment.

Data Availability: data/neighborhood_photos.csv records source URLs,
credits, dates, captions and reuse links. Retrieved metadata and checksums
are in data/raw/neighborhood_photos/metadata.csv. Source images are the
Kāinga Ora Nash Street image (credited reproduction under agency terms),
Joe Mabel's Seattle - Lakeview Blvd E - townhouses 01.jpg (CC BY-SA 3.0),
and Andre Carrotflower's The Grid Apartments, Buffalo, New York -
20201211.jpg (CC BY-SA 4.0). Access year is 2026. These reuse terms support
the attributed copies here. LICENSE excludes these images from MIT.
Public web copies are in code/app/static/images/neighborhoods/.

Reproduction: Rscript code/build_neighborhood_photos.R retrieves Commons
metadata through its API and the Auckland image from the agency media
endpoint. This optional builder is outside targets. With a built preview
running, pass its full URL to scripts/check-pages-preview.mjs and
scripts/check-mobile-preview.mjs from code/app. Set BROWSER_CHANNEL to
msedge to use installed Edge. The latter writes screenshots and
output/previews/mobile-check.csv. Browser, R and app dependencies are
otherwise unchanged. Raw photos add about 1 MB; public copies add about
1 MB. Raw photos can be recreated and need not be committed.

Research labels now distinguish observed effects, structural models,
and illustrative photos. Simulation CSVs record start year, selected
horizon and the input model version. These changes do not calibrate new
policy effects or replace the existing shortage method.

Validation: publication data validation, Svelte check (zero errors and
warnings), all 14 app tests, and the Pages-subpath build passed.
Production navigation, assets/data, appearance defaults and persistence,
and all five routes passed. At 360- and 390-pixel widths, all five routes
fit without page overflow; state selection, before/after switching and
all three decoded photos passed. The Research page starts with the
moving-chain heading. Physical iOS/Android testing remains open.

### 2026-12-07: State Housing Navigator website update

Published Equicity branding and the Methods disclosure with separate
2000 and 2024 shortfall estimates and three reform comparisons for
50 states and DC. The production build, browser suite, 360px and 390px
phone checks, and Pages subpath preview passed. Reproduction steps and
limitations are in output/national/README.md.


### 2026-12-07: Restore the reform timeline

Grouped the reform bars by year from 2027 to 2031 and added a table of
the selected results. Kept the fixed state scale and the transit density
control. Made Cool Stone the default background with Equicity accents.
The browser suite checked all five years and the unchanged axis limits.

### 2026-12-07: Label the total housing gap and use soft beige

Labeled the 2024 statewide housing gap at the top of the reform chart.
States with a zero estimate show that value and use a fixed scale so the
bars stay readable. The focused browser tests passed for both cases.
Soft beige replaces Cool Stone and blush as the default background.


### 2026-12-07: Set Warm White as the website background

Warm White is the new default. Older beige, blush, pink, and Cool Stone
settings migrate to Warm White. The production build passed.

### 2026-12-07: Use research bounds for the rail scenario

Rebuilt low and high paths for all states around unchanged central cases.
Rail uses the published coefficient and robust standard error. Missing
middle uses the Auckland completion range and parking varies one cost
assumption. The Methods page distinguishes the three types of range.

Restored the original homepage headline, "America is short of homes.
States can change that." The site header uses State Housing Navigator.

### 2026-12-07: Clarify the reform chart scale

The chart marks the estimated 2024 housing gap with a dotted top line.
When the estimate is zero, the chart labels the scenario scale and
reports the zero gap below it. Browser checks cover both cases.

### 2026-12-07: Account for local gaps in the state shortage estimate

Summed positive local-area gaps for 2000 and 2024, using Census housing
counts, the existing rent model, and state totals as controls. The old
net gap remains available in the data. Moved the estimate table into
Details, context and data. Explained the parking cost calculation in Methods.

### 2026-12-07: Stack the annual reform estimates

The reform chart now shows one stack per year and lists the sum in the
table. The stacks add individual estimates and may double count homes
where reforms overlap. The axis still uses the 2024 gap where positive.

### 2026-12-07: Add ADU and development fee scenarios

Added two scenarios to the annual stack for all states and DC. The ADU
benchmark uses California's observed rate and assumed incremental
take-up. The fee benchmark varies the assumed construction response to
a $25,000 cost reduction. Methods and downloads document the assumptions.

### 2026-12-07: Show all five reforms on the Story page

Added ADU and fee examples to the neighborhood illustration. Street
photos follow their city's aerial views where available. Added a licensed
Oregon cottage photo and Portland's reported development fee savings.

### 2026-12-07: Revise the parking reform model

Modeled lower costs and more homes per site as separate channels. Used
recent ACS multifamily housing shares across states, raised the central
cost per space to $30,000, and preserved the former cost-only low case.
Methods and downloads identify the assumptions and remaining limits.

### 2026-12-07: Simplify the homepage introduction

Removed two navigation links from the opening text. Kept the Freddie
Mac citation, moving-chains section, and affordability page.
Added a plain-text scroll cue at the end of the introduction.

### 2026-12-07: Restore Next navigation on the Story page

Replaced the scroll cue with Next links between the main sections.
Readers can still scroll normally, including through the aerial sequence.

### 2026-12-08: Connect state reform estimates to national affordability

Added a reproducible national comparison to the affordability page and
linked it from the state dashboard. The high-case comparison caps credit
at each state's 2024 gap. Removed the reading-time and preview labels.
Kept Next navigation and added a scroll hint. Clarified how states shape
local rules and coordinate across communities.
Moved street photos to their own gallery. Added USDA aerial views of
North Hollywood and Portland with links to local ADU and fee evidence.
The Portland frames both follow the fee waiver, since the available
imagery starts after it took effect.

### 2026-12-08: Refine the opening sentence on state and local roles

Combined the explanation of local rules, state authority, and building
at scale into one sentence. Checked the homepage copy and staged diff.

### 2026-12-08: Add EquiCity Research credits and contact information

Added a brief footer credit and linked it to the About section on the
Methods page. Both list the founder and the EquiCity Research email.

### 2026-12-08: Add a dedicated EquiCity Research page

Added a firm page with the founder bio, email and featured project.
Linked it from the footer and Methods page. It links to the founder's
public professional profile for the photo.

### 2026-12-08: Link the EquiCity founder bio to LinkedIn

Replaced the Urban Institute profile link with the founder's LinkedIn
profile and checked the link in the page source.
added validation links. Linked the separate EquiCity Research site.

### 2026-12-08: Add the EquiCity Research street photo

Added a web-sized photo supplied by Christina Stacy, with her permission
to publish and an on-page photo credit. Removed metadata from the site copy.
Added the founder's supplied headshot beside her bio.

### 2026-12-08: Make aerial comparisons easier to read

Added optional gold outlines to six aerial case studies. The same selected
site is outlined in both years. North Hollywood and Portland keep unmarked
aerials because the photos do not verify individual ADUs or fee waivers.
Retained the source photos because comparable flight times were not verified.
Svelte checks, 14 app tests, the production build, and the aerial browser
test passed.

### 2026-12-08: Use the cost-adjusted gap on state pages

Removed the historical comparison based on observed 2000 household formation
from the public state pages and Methods. The dashboard shows cost-adjusted
2000 and 2024 estimates, including sensitivity to assumptions and a cheaper
peer comparison. Both reform tools use the 2024 estimate as their benchmark.
The main chart explains that the actual gap is likely to change by 2031.
The historical files remain available for reproducing earlier work.
Svelte checks, 14 app tests, the production build and 10 dashboard browser
tests passed.

### 2026-12-08: Put the state selector on the Navigator homepage

Reworked the opening to lead with the state selector, the two national
statistics, and the Mt Roskill before-and-after aerials. Kept the
educational story below and moved appearance controls into the header.
The mobile browser test checks that the homepage opens the chosen state.

### 2026-12-09: Explain how reform design shapes housing production

Added a story section on ADU rules and clarified how California's observed
production informs the model. Replaced the opening aerial pair with an
estimated gap that updates with the state selector, kept the aerials in the
case-study section, and linked the opening directly to the housing story.

### 2026-12-09: Link EquiCity Research branding

Linked the Navigator's EquiCity Research logos and credits to the live
standalone site. The Navigator title links to its own homepage. The
standalone address is defined once so it can be updated after the custom
domain passes DNS and HTTPS verification.

### 2026-12-09: Compare reform estimates on the Navigator homepage

Replaced the opening housing-gap card with five-year central estimates for
each reform in the selected state. Added a national chart that sums each
reform separately across all 50 states and DC, including the Pennsylvania
benchmark. Both charts draw on the existing dashboard data and show net
additions above baseline. The national counts are not capped by state gaps.
Updated the Navigator's EquiCity Research links after verifying the new
custom domain over HTTPS. Svelte diagnostics, 14 app tests, the production
build, and nine dashboard browser tests passed.

### 2026-12-09: Lead state pages with the reform chart

Moved the stacked annual reform chart to the top of state pages, with
reform checkboxes and the assumptions selector immediately above it.
Replaced the five reform cards with a horizontal central-estimate chart.
Moved the 2024 gap summary lower and kept the estimates table and source
links in the collapsed details. Existing shared slide links retain their
destinations.

### 2026-12-09: Put national reform estimates in the homepage opening

Moved the national chart beside the state picker and rounded its labels
to the nearest thousand. Each bar shows the central five-year estimate
for one reform across all 50 states and DC. State estimates remain on
the dashboard. The moving-chain section now follows the opening.

### 2026-12-11: Restore the six-page housing story

Split the Navigator story into six navigable pages with Back and Next
links. The opening uses the family photograph and national shortfall;
the later pages retain the moving-chain explanation, reform illustrations,
aerial comparisons and street-level photographs. The final chapter uses
an enlarged hexagonal state map and an alternative keyboard-native state
selector; individual state pages retain the dropdown and remove the map.
Locked the EquiCity palette, warm white background and Georgia font.
Added explicit controls to select the reform illustrations without
scrolling, and respected the reduced-motion preference. Added Spanish and
Amharic summary guides with interactive state estimates and language
markup; detailed research and dashboard pages remain in English. Both
translations are preliminary and need native-speaker review.

### 2026-12-11: Feature Spanish as the sole translated guide

Removed the Amharic guide and its navigation link because its translation
could not be reviewed. Retained the Spanish guide and its interactive
state estimates. Moved Español into a standalone language button outside
the main navigation, including on small screens.

### 2026-12-21: Reform design recommendations and submission review

Added concise recommendations for all five reforms to the story chapter
and the Spanish summary. Clarified that these are recommendations, not
independent causal estimates. Updated the submission disclosures and
checked public GitHub workflow status. Svelte checks, all 16 app tests,
and the static build passed. The official SBOM, owner security
checks, and organizer clarification of copyleft dependencies remain open.

### 2026-12-21: Complete official dependency inventory

Added the official GitHub SPDX 2.3 export (138 package records), matched
all 51 locked R package versions to local license declarations, and checked
upstream licenses for the seven workflow repositories with missing SPDX
licenses. Flagged R copyleft and the CC0 R setup action for clarification.
The previous commit's CodeQL, Pages and offline tests all passed. Owner
verification of security settings and organizer clarification remain open.

### 2026-12-21: Add a direct link to the visitor's state

Added a sitewide Skip to my state button in the upper-right header. It
opens the reform dashboard, which already detects the visitor's state
when no state is selected. The state dropdown remains available.
