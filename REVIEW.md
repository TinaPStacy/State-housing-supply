# Review: State Housing Supply (code, data, approach, app)

Second pass, October 5, 2026. This replaces the October 4 text, which stays
in the Git history. It covers the working tree as of commit `a87c1e9` plus
uncommitted app changes. Line numbers refer to files as they stood that day.

## How this pass was done

- Reread all R code, including the new audit and vintage-validation scripts,
  the Python extractor, the tests, the estimation outputs, the updated
  Svelte routes and chart, `output/review_response.md`, and the new previews.
- Read the challenge handbook and official rules and checked the repository
  against them.
- Recomputed from the CSVs: the vintage-validation table (reproduces
  exactly), the fixed-series audit scores, error signs by training vintage,
  and revision sizes.
- **Not run:** R, the Svelte build, and the Playwright tests. Comments on
  those come from reading the code.
- **Not checked:** the links in the evidence inventory.

## Summary

The response to the first pass was fast and went to the right places: the
mixed-vintage series is relabeled, forecasts are withdrawn, every state has
history, a consistent series is in the repository, and model checks now run
on all states at each horizon. Work is committed.

What matters most now:

1. **Challenge rules.** Several repository choices conflict with the rules
   as written (dependency licenses, AI disclosure, security scanning, SBOM
   source). Registration closes October 7.
2. **The new vintage validation mostly measures a Census method change.**
   Its three and five-year numbers should not guide model choice.
3. **The stock series is itself modeled from permits.** Forecasting it
   forecasts permits with added revision noise. Model permits directly.
4. **There is still no path from baseline to a reform estimate.** A
   transparent accounting model with adjustable assumptions fits the judging
   weights better than original causal estimation, and gives the app
   something to show for every state.
5. **The app shows the old series and has four steps but two screens.**

## 1. Status of first-pass items

| Item | Status |
| --- | --- |
| Commit the work | Done |
| Relabel ACS series, withdraw forecasts | Done |
| Publish history for all states | Done |
| Consistent stock series | In repository, not yet used by pipeline or app |
| Drift and no-change benchmarks, all states, each horizon | Done (research scripts) |
| Remove tile map, mark missing 2020, axis note | Done |
| Integer check on `step`, explicit option values | Done |
| Story shortened, character carried forward | Done (four chapters) |
| `.gitattributes` for CSV | Done |
| Timing convention for implementation year | Open |
| Steps that duplicate each other | Open, and now worse (section 5) |
| Base paths, self-contained SVG export | Open |
| Release gate, scenario test fixture | Open |
| Manifest and checksums inside targets, CI, standard renv | Open |
| Evidence inventory fields and link check | Open |
| Synthetic control issues | Open (not urgent, see section 4) |

One first-pass question is now answered. The rules accept work "created
during the Registration and/or Coding Periods", and registration runs
September 14 to October 7, so work from October 4 qualifies.

## 2. Challenge rules compliance (new, high priority)

Quotations are from the official rules and handbook as retrieved on
October 5 through an automated page reader. Check exact wording against
the originals before relying on it.

- **Dependency licenses.** "All dependencies in your Submission must use a
  permissive, OSI-compliant license compatible with closed-source downstream
  integration." `renv.lock` lists nine GPL packages: quadprog, igraph,
  base64url, Matrix, lattice, codetools, backports, highr, and knitr. Most
  arrive through targets. R itself is GPL. Ask the organizers in writing
  whether GPL tools used to produce outputs are acceptable. If not, the
  options are a base-R pipeline with only MIT packages, or moving the
  pipeline to another language. Either way, quadprog is easy to drop: a
  projected-gradient solver using the existing `simplex_weights()` would do.
- **Photographs.** The Unsplash license is not an open-source license and
  the two JPGs sit in a repository licensed MIT as a whole. Replace them
  with public-domain or own photographs, or state clearly in `LICENSE` and
  the README that the images are excluded from the MIT grant.
- **License choice.** MIT is allowed. The sponsors recommend Apache 2.0, and
  judges score "open-source licensing and rationale", so record the reason
  for the choice.
- **AI disclosure.** Teams must "disclose any use of AI-assisted
  code-generation tools", and will "score lower if their code cannot be
  verified, explained, or reproduced". The README has no disclosure. Add
  one, and plan time for the team to be able to explain each module.
- **Security scanning.** The public repository needs Dependabot and CodeQL
  enabled. There is no `.github/` directory yet.
- **SBOM.** The rules point to GitHub's dependency-graph export. The current
  file comes from `npm sbom` and omits R. Check whether GitHub's graph reads
  `renv.lock`; I do not think it does, so the R inventory may need to be
  submitted alongside.
- **Tests.** "Automated tests cover the core analytical logic, pass on a
  clean checkout, and include a documented command to run them."
  `run_estimation.R` runs tests only after network pulls and a Python step.
  Add one offline command that runs every test.
- **Data acquisition.** "An automated data acquisition process that
  retrieves all required datasets from their authoritative source" with
  "minimal manual intervention." The current mix of an API key, Python on
  PATH, and scripts run in a required order needs to become one command.
- **Horizon.** The handbook says "assume a five year time horizon". The
  ten-year code paths in the dashboard (`has_ten`, lines 42 to 43, 70, and
  210 to 217) can be deleted.
- **Outcome.** Teams choose "permits, starts, completions, or housing stock
  growth" and must "clearly define and justify that choice". See section 3.
- **Document limits.** Model and Assumptions Overview up to 25 pages, scenario
  comparison up to 4 pages, deck up to 30 slides, video up to 5 minutes.
- **Judging weights.** Transparency and explainability 30%, replicability
  and scalability 25%, usability 20%, methodological soundness 15%, policy
  insight 10%. Judges favor "the ability to apply their methodology to
  states with less complete data" and discourage "single-point predictions
  without uncertainty". Sections 4 and 5 use these weights.

## 3. Data and baseline, second pass

### The vintage validation measures a method change

`output/estimation/validation_decision.md` reports growth errors of about
1.0% of stock at three years and 1.85% at five. These reproduce, but:

- Three-year results use training vintages 2014 to 2016 only. Five-year
  results use vintage 2014 only.
- Those vintages predate a visible change in the estimates. Pennsylvania's
  July 2014 stock is 5,590,373 in vintages 2014 to 2016 and about 5,632,900
  in vintages 2017 and 2018. That is the same jump seen in the ACS series.
- The errors are one-sided. With drift, 92% of state forecasts under-predict
  growth at three and five years, and the median error is about half of
  actual growth. At one year, the share under-predicting falls from about
  0.9 for vintages 2014 to 2016 to about 0.7 for 2017 and 2018.

So the table mainly says that pre-2017 vintages understated growth relative
to the revised series. It is evidence about data revisions, not about which
trend model forecasts better. Report signed bias next to absolute error, and
do not use these horizons for model choice.

### What the fixed-series audit supports

On the revised 2010 to 2019 series (`revised_baseline_errors.csv`), mean
absolute error as a percentage of stock is:

| Model | 1 year | 3 years | 5 years |
| --- | --- | --- | --- |
| No change | 0.75 | 2.22 | 3.66 |
| Drift | 0.24 | 0.82 | 1.45 |
| Recent trend | 0.18 | 0.73 | 1.47 |
| Damped trend | 0.23 | 0.98 | 1.97 |

- The no-change row equals average growth, so drift and recent trend miss
  five-year growth by about 40% of that growth. That is the number to
  communicate: the baseline is known to within roughly plus or minus 40% of
  five-year growth, at best.
- Drift and recent trend are indistinguishable. Pick the simpler one by a
  rule written down in advance. Damped trend, which the first-day pipeline
  selected, is clearly worse here.
- This test is optimistic. Intercensal series spread the census correction
  smoothly over the decade, which favors trend models, and five-year results
  rest on one origin per state.
- Express errors as a share of growth, or in homes per 1,000 existing homes.
  A percentage of total stock makes large misses look small.

### The stock estimates are built from permits

To my knowledge, the population-program housing estimates are produced from
the last census count plus building permits, manufactured-home shipments,
and assumed losses (please confirm in the methodology statement). If so:

- A trend model on stock is a trend model on permits with fixed lag and loss
  assumptions, plus revision error. The average state revision at 2019
  between vintage 2019 and the revised series is 1.3% of stock (range -4.2%
  to +6.9%), which is larger than any plausible five-year reform effect.
- The Building Permits Survey measures the flow directly, has long annual
  state history, and is on the handbook's recommended list. Most studies in
  the evidence inventory report permits or consents.
- Suggested outcome definition: permitted units per year as the modeled
  quantity, converted to completions with `permits_to_stock()`, and shown
  cumulatively as "additional homes after five years". Keep the stock series
  for context and as the denominator.

### Specific checks

- Pennsylvania adds 43,861 units in 2022 in the vintage 2025 table, against
  about 22,000 in each neighboring year. Only two states show a spike of
  that size that year, so it is not a national pattern. Find the cause
  before fitting a trend through 2021 to 2025, since Pennsylvania is the
  calibration target.
- The 2020 to 2025 segment has six points and includes the pandemic. One
  one-year test per state cannot rank models. Say so in the methods text.

### Code and pipeline

- **Two pipelines.** `_targets.R` still pulls ACS, backtests the withdrawn
  models on Pennsylvania, builds a baseline, and then discards it
  (`publish.R` line 13). The new work runs as standalone scripts. Move the
  new series and audit into targets and delete the ACS forecast path,
  including `backtests.csv`, which is still copied into the website's static
  data although it describes a withdrawn model.
- **Two forecasting functions.** `forecast_stock()` and
  `predict_baseline_audit()` implement the same models. Keep one.
- **Hidden order dependence.** `estimate_current_baseline.R` line 37 reads
  `pep_housing_2019.csv` only to get state names and codes, so it fails
  unless another script ran first. Use a fixed lookup.
- **Python step.** `download_housing_tables.R` line 11 calls `python`, which
  does not exist on systems that only provide `python3`. The parser relies
  on fixed positions (row 4 for years, columns 13 and 2 for the April 2020
  base, lines 14 and 31 of `estimate_current_baseline.R`). The national-sum
  check is a good guard. Simpler options: check whether the Census
  `popest/datasets` folders offer the same tables as CSV (I believe they do,
  but have not verified), or read the workbook in R with an MIT-licensed
  package and store only the CSV.
- **Three manifest formats.** `source_manifest.csv`,
  `pep_source_manifest.csv` (one row, rewritten by `baseline_audit.R` lines
  24 to 28), and per-file `.metadata.csv` with a mix of MD5 and SHA-256.
  Use one manifest and one hash.
- Checksum verification on reuse is now in the new loaders, which is good.
  `data.R` still trusts ACS files on existence and still reports every API
  failure with the same message.
- `release.csv` still carries `Sys.Date()`.
- Tests remain plain scripts. The leakage tests (changing a future value
  must not change a prediction) are well chosen. Still missing: tests for
  `read_housing_table()`, the publish step, and the app data contract with
  scenario rows present.
- The README now opens with task history and lists replication steps out of
  order ("After the baseline audit below"). Restore a short overview and one
  ordered list, and move history to the end.

## 4. Approach: how a reform estimate gets produced

The repository has a baseline candidate, an evidence list, and one usable
extracted number (Lower Hutt: 3,006 additional consents out of 4,867). The
planned route is original causal estimates transferred to states. Nine weeks
is short for three reforms, the status file already says parking has no
clean identification, and methodological soundness is 15% of the score
against 75% for transparency, replicability, and usability.

A simpler structure, which the handbook explicitly allows (a "rule-based
policy engine" or "pro forma simulator"):

    additional permits per year =
        exposed stock in the state
        x share where the rule binds
        x annual take-up rate
        x net new homes per project

    additional homes after five years =
        permits passed through delivery lags and completion rates

- **Exposure from national data, for every state.** For missing middle, the
  count of single-family detached homes (ACS units-in-structure tables). For
  transit density, homes near major stops (National Transit Database, with a
  stated distance threshold, which the handbook asks teams to define). For
  parking, new multifamily permits as the affected flow.
- **Take-up and yield as stated ranges.** Low, central, and high values
  anchored to the reviewed studies, each shown with its source. This is
  where the evidence inventory becomes an input rather than a reading list.
  To be transferable, `effect_extraction.csv` needs each effect expressed
  per eligible home per year, so add the eligible stock and period length.
- **Uncertainty from the ranges**, propagated through the existing joint-draw
  functions, and reported as a difference from baseline.
- **Synthetic control becomes optional validation** for one case, not the
  critical path. The earlier comments on that file still apply if it is used.

This gives judges every assumption in one table, works for states with
thin data, and lets users change assumptions, which is the transparency the
rules reward.

Scenario choice is worth one more look. The fee-reduction benchmark is the
most tractable of the five: the handbook fixes fees at $50,000 per unit and
the cut at 50%, so the cost change is given and the response follows from a
stated supply elasticity. Parking is the hardest to identify. Consider
swapping parking for fees, or adding fees as a fourth scenario.

## 5. The app, second set of suggestions

### Logic and consistency

- **Four steps, two screens.** With projections withdrawn, steps 1 and 2
  render the same chart, and steps 3 and 4 still share one layout (lines 154
  and 234). The README still describes four progressive steps. Reduce to
  what exists: a state overview and a reforms view.
- **The app shows the series the team rejected.** `history.csv` is still the
  mixed-vintage ACS file, drawn as dots with a caveat. The consistent series
  for 2010 to 2025 is in `data/cleaned/pep_housing_segmented.csv`. Switch,
  and the caveat about vintages can shrink to one line about the 2020 join.
- **Stale text.** Lines 225 to 229 still say data "will appear here once
  the API connection is ready" and "The first release focuses on
  Pennsylvania". The chart note says "Source: Census ACS". The step 2 text
  promises that "the baseline will retain existing policies", which no
  planned model does.
- **Dead controls.** The uncertainty selector, the ten-year option, and the
  implementation-year select have nothing to act on. Remove them until there
  are results, so that every visible control does something.
- **Preview images** are captured before the page finishes loading, so the
  Continue button appears disabled in `output/previews/homepage.png`. Wait
  for the button to be enabled in `capture-preview.mjs`.
- Still open from the first pass: root-absolute paths, the bare SVG export,
  the self-declared release gate, and step numbers that start at 0 in URLs.

### Making it simpler and more useful for a reader

- **Lead with change, not level.** A policymaker's question is "how much do
  we build?", not "how many homes exist?". Show homes added per year as
  bars, with total stock as a single headline number. Pennsylvania's bars
  would read about 11,000 to 22,000 a year in most years, which is easier to grasp and to
  compare with a reform effect than a line near 5.8 million.
- **Give the reforms view content now.** For each reform and the selected
  state, show three things that need no causal estimate: the rule in one
  sentence (use the handbook wording), how much of the state it could touch
  (the exposure measure from section 4), and what the evidence says so far
  (number of studies, direction, including null results).
- **Put assumptions on the page.** A panel listing each parameter, its
  value, its range, and its source, with sliders. Encode the settings in the
  URL so a shared link reproduces a view. This is the feature most aligned
  with the 30% transparency weight.
- **One comparison graphic.** For "ease of scenario comparison", show the
  three reforms on one shared axis of additional homes after five years,
  each as a point with a range, sorted. Three toggled lines on a stock chart
  will overlap and hide the differences.
- **Say what the tool cannot say** in one fixed box (rents, displacement,
  combined packages, local detail). The rules ask for this in the written
  comparison as well, so the same text serves both.
- **A one-page state brief.** A print stylesheet or download that puts the
  state's numbers, assumptions, and caveats on one page. Staff will forward
  a page more readily than a link with query parameters.
- **Carry the story through or drop it.** The chosen household now appears
  on chapter 3 but not in the dashboard. Either open the dashboard with one
  line that ties back ("for someone like Maya, this is how many more homes
  could be near jobs"), or keep the introduction as general context.
- **Plain labels.** "Housing supply over time" sits above a chart of stock.
  "Census vintage-specific levels" will not mean anything to most readers.
- **Show data currency.** Print the data cutoff and release date from
  `release.csv` beside the chart.
- **Evidence page.** Add a filter by reform, show the extracted effects
  table, and replace raw ids with labels.

## 6. Ideas for visuals in JavaScript

All of these can be built with Svelte and the D3 modules already installed
(d3-scale, d3-shape), plus at most d3-array and d3-force, which carry
permissive licenses. Each should respect `prefers-reduced-motion`, keep a
table alternative, and carry its title, legend, and source inside the SVG.

1. **From permit to keys (development takes time).** Draw 100 permitted
   homes as small squares. A year slider or a play button moves them through
   three columns: permitted, under construction, completed. A second control
   changes the delivery lag. The count that never completes stays grey. This
   is `permits_to_stock()` made visible, and it explains why year 1 shows
   little.

2. **One hundred eligible lots (permission is not construction).** A 10 by
   10 grid of lot icons. Applying the reform outlines every lot as eligible.
   A take-up slider then fills only a few, and each filled lot shows two to
   six small homes. The caption reports the arithmetic: "100 eligible lots,
   3 redeveloped in five years, 9 net new homes." This is the core of the
   accounting model in section 4 in one picture.

3. **The gap is the effect (compare against a baseline).** Bars of homes
   added per year: grey for the baseline, a colored cap for the reform. The
   caps start small and grow with the delivery lag. A toggle switches to the
   cumulative view, where the shaded wedge between two lines is labeled
   directly with the five-year total. This avoids the problem that a reform
   line is invisible next to a stock of millions.

4. **Possible outcomes as dots (uncertainty without a band).** Show 20 or 50
   dots along an axis of additional homes after five years, each one a draw
   from the assumption ranges, stacked where they coincide. Readers count
   dots ("in 4 of 20 cases, fewer than 2,000 homes") more reliably than they
   read shaded intervals. Three rows, one per reform, also serve as the
   comparison graphic.

5. **Fifty-one small charts (local context).** A grid of small bar charts
   of homes added per 1,000 existing homes, one per state, sorted by recent
   growth, with the selected state highlighted and clickable. It replaces
   the removed tile map as a national selector and shows at a glance that
   states build at very different rates.

6. **How much of the state the rule touches (exposure).** For the selected
   state, one horizontal bar per reform showing the share of homes that are
   exposed: single-family detached homes for missing middle, homes near
   major transit for transit density, and the multifamily share of new
   permits for parking. A faint row of ticks behind each bar shows where the
   other states fall. This explains why the same reform yields different
   numbers in different states before any effect is estimated.

7. **What the studies found (evidence at a glance).** A dot-and-range plot
   with one row per study, grouped by reform, on a common scale such as
   additional permits per 1,000 homes per year. Studies with no extracted
   number appear as hollow markers at the margin, and null findings sit on
   the zero line in the same style as the rest. The thinness of the evidence
   is then visible, not only stated.

8. **The past keeps being revised (methods page).** Faint lines for each
   archived vintage of one state's series, with the revised series in bold
   (data already in `data/cleaned/pep_archived_vintages.csv`). Hovering a
   vintage highlights it. This shows in five seconds why the tool reports
   reform effects as differences and why stock levels carry a caveat.

9. **From law to keys (story).** A horizontal timeline for the chosen
   household: law passed, local rules updated, permit issued, construction,
   move-in, with typical durations from the lag assumptions. It links the
   introduction to the model's timing parameters.

If time allows only three, build 2, 3, and 4. Together they explain the
model, the result, and the uncertainty.

## 7. Suggested order of work

1. Before October 7: confirm registration. Before October 14: write to the
   organizers about GPL dependencies and the SBOM source.
2. Add the AI disclosure, replace or carve out the photographs, enable
   Dependabot and CodeQL, and add an offline test command with CI.
3. Fold the consistent series into targets, delete the ACS forecast path,
   and switch the app to the new series.
4. Add permits data and fix the outcome definition.
5. Build the accounting model for one reform end to end for all states, with
   stated ranges, then repeat for the other two.
6. Rebuild the dashboard around a state overview, a reforms view with
   exposure and assumptions, and one comparison graphic (visuals 2, 3, 4).
7. Verify the evidence links and re-express extracted effects per eligible
   home per year.
8. Draft the three written deliverables against their page limits.

## Sources consulted

- Challenge handbook: https://housingchallenge.turnout.rocks/handbook.html
- Official rules: https://housingchallenge.turnout.rocks/rules.html
- All other statements are based on files in this repository.
