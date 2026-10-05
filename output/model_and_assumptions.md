# Model and Assumptions Overview (development version)

## Question and estimand

The intended estimand is additional net housing stock under each benchmark
relative to no additional policy reform. Policies are compared separately.
Pennsylvania is the pilot. No calibrated policy estimates are released.

## Historical measure

ACS one-year total housing units, B25001_001E, for 2005–2024. The standard
2020 release is absent. Counts include occupied and vacant housing units.
They are neither postal address counts nor an estimate of the shortage.
Raw margins of error are retained; negative Census margin-of-error codes
are special annotations, not negative sampling error estimates.

## Exploratory baseline

Fit a slope to the five most recent available observations using actual
calendar years. Anchor projections at the latest observed value. Compare
the undamped slope with annual damping of 0.9. Use rolling-origin mean
absolute percentage error across three- and five-year horizons; require
a 5 percent relative improvement to choose the more complex damped model.

These retrospective tests use published vintage estimates, not a fully
reconstructed real-time information set. Shared observations across
forecast origins make error draws dependent. Error ranges use the 90th
percentile of absolute held-out errors for the corresponding horizon
group. They are not calibrated confidence intervals. The baseline needs
additional validation and explicit existing-policy treatment before release.

## Scenario arithmetic

The scenario engine accepts jointly indexed draws of cumulative net-stock
effects by eligible geographic group. It keeps shared draw indices across
groups, avoiding an assumption of independent local uncertainty.
Ineligible areas have no incremental exposure. Unsupported areas with
positive exposure block statewide aggregation unless a separate bounded
assumption is supplied and justified.

The permits-to-stock function applies completion probabilities, a discrete
delivery-lag distribution, and incremental demolitions. Delayed completions
beyond the horizon are not counted early. Its inputs remain uncalibrated.

## Original evaluation infrastructure

Convex synthetic control fits nonnegative donor weights summing to one,
using pretreatment observations only. A tiny numerical ridge of 1e-10
stabilizes the quadratic objective. Leave-one-out counterfactuals expose
donor sensitivity. Empirical eligibility panels, placebos, synthetic
difference-in-differences, and spillover analysis remain to be completed.

## Interpretation

The introduction explains three ideas: supply affects choices, development
takes time, and local context matters. Household examples are hypothetical.
The application does not estimate rents, commuting, wellbeing, or a combined
policy package. Ten-year projections are withheld pending justification.
