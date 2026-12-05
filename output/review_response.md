# Response to REVIEW.md

October 4, 2026. The review was read in full. This is a first remediation
pass, not a claim that every item is resolved.

## Implemented

- Confirmed ACS housing-unit controls in Census documentation:
  https://www.census.gov/programs-surveys/acs/technical-documentation/user-notes/2021-01.html
- Reclassified the series as controlled, mixed-vintage estimates.
- Withdrew the exploratory projections from website publication. Old
  baseline backtests remain development diagnostics, not model validation.
- Published historical levels for all 50 states and DC. No national
  calibrated policy estimates are claimed.
- Replaced connected historical lines with points so missing 2020 and
  potential revision jumps are not drawn as construction paths.
- Added an axis-scale and vintage note. Removed the tiny dashboard map.
- Fixed fractional dashboard-step input and numeric implementation options.
- Reduced the intro to four chapters, carrying the chosen fictional story
  forward. The default exit goes directly to reform evidence.
- Added licensed neighborhood photographs and lavender/baby-blue styling.
- Added CSV line-ending protection in .gitattributes.

## Next research work, in priority order

1. Retrieve revision-consistent PEP housing units through a documented API.
   Vintage 2025 downloadable tables exist, but current housing API coverage
   has not yet been verified. Do not substitute spreadsheets for API pulls.
2. Add BPS permitting flows, keeping them distinct from net stock.
3. Compare drift, no-change, recent trend, and damped trend across states,
   with horizon-specific errors on a consistent series. Do not select a
   national model using the mixed-vintage ACS panel.
4. Specify actual implementation dates and annual reference dates before
   reintroducing baseline and scenario forecasts.
5. Audit donor policies, historical boundaries, spillovers, and case-specific
   evidence. Original synthetic control and SDID remain research work.

## Remaining engineering work

Release-gate evidence signoff, scenario-bearing test fixtures, base-path
hosting support, self-contained SVG export, CI, checksum validation,
standardized renv activation, retrieval metadata inside targets, and unified
SBOM remain open. The local preview is not ready for public deployment.

The inventory needs standardized dates and full bibliographic fields.
State-level examples should be screened, while retaining the user's
decision to exclude ADUs from the three selected benchmark scenarios.

The pre-October-14 work eligibility question in the review has not been
resolved with the challenge organizer. No submission has been made.


## Second pass, October 5

Implemented:
- Corrected archived-vintage interpretation and added signed bias and
  underprediction frequency by vintage, horizon, and model.
- Verified that Census stock estimates use permits, completion assumptions,
  nonpermitted construction, manufactured homes, losses, and local updates.
- Replaced the active targets publication path with segmented PEP data.
  Removed the withdrawn ACS forecast function and static backtest outputs.
- Added fixed state lookup, portable Python executable discovery, and
  header-based year/benchmark parsing with national-total reconciliation.
- Added offline analytical test runner and publication/parser/accounting
  tests, plus scenario-bearing data-contract tests and stronger arithmetic.
- Added a pure accounting function with constrained-stock depletion. No
  state exposure, take-up rate, or yield is claimed to be calibrated.
- Simplified the dashboard to overview and reform evidence. Removed dead
  controls and ten-year choices. Published data now extend to 2025.
- Added annual-change bars (2020 join omitted), explicit source/currency,
  chart-export labels, print styling, evidence filters/extracted findings,
  shared loading, and base-aware internal links.
- Added AI disclosure, photo license exception, MIT rationale, CI,
  Dependabot, and CodeQL configuration. These are configuration changes,
  not verification that remote security services are enabled.

Remaining:
- Organizer clarification of GPL analysis tooling, actual registration
  confirmation, and final GitHub SBOM/security-settings verification.
  No message was sent and no registration was submitted on the user's behalf.
- Permits ingestion and investigation of Pennsylvania's 2022 increase.
  We do not infer its cause from the jump alone.
- Eligible exposure maps, binding shares, take-up, yields, completion lags,
  and supported ranges for the three selected reform scenarios.
- Full evidence link/bibliographic audit and comparable effect denominators.
- Uniform manifest format, standard renv activation, complete targets
  integration of historical-vintage research, and scientific signoff gates.
- Synthetic-control identification and solver improvements remain research
  work. No causal estimate is released from that prototype.
- Assumption sliders and comparison plots await defensible parameter ranges.
  The fee scenario was not substituted for the user's selected parking reform.

The review's suggestion to call typical errors a plus/minus 40% range is
not adopted: a mean absolute error is not an uncertainty interval.


Validation of this pass: R offline tests passed, including source parsing,
publication, and accounting logic. Four JavaScript contract tests and four
browser tests passed. Svelte reports zero errors or warnings; the static
build passes. Desktop previews were inspected and mobile overflow checked.
CI and CodeQL were configured but have not been run on GitHub. No scientific
release approval, organizer contact, or public deployment occurred.

## 2026-10-05: Visual storytelling follow-up

Implemented the review's 100-eligible-lot teaching example as a scrolling
SVG illustration. Three redeveloped lots replace three homes with twelve,
producing nine net additions. All example assumptions are visibly labeled.
One household example opens the story; timing and baseline comparison
complete it. Lavender and baby blue remain the primary palette.

Replaced dashboard panels with four focused slides, short explanatory copy,
and a separate historical stock chart. Empirical reform results remain
unavailable rather than displaying assumed coefficients. Browser coverage
checks lot counts, reversed scrolling, mobile overflow, reduced motion,
state persistence, keyboard navigation, and browser history. Data checks,
Svelte checks, and static build pass. Future empirical chart integration
remains dependent on the research release gate.

## 2026-10-05: Neighborhood mechanisms and line-chart follow-up

The 100-lot example is superseded by nine lots illustrating three separate
mechanisms: four homes replacing one, eight homes replacing one near
transit, and four homes on space otherwise required for parking. Each
resets to the same starting neighborhood. Counts are teaching assumptions.
A dashboard policy selector shows corresponding evidence limitations and
links to the filtered evidence page. No state effect is inferred.
Historical line charts now have explicit headroom and larger axis labels;
chart widths fit the desktop column. Mobile charts retain contained
horizontal scrolling where needed for legibility. Desktop/mobile visual
inspection and the four revised browser tests passed.

## 2026-10-06: National context and state navigation

Implemented an expandable keyboard-accessible state tile map synchronized
with the dropdown and URL. Dashboard slide 3 now compares selected-state
and national 2020–2025 growth using consistent Vintage 2025 endpoints.
It explicitly avoids treating national growth as an adequacy target.
Policy evidence selection moved to the impact slide. Four browser tests,
Svelte validation, and the static build pass. Proposed adequacy metrics
and their limitations are documented in housing_adequacy_options.md.

## 2026-10-06: National-rate comparison

Replaced the stock-only first slide with matched 2020–2025 actual and
national-per-resident reference lines, latest signed gap, accessible table,
and CSV download. Added a base-R reproducible population download and
calculation, targets integration, source metadata/checksum, and validation
of national totals, row uniqueness, dates, and arithmetic. The calculation
is descriptive and has no regression or causal interpretation. Scientific
release gates for policy effects remain unchanged.

## 2026-10-06: Introductory published evidence

Added one compact cited example for each reform using published journal
articles. No permits or parking findings are relabeled as completed homes.
The final São Paulo article's 1.6% model estimate replaces the older 1.9%
working-paper figure only for this introductory example. Full extraction
notes are in intro_research_examples.md; existing null findings and
calibration restrictions remain unchanged. Mobile geometry checks confirm
that the added text starts below the sticky illustration without overflow.
Screenshot capture failed, so this check is not a visual screenshot review.

## 2026-10-06: Owner's dashboard and intro follow-up

Implemented an open sidebar map and dropdown, question-based navigation,
and removal of Back/Next controls. Simplified stock comparison language and
legend. Added four reproducible descriptive peers for every state and DC;
matching uses size, income, and region, never post-period housing outcomes.
See peer_state_methods.md for data, reproduction, and limitations.
Replaced the intro Buffalo statistic with Manville's LA housing-conversion
example and shortened Auckland/Sao Paulo copy. No empirical reform
coefficients or release-ready status were introduced.

Validation: offline peer reproduction, seven data tests, five browser tests,
Svelte checks (zero errors/warnings), publication validation, production
build, and whitespace checks passed. Previews remain local.

## 2026-10-06: Story flow, scroll layout, and research follow-up

Revised the full reader journey: importance, national need, policy mechanisms,
delivery, then state context, progress, peers, and conditional simulations.
Added cited national context, Census renter-burden data, and the requested
90th-percentile comparison. The dashboard is now a continuous scroll.

Introduced explicitly exploratory research-reference simulations, separate
from empirical release outputs. No automatic state exposure, additive policy
packages, confidence intervals, or validated causal claims were introduced.
The state-shortage investigation and tested accounting layer are documented
in state_shortage_methodology.md. Full household-formation and vacancy-target
estimation remains outstanding; state shortage counts are unavailable.

Validation for the scroll/simulation work: offline R tests passed; targets
reproduced eight updated stages with existing environment warnings. Ten
JavaScript tests and seven browser tests passed. Desktop/mobile visual review
found no page overflow; chart scrolling preserves axis legibility on phones.
State persistence through the closing page was corrected. Data and method
limits remain as described above. No publication or push was performed.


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
