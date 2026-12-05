# Project specification

## Product

Pennsylvania pilot with a national selector. Model housing stock relative
to no additional reform for missing middle, transit-oriented density, and
parking minimum removal. Five years is the required comparison horizon.
Do not add policy effects together. Freeze ten-year extensions for submission.

October 25 revision: see submission_plan.md and the saved Official Rules
and Participant Handbook in the repository root. A transparent accounting
model with justified sensitivity ranges is an acceptable approach. Original
causal estimation and parcel-level mapping are not required by the challenge.

Missing middle must represent 2-6 units, up to three stories, on parcels
currently restricted to single-family use. The handbook permits nonbinding
setback and lot-coverage assumptions. Transit density requires a justified
major-stop definition, proximity threshold, and explicit density change.
Parking reform must specify developer-provided parking without mandates.

## Revised user journey

The homepage is a six-chapter, approximately four-minute introduction,
inspired by the HCI+ narrative structure. Readers select a state, explore
an everyday concern, learn the historical-stock chart, add the baseline,
learn why local context matters, and choose a dashboard question.

Three takeaways connect the introduction and dashboard:

1. More housing can expand choices, but stock is not affordability.
2. Development takes time; compare reforms against a shared baseline.
3. Local conditions matter; urban evidence is not automatically rural evidence.

Advanced readers can skip to the comparison view. Four dashboard steps
progress from history to baseline to a reform to separate comparisons.
The map is a secondary dashboard selector, not the homepage.

## Architecture

R API extraction and targets pipeline produce CSV inputs for a static
SvelteKit/TypeScript application. D3 handles chart scales and paths; Svelte
renders SVG. Both language environments have dependency lockfiles.
No credentials or restricted data enter the frontend.

## Evidence gates

Screen implementation and policy design independently of outcomes.
Include international cases and Yonah's NYC/Philadelphia research.
Exclude Tina's Land-Use Reforms and Housing Costs paper. Distinguish
permits, gross completions, net stock, and postal addresses. Do not split
bundled policy effects without identifying evidence.

USPS is preferred if reproducible and shareable. The approved fallback is
Census housing units. Do not splice outcomes. Restrict numerical policy
outputs until local exposure and transportable effects are validated.

## Release

Development remains local pending release review. Justified exposure inputs,
baseline treatment of existing policies, sensitivity analysis, reproducible
operation, and final submission materials remain required work. Original
causal estimates and statistical confidence intervals are optional.
User authorization is required before public publication.
