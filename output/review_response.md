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
