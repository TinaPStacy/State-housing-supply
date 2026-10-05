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
