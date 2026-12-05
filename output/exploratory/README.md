# Exploratory policy illustrations, sandbox_0.1

These outputs implement the owner's request to begin policy simulations.
They are sensitivity exercises, not estimated state policy effects, and are
not the first empirical release required by the project plan.

Reproduce from the root with `Rscript code/build_exploratory_simulation.R`.
Run `Rscript code/tests/run_offline.R` and the app's data/browser checks.
Inputs are `output/publication/history.csv` and
`data/simulation_references.csv`. Source findings are additionally recorded
in `data/effect_extraction.csv`. R generates all normalized paths; the browser
only selects and scales them. No restricted data are used.

## Comparator

For each state, add its average annual 2020–2025 net housing-stock change
to the 2025 stock, year by year through 2038. Clamp a negative stock at zero.
This is a straight-line comparator, not a selected or validated structural
no-new-policy model. Existing reforms are implicit in recent growth, not
separately represented. Population and economic forecasts are absent.
Earlier baseline validation limitations still apply.

## Source quantities and translation

- Auckland, Greenaway-McGrevy and Phillips (2023), JUE, section 5.4:
  https://doi.org/10.1016/j.jue.2023.103555 . Additional permits equal 4.11%
  of 2016 regional stock over five years. We assume equal annual permit
  flow for five years, a selected delivery delay, and completion and
  demolition factors. The paper cites historical completion of 95–99%;
  95% is the initial sensitivity setting. Losses of 0.25 per completed new
  dwelling illustrate one-for-four replacement, not measured losses.
  This package includes greater density than the missing-middle benchmark.
- São Paulo, Anagol, Ferreira and Rexer (2026), AEJ: Economic Policy:
  https://doi.org/10.1257/pol.20230542 . The final published 1.6% finding
  is modeled citywide equilibrium stock, not a permits gain or a five-year
  response. We assume a linear ten-year adjustment after the chosen delay.
- Hägersten, Andersson, Mandell, Braun Thörn and Gomér (2016), Transport
  Policy: https://doi.org/10.1016/j.tranpol.2016.05.005 . The calibrated
  model example estimates 1.2% lower stock with parking requirements.
  Reversing the denominator implies 1 / (1 - 0.012) - 1 = 1.2146% more.
  We assume the same ten-year adjustment after delay. This is not an
  observed reform evaluation. The sponsor-hosted working version is at
  https://bransch.trafikverket.se/contentassets/773857bcf506430a880a79f76195a080/forskningsresultat/effect_of_minimum_parking_requirements.pdf

These sources differ in methods, denominators, policy packages and timing.
They must not be pooled, summed, or interpreted as a ranking of causal
effectiveness. Null/negative findings elsewhere remain relevant. The local
policy-design screening and state transfer validation required for release
have not been completed.

## Explicit sensitivity inputs

State 2025 stock × assumed comparable-local-market share × normalized
reference response × transfer multiplier × delivery factor ×
(1 - within-state displacement).

The share applies to stock in comparable local markets, not rezoned parcels
or eligible homes within those markets. Whole-city reference effects already
contain the source reform's extent. Multiplying by a treated-parcel fraction
would change the denominator incorrectly. Local policy differences are not
estimated by these controls. Rural conditions are not automatically treated
as comparable. No share is preselected; blank means unavailable, not zero.

The delivery factor applies only to permit outcomes: completion fraction ×
(1 - demolition loss per incremental completed unit). Stock effects already
represent a net-stock outcome and do not receive a second conversion.
The initial two-year delay, zero displacement, and unit transfer multiplier
are illustrative assumptions, not estimated parameters. Controls include
zero exposure, a null response, and full displacement. No probability is
attached to any setting; they are not confidence bounds.

All paths start at the same comparator stock at the chosen implementation
year. Year zero is the starting point; the first annual addition appears
after the full chosen delay. Origin exposure remains 2025 stock. Counter
and three-/five-/ten-year summaries use scenario minus comparator. Ten-year
values are extrapolations. The slider does not imply completed future homes
are observed. CSV downloads retain decimal precision and full settings;
the display rounds homes to integers.

## Before any empirical release

Map actual additional policy exposure, existing adoption, demand and local
context; estimate or justify transfer; assess displacement and delivery;
validate the baseline and uncertainty; reconcile international packages
with each benchmark; independently reproduce. Remove or clearly separate
these exploratory assets from any validated submission package.
