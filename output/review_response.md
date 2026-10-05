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
