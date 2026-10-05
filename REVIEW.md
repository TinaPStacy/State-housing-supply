# Review: State Housing Supply (code, data, approach, app)

Reviewed October 4, 2026, against the working tree (most files are
uncommitted, see item 6). Line numbers refer to files as they stood that day.

## How this review was done

- Read every R script, the targets pipeline, the R tests, all Svelte routes
  and components, the validation and test scripts, the published CSVs, the
  evidence inventory, the methods documents, and the three preview screenshots.
- Recomputed the backtest errors independently from
  `data/cleaned/acs1_history.csv`. The README figures (0.81%, 1.01%, 0.91%,
  1.23%) reproduce exactly.
- Ran `npm test` (3 of 3 pass) and `npm run release:check` (fails as designed).
- Scanned the repository for the Census key outside `.Renviron`. None found.
- **Not run:** the R pipeline, the R tests, the Svelte build, and the
  Playwright tests (no R or Windows browser stack in the review environment).
  Comments on those are from reading the code, not from execution.
- **Not checked:** whether the links in `data/evidence_inventory.csv` resolve
  or say what the inventory says they do.

## Summary

The engineering scaffolding is good for a first day: small documented
functions, a targets pipeline, lockfiles on both sides, a release gate, and
an app that never shows an invented policy number. The status language is
honest throughout.

The main problems are upstream of the code:

1. The outcome series is not a consistent time series, and the two most
   visible movements in the Pennsylvania chart are estimate revisions, not
   construction.
2. Because of that, the backtests, the model choice, and the uncertainty band
   mostly measure revisions. A simpler benchmark beats both candidate models.
3. The scenario timing contract (implementation year fixed at 2025, baseline
   ending in 2029) cannot support the comparisons the app describes.
4. In the app, the story and the dashboard walk the reader through the same
   two charts twice, steps 3 and 4 are the same screen, and 50 of the 51
   selectable states lead to an empty panel.

Priorities are listed at the end.

## 1. Data: the stock series has breaks (high priority)

`B25001_001E` at state level is recorded as `quality_flag = "survey_estimate"`
(`code/R/data.R` line 51). To my knowledge, ACS housing-unit totals are
controlled to the Census Population Estimates Program (PEP) housing-unit
estimates of each vintage, so they are not independent survey estimates, and
each ACS release keeps the vintage it was published with. Please confirm in
the ACS design and methodology documentation. The data are consistent with it:

- The margin of error is 0 for all 51 areas in 2005 and a few hundred units
  afterwards on a base of millions.
- Pennsylvania's annual change is about 20,000 units in normal years, but
  +50,241 in 2010 and +82,407 in 2017, and it is negative in 2012 and 2013.
- Across all areas, the stock falls year on year in 21 states in 2012, 14 in
  2013, 8 in 2010, and 12 between 2019 and 2021. It falls in at most one
  state in every other year since 2014. Physical housing stock does not
  behave this way. These are re-benchmarking and method changes.

Consequences:

- A reader of step 1 ("How has supply changed?") sees two jumps and a dip
  that did not happen on the ground.
- Any synthetic control or trend model on this series fits the breaks.
- The margin of error column is not a usable measure of uncertainty.

Suggestions:

- Use a revision-consistent stock series: PEP housing-unit estimates
  (intercensal for closed decades, latest postcensal vintage for the current
  one), pulled through the Census API. Check API coverage by vintage first.
- Add the Census Building Permits Survey as the flow outcome. The challenge
  brief accepts "housing production or aggregate housing stock", most of the
  studies in the inventory report permits or consents, and
  `permits_to_stock()` already expects permit inputs.
- Whatever the series, flag break years in the data and mark them on the
  chart. Rename the quality flag (for example `controlled_estimate`).
- The 2025 ACS one-year release had no confirmed date as of this review
  (Census advisory), so the 2024 cutoff is current.

## 2. Baseline model and backtests (high priority)

Code: `code/R/baseline.R`.

- **A simpler model wins.** On the same 21 origin and horizon pairs, mean
  absolute percentage errors are:

  | Model | 3 years | 5 years | Pooled |
  | --- | --- | --- | --- |
  | Recent trend (5 observations) | 0.91 | 1.23 | 1.07 |
  | Damped trend (selected) | 0.81 | 1.01 | 0.91 |
  | Average change since 2005 (drift), not in the code | 0.71 | 0.87 | 0.78 |
  | No change, not in the code | 1.13 | 1.89 | 1.49 |

  The comparison set should include the drift and no-change benchmarks. As it
  stands, the selection rule (line 56) picks between two variants of the same
  short-window idea.
- **Errors are dominated by the 2017 break.** Seven of the 21 pairs span
  2017. Their mean error is 1.5% (recent) and 1.7% (damped), against 0.8% and
  0.5% for the other 14. The damped model is better in 12 pairs and worse in
  9. With 21 overlapping forecasts from one state, the 5% tie rule does not
  establish a real difference.
- **Use all states.** The cleaned file already holds 51 areas. Backtesting
  on all of them gives about 1,000 pairs instead of 21 and a selection that
  is not specific to Pennsylvania's history. Lines 24 and 59 hard-code "42".
- **Uncertainty band.** The band is plus or minus 95,377 units for years 1
  to 3 and 125,318 for years 4 and 5 (lines 64 to 70). Projected five-year
  growth is 99,137 units, so the band is wider than the growth it brackets.
  Year 1 carries a three-year error. The lower bound falls from 5,831,548 in
  2027 to 5,819,256 in 2028 while the estimate rises, which shows as a kink
  in the chart. Compute errors for each horizon from 1 to 5.
- **Implication for the product.** Plausible reform effects for one state
  over five years are likely to be smaller than this band. If scenario lines
  are drawn with level bands, every reform will look indistinguishable from
  the baseline. Report the difference from baseline using paired draws (the
  scenario engine already supports this) and show that difference, with its
  own range, as the headline.
- Smaller points: `method` is not validated, so a typo silently returns the
  recent trend (line 14, use `match.arg()`). The window (5) and damping (0.9)
  are fixed constants, not arguments or estimates (lines 8 and 15).
  `implementation_year` has no meaning for a baseline row (line 73).
  `tar_option_set(seed = ...)` has no effect because nothing is random.

## 3. Scenario timing contract (high priority)

- The dashboard sets the implementation year to the last data year plus one,
  that is 2025 (`dashboard/+page.svelte` lines 52 to 60). The site will be
  used in late 2026 or later, so "three and five years after implementation"
  means 2027 and 2029 for a reform that would have had to start last year.
- The baseline is published only to 2029. The app clips series at
  `implementation_year + horizon - 1` (line 40) and the validator looks up
  the baseline at that period (`validate-data.mjs` lines 59 to 67). A reform
  starting in 2027 needs a baseline to 2031, which does not exist, so the
  summary check would fail and the chart would stop early.
- Decide the convention now: either a fixed illustrative start year stated on
  the page, or a baseline that extends to the latest allowed start year plus
  five. The second conflicts with the stated rule that ten-year projections
  are withheld, so it needs a decision, not a code fix.
- The year convention differs by table: in backtests, horizon 5 means origin
  plus 5; in summaries, horizon 5 means implementation year plus 4. Both
  land on 2029 today. Document it in the data contract.

## 4. Scenario and synthetic control code

`code/R/scenarios.R` is careful: dimension checks, joint draws kept aligned,
unsupported areas block aggregation. Notes:

- `permits_to_stock()` applies one completion rate per draw for all years and
  does not lag demolitions. Fine for now, worth stating in the methods file.
- Neither file is part of `_targets.R`, so nothing in the pipeline exercises
  them. That is correct while inputs are uncalibrated, but the README should
  say they are library code only.

`code/R/synthetic_control.R` is an arithmetic check, not yet an estimator:

- It fits on raw levels with no normalization. States and cities differ in
  size by orders of magnitude, so a convex combination will rarely match a
  large treated unit. Index to a base year or use per capita or log changes.
- With more donors than pretreatment periods (the usual case with annual
  data), weights are not identified. The `1e-10` ridge (line 28) picks one
  solution among many and pretreatment fit will look perfect.
- `converged <- TRUE` is hard-coded (line 34). Remove it or wrap `solve.QP`
  in `tryCatch` and report the real status.
- `simplex_weights()` (lines 4 to 9) is never called.
- No placebo or permutation inference, and `pre_period` contiguity is not
  checked. The test (line 28 onward) recovers weights from noise-free data
  that is an exact convex combination, which any solver passes.
- With about 19 annual points and the breaks in section 1, state-level stock
  is a weak outcome for evaluating city-level reforms. The planned local
  panels matter more than refining this function.

## 5. Evidence inventory

- All 13 cases are cities or one canton. The challenge is about state
  reforms. Consider adding state-level cases that I recall as relevant
  (please verify each): Oregon HB 2001, California's ADU laws, SB 9 and
  AB 2097, Washington HB 1110, Montana's 2023 package, plus Minneapolis and
  Houston as well-studied city cases.
- Add columns for authors, title, publication year, and version or access
  date. `operational_date` mixes formats (`2017-09`, `2016`, `1996-2020`), so
  it cannot be parsed. Two rows share one URL.
- I did not open the links. Check each by hand before the page goes public,
  since a wrong citation on an "Evidence" page is costly.
- The app shows the raw `scenario` id (`missing_middle`) as a label.

## 6. Reproducibility and repository

- **Nothing is committed.** `git status` shows the whole pipeline, app, data
  and outputs as untracked. The three commits contain only the skeleton, and
  the remote cannot be fetched. Commit locally now and fix authentication.
- `code/create_manifest.R` runs outside targets, hard-codes
  `access_date = "2026-10-04"` (line 11), and labels every package "CRAN"
  (line 22). Make it a target, and record the retrieval date when a file is
  first written.
- Cached files are trusted on existence alone (`data.R` line 13). The md5
  values in the manifest are never checked. Verify them in `prepare_history()`.
- Add `.gitattributes` (`*.csv -text`) so Git on Windows cannot change line
  endings and invalidate the checksums.
- `data.R` lines 20 to 26 turn every failure (bad key, timeout, missing
  vintage) into the same message. Keep the key out of logs but report the
  HTTP status. There is no retry or timeout.
- The methods file says negative margin-of-error codes are annotations, but
  line 49 converts them to numbers and nothing checks the sign. None occur
  today.
- `publish.R` writes `Sys.Date()` into `release.csv` (line 21), so outputs
  change every day they are rebuilt. It also writes the cleaned data (lines
  32 to 33), which belongs in the cleaning step.
- The renv setup is custom: no `renv/activate.R`, a hand-written `.Rprofile`,
  and `bootstrap.R` installs unpinned packages from CRAN (line 7) before
  restoring. It may work, but a replicator who knows renv will not expect it.
  Use the standard `renv::init()` layout or explain the choice in the README.
- Tests are a single `stopifnot` script outside the pipeline. There are no
  tests for `data.R`, `publish.R`, or `build_baseline()`. Move to testthat and
  add a GitHub Actions workflow that runs the pipeline from cached data, the
  R tests, `npm test`, and the build.
- The SBOM covers npm only (81 components). R packages are in a separate CSV.
  Check whether the challenge expects one SBOM. All npm packages, including
  Playwright and TypeScript, are listed as runtime `dependencies`; move build
  and test tools to `devDependencies`.
- `output/publication` and `code/app/static/data` are identical today, but
  nothing enforces it. Add the comparison to `validate-data.mjs`, or copy at
  build time.
- README: the raw files are converted CSVs, not raw API responses. The folder
  tree omits `code/create_manifest.R`, `.Rprofile`, and `renv/`.
- `AGENTS.md` carries rules for country labels and `wbstats` (lines 33 to 38
  and 42) that do not apply to a US state project and may mislead an agent.
- The challenge window opens October 14. Confirm that the rules allow work
  done before that date.

## 7. The app

### Is the logic sound?

Mostly, for what is live today. The issues are in parts that are switched
off, which means they will appear the day real results arrive.

- **Timing.** See section 3. This is the main logic problem.
- **Steps 3 and 4 are the same screen.** Both reveal the reform panel and the
  table under `stage >= 2` (lines 175 and 254). Only the paragraph of text
  changes. Step 4's text promises "evidence coverage", which nothing shows.
- **"Existing policies in baseline"** (line 207) and "No-new-policy
  projection" overstate a trend extrapolation. The methods page says
  existing policies are not modeled. Use "Trend projection".
- **Missing 2020.** The chart draws a straight line from 2019 to 2021 and
  prints a "2020" tick on the dashboard. Break the line or mark the gap.
- **Selection state.** The uncertainty selector can stay on a reform after it
  is unticked, and the band then disappears with no message. A value such as
  `step=1.5` passes the check on line 72 and renders a blank heading (the
  story page checks for integers, the dashboard does not).
- **Implementation-year select** (lines 192 to 199): the options have no
  explicit `value`. Set `value={year}` so the bound value stays a number and
  the strict comparisons on lines 39 and 50 keep working.
- **Paths.** All links and data fetches are root-absolute (`/dashboard/`,
  `/data/history.csv`). On GitHub Pages under `/State-housing-supply/` every
  link and every CSV request breaks. Use `base` from `$app/paths` and set
  `kit.paths.base`.
- **Release gate.** It passes when `release.csv` says `validated` and six
  summary rows exist. `publish.R` writes that string itself, so the gate is a
  self-declaration. Tie it to something checked, such as required evidence
  fields per scenario and a reviewer name and date.
- **Tests encode the unfinished state** (all three checkboxes disabled, New
  York empty). They will fail when results arrive. That is fine, but there is
  no test yet of the real path: a fixture with scenario rows rendered in a
  test-only build.
- The two page loaders are identical; move them to `+layout.ts`.
  `backtests.csv` is shipped to the site but never shown or linked.

### Is it simple for a reader?

The writing is the strongest part: plain sentences, concrete examples, and
caveats in everyday words. The structure works against it.

- **The reader meets the same content twice.** Story chapters 3 and 4 show
  the history chart and the baseline chart. The dashboard then opens at step
  1 and shows them again with a second narrative strip and a second state
  selector. Let the story end by dropping the reader at the reform step, or
  remove the stepper and make the dashboard a single view.
- **The payoff is empty.** After six chapters and two steps the reader
  reaches three disabled checkboxes and six cells saying "Not yet
  estimated". For the preview, replace that panel with what is known for
  each reform (cases reviewed, what is missing, link to the evidence cards).
- **Too many disclaimers per screen.** The dashboard shows a status pill, a
  research-preview notice, small print under the chart, "Not yet estimated"
  labels, and a footer tag at once. One clear status banner is easier to
  absorb than five.
- **The first chart misleads without help.** With the axis starting near 5.4
  million, 8% growth over 19 years looks steep, and the two visible jumps
  are revisions (section 1). Add a y-axis title, a note that the axis does
  not start at zero, and break markers. A companion chart of homes added per
  year would answer "how has supply changed" more directly.
- **Chart legibility.** Axis text is 13px inside an 880-unit viewBox. In the
  story panel and on phones it renders at roughly 6 to 9px. The legend sits
  outside the SVG and uses text glyphs, and reform entries are told apart by
  color only. The downloaded SVG therefore has no title, legend, source, or
  font. Put those inside the SVG.
- **The tile map.** At panel width the state labels are about 6px and cannot
  be read (see `output/previews/dashboard.png`). It duplicates the dropdown,
  adds 51 tab stops for keyboard users, and 50 tiles lead to an empty panel.
  Remove it until more than one state has content.
- **Terms that need a plain gloss or removal:** "baseline", "calibrated",
  "evidence coverage", "Forecast boundary: 2024", and the raw word
  `baseline` in the values table.
- **Chapter labels drift.** "Start with the homes already here" sits under
  "TIME TO BUILD", and the final menu sits under "LOCAL CONTEXT".
- The "What matters most to you?" choice changes one caption and is then
  dropped. Either carry it forward or cut it to keep the story short.

### Does the functionality match the description?

| README or page claim | What the app does | Match |
| --- | --- | --- |
| Six-chapter introduction, state choice, everyday examples, skip option | Present and working in code | Yes |
| Three takeaways | Listed in chapter 6 | Yes |
| Four dashboard steps reveal history, baseline, policy controls, comparisons | Three distinct screens; steps 3 and 4 are identical | Partly |
| National selector | 51 options, only Pennsylvania has content | Partly |
| "Pennsylvania has the first historical series" (story, chapter 1) | The pipeline already holds all 51 areas; `publish.R` line 11 drops the rest | No |
| "Verified historical series" | Series has known breaks, not flagged | No |
| "Existing policies in baseline" | Trend extrapolation only | No |
| URL persistence | Dashboard: yes. Story: URL updates only on chapter change, not on state or concern change | Partly |
| Export an SVG chart | Works, but exported file lacks title, legend, source | Partly |
| Downloads | History, projections, evidence CSVs linked; backtests not linked | Mostly |
| Missing results shown as not yet estimated; effects not added | Enforced in UI and validator | Yes |
| Empirical release gate | Checks a status string and row presence | Weak |
| Methods page "Return to explorer" | Links to the story homepage | No |
| Empty-state text "once the API connection is ready" | Stale; data are already there | No |

Quick win: publish history for all 51 areas. The data are already cleaned,
and it turns the state selector from 50 dead ends into a working feature.

## 8. Suggested order of work

1. Commit the working tree and fix remote access.
2. Decide the outcome: revision-consistent stock series, permits, or both.
   Rebuild history and mark any remaining breaks.
3. Rerun backtests on all states with drift and no-change benchmarks and
   horizon-specific errors. Then choose the baseline.
4. Settle the implementation-year and horizon convention, and extend the
   data contract and validator to match.
5. Simplify the app: one pass through history and baseline, merge steps 3
   and 4, remove the tile map, publish all-state history, fix base paths,
   put title, legend and source inside the chart.
6. Bring the manifest, checksum verification, and tests into the pipeline and
   add CI.
7. Verify the evidence inventory links and add state-level cases.
8. Only then invest in the synthetic control and calibration code.

## Sources consulted

- Census advisory on 2025 ACS release timing:
  https://www.census.gov/newsroom/press-releases/2026/iphi-acs-media-advisory.html
- All other statements are based on files in this repository.
