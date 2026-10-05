# Model and Assumptions Overview (development version)

## Question and estimand

Estimate additional housing under missing-middle, transit-density, and
parking reforms, each compared separately with no additional reform.
Five years is the comparison horizon. No policy coefficient is calibrated.

## Historical context

The site uses Census PEP stock estimates: revised intercensal 2010-2019
and Vintage 2025 for 2020-2025. The join is not interpreted as annual
construction. Counts include vacant housing. Stock changes also reflect
permits, completion assumptions, manufactured housing, losses, and local
administrative updates. They are not independent construction counts.

Source: https://www2.census.gov/programs-surveys/popest/technical-documentation/methodology/2020-2025/2025-hu-meth.pdf

## Baseline research

Four candidate models exist: no change, drift, recent trend, and damped
trend. None is selected. Archived-vintage errors are revision diagnostics
and must not guide model selection. Revised-series tests are optimistic
because they use hindsight data, and have only one five-year origin per
state. Pennsylvania's 2022 increase is unresolved. No statistical range is
published. Existing policies have not been explicitly modeled.

## Accounting approach

The prototype multiplies eligible stock by the constrained share, annual
redevelopment take-up, and net additional homes per project. It depletes
the remaining eligible sites so the same site is not redeveloped each year.
Permits then pass through completion and delivery-lag assumptions. Net
units must already account for replaced homes, which must not also be
subtracted as additional demolitions. All substantive parameters remain
uncalibrated. No prototype output is presented as a state forecast.

Implementation year means the first full calendar year when a reform is
operational. Horizon five means the end of the fifth implementation year.
A July 1 stock origin is a different reference date; conversion to annual
flows must make that distinction explicit before publication.

## Evidence and interpretation

Study-specific outcomes and denominators are preserved. Permitting effects
are not percentage stock effects. Local urban estimates do not transfer
automatically to rural areas. Null findings remain in the evidence base.
Synthetic-control code is research infrastructure without completed causal
identification diagnostics. The tool does not estimate rent, wellbeing,
local displacement, or combined packages. Scenario assumption ranges will
be labeled sensitivity ranges, not confidence intervals.
