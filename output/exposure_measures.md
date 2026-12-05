# Eligibility and exposure measures

October 25, 2026. Implements the working policy definitions at the measurement
design stage. No Pennsylvania legal-eligibility totals are established yet.
The separate literature search supplies behavioral response parameters.

## Measurement framework

Keep four quantities separate:

1. Geographic reach: where the policy applies.
2. Legal exposure: where it changes baseline development rights or obligations.
3. Physical and economic opportunity: which exposed sites/projects could
   respond, given infrastructure, physical constraints and market conditions.
4. Realized response: additional development within five years, relative to
   baseline, after take-up, completion, losses and displacement.

Only the first two are the immediate eligibility task. Do not bury demand
and take-up inside an unexplained eligible-share multiplier. Preserve these
stages in inputs, methods and outputs.

## Missing middle

Preferred denominator: distinct residential parcels restricted to one
dwelling under baseline policy. Record existing dwellings separately from
parcel count. Shared parcels, vacant residential lots, attached homes and
nonconforming multifamily uses require explicit handling.

Classify each zoning district or geographically defined exception as:

- Newly eligible: baseline allows only one home and proposal allows 2-6.
- Already permits multiple homes: exclude from this benchmark's newly
  eligible count, including districts permitting two but fewer than six,
  because the agreed benchmark targets single-family-only parcels.
- Outside residential scope or otherwise excluded under the policy.
- Unknown: insufficient or outdated regulatory information.

Do not classify all detached homes as newly eligible. Existing structure
form does not identify legal rights. Do not call single-unit homes an upper
bound on all eligible parcels: vacant lots and parcel/building relationships
prevent that interpretation. ACS detached/attached counts are context or
an explicitly conditional proxy for the occupied/built portion only.

Immediate data product: municipality-level housing context joined to a
regulatory coverage ledger. Where district data exist, aggregate distinct
parcels by district and crosswalk to municipality. Where unavailable, retain
unknown exposure rather than inventing a statewide zoning share.

## Transit density

Preferred measures: unique acres of developable residential land whose
baseline rights are less permissive than the proposed six-story/FAR-3
entitlement; baseline homes and capacity on that land; incremental feasible
capacity under a common unit-size/site-layout convention.

Construction sequence:

1. Identify qualifying active rail service and stations at the cutoff,
   including relevant stations outside Pennsylvania near its boundary.
2. Deduplicate station platforms/entrances; preserve source identifiers.
3. Construct half-mile catchments, union overlaps and clip to Pennsylvania.
4. Intersect with residentially developable land and baseline zoning.
5. Compare rights jointly, including height, FAR, density caps and parking.
6. Aggregate eligible land, baseline homes and added capacity statewide.

Report homes near rail separately as geographic reach. Those homes are not
automatically legally exposed or redevelopable. Do not allocate all tract
housing to a buffer just because a tract centroid lies inside it. Area-weighted
allocation is also a proxy, particularly in unevenly developed tracts; label
the method and test alternatives. Future parcel mapping is optional rather
than a prerequisite to an honest coarse estimate.

Use walking catchments if reproducible public inputs permit. If radial
buffers are used, label the proxy and test quarter-mile versus half-mile.
Do not compare rights through only one cap where another remains binding.
Deduplicate within a scenario; overlap with missing middle across separate
scenario runs is allowed.

## Parking

Preferred denominator: baseline new residential development opportunities
or annual baseline units/projects by geography and project type. Existing
stock is contextual, not the exposure denominator for new-development rules.

Measure separately:

- Regulatory exposure: projected baseline units subject to a positive
  minimum that would be removed. Include exemption and project-size rules.
- Binding intensity: max(required spaces per unit minus voluntary spaces
  without a mandate, 0), evaluated by project/market type.
- Cost/capacity response: evidence-based effect of that reduction on project
  feasibility, unit yield and new projects. This belongs to parameter work.

Parking-rule data establish the first measure. Voluntary parking is a
behavioral parameter, not something a zoning map establishes. Places already
without minimums receive zero direct regulatory change. Unknown ordinances
remain unknown. Weight statewide exposure by expected development, not land
area, population or existing housing stock. Separate new units on baseline
projects from newly feasible projects to avoid double counting.

Permits can describe recent construction distribution but are neither
completed homes nor the full latent development pipeline. Model units in
new projects that become feasible separately, including where baseline
observed construction is zero. Audit reporting coverage before weighting.

## Source assessment and next acquisition steps

| Source | What it can establish | What it cannot establish | Status |
| --- | --- | --- | --- |
| ACS 2024 five-year B25024 API | Homes by structure type at state, county and municipality scale | Parcel count, zoning rights, parking mandates | Script prepared; retrieval failed here |
| Official zoning district APIs and ordinances | Legal dwelling caps, height/FAR and parking requirements at a dated cutoff | Realized take-up or demand | Municipality/district coverage audit needed |
| BTS National Transit Map and agency service APIs | Candidate station geography and service, subject to vintage/coverage checks | Zoning or residential capacity | Candidate identified; no acquisition certified |
| Official Census BPS or HUD permit API | Historical permitted units by geography/type where supported | Completions, binding parking or all feasible projects | Endpoint/schema/license audit pending |
| Official parcel/land-use/boundary APIs | Distinct parcels, residential land and geographic crosswalks where available | Policy effect magnitude | Coverage and rights audit pending |

No verified comprehensive statewide zoning dataset was established by this
search. This is a research finding about our current source assessment,
not a claim that no such dataset exists. Do not use development intensity
or land-cover classes as substitutes for legal zoning.

Reference definitions:

- ACS table: https://api.census.gov/data/2024/acs/acs5/groups/B25024.html
- Transit source: https://www.bts.gov/national-transit-map
- Permits: https://www.census.gov/construction/bps/index.html

## Coverage ledger and uncertainty

Use data/exposure_regulatory_coverage.csv to track each municipality/district
and policy rule. It begins as a header-only template. Empty values mean
unreviewed, never zero. Record ordinance effective date separately from
retrieval date, source URL and dataset/API vintage, interpretation and review
status. Do not infer a municipality-wide rule from a single zoning district.

For every scenario report reviewed, excluded and unknown coverage. Weight
coverage using the scenario's appropriate denominator when available. A share
of municipalities reviewed is not a share of eligible parcels or construction.
Do not extrapolate reviewed urban jurisdictions to rural areas without an
explicit sampling or imputation model. Report conditional sensitivities for
missing areas separately from confirmed legal exposure.

## First implementation and validation

Run Rscript code/build_exposure_context.R from the repository root. It requests
2024 five-year ACS B25024 estimates (001E-011E) and margins of error (001M-003M)
for Pennsylvania, 67 counties, and county subdivisions (municipality proxy).
It stores original API-response tables as CSV with public URL, UTC retrieval,
MD5 checksum and rights note. A locally configured key is optional and is not
written to metadata. Five-year values describe 2020-2024, not a 2024 snapshot.

Expected output: data/cleaned/pa_exposure_housing_context.csv. The script checks
nonnegative finite estimates, structure categories summing to total, unique
geography keys, Pennsylvania FIPS and county coverage. Margins of error remain
separate for detached and attached homes; no unsupported combined MOE is
produced. Preserve Census suppression codes in MOE fields for later review.

This environment's attempted request failed before acquisition. No raw or
cleaned exposure count is claimed. Script parsing was checked; API schema,
municipality coverage and end-to-end execution remain unverified. The new
script is standalone and is not yet added to targets or the app. Existing
analysis outputs remain unchanged.

Next, audit legal rules in a deliberately varied set of jurisdictions,
including the major rail markets and places with differing recent building
activity. Use that exercise to assess data feasibility, not as a statistically
representative statewide sample. Expand coverage or specify transparent
unknown-area bounds before publishing statewide eligible shares.
