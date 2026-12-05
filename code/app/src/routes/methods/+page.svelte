<script lang="ts">import { base } from '$app/paths';</script>
<svelte:head><title>Methods | State Housing Supply</title></svelte:head>
<main id="main" class="prose">
  <p class="eyebrow">METHODS & ASSUMPTIONS</p>
  <h1>How the estimates are made.</h1>
  <p class="lead">Three steps: measure each state's shortfall, take reform
    effects from places that tried them, and scale those effects to the
    state.</p>
  <div class="notice">Shortfalls use Census data for every state. Reform
    effects are transferred from studies under assumptions you can change.
    They are not validated forecasts.</div>
  <h2 id="shortages">How many homes are missing?</h2>
  <p>Our provisional historical benchmark applies each state's 2000
    household-formation rates in eight age groups to its current age
    population. Potential households are the larger of this estimate
    and observed households. Required homes equal potential households
    divided by one minus the state's 2000 nonseasonal vacancy rate,
    plus current seasonal homes. Shortfall is required minus actual
    homes, with negative values shown as zero.</p>
  <p>Inputs are Census 2000 SF1 (P012, H016, H003, H005) and annual
    ACS one-year tables (B01001, B25007, B25002, B25004), 2010–2024.
    Standard 2020 ACS one-year estimates are unavailable. For display,
    the 2020 shortfall and vacancy-sensitivity bounds are linearly
    interpolated halfway between 2019 and 2021. A hollow point and dashed
    line identify the interpolation; the source download excludes 2020.
    Age populations
    include group quarters. Shading changes the vacancy target by one
    percentage point in either direction, holding other inputs fixed.
    It excludes sampling error and is not a confidence interval. Changes
    in population controls can affect year-to-year movements.</p>
  <p>This benchmark does not establish that 2000 was an adequate market
    or that changes in household formation reflect housing constraints.
    Marriage, preferences and institutional living also matter. A zero
    statewide estimate does not rule out local shortages.</p>
  <p><a href="https://www.freddiemac.com/research/insight/housing-supply-still-undersupplied">
    Freddie Mac's 3.7 million national estimate</a> for the third quarter
    of 2024 uses a different, cost-adjusted household model and vacancy
    target. Our estimates are not a replication or allocation of that
    total. State positive gaps sum to about 5.0 million in 2024 under
    our historical benchmark.</p>
  <h2>What do the comparison lines mean?</h2>
  <p>US-average homes per resident equals total housing divided by total
    population across 50 states and DC. The 90th percentile uses equal
    weights for the 50 states, excludes DC, and interpolates between
    adjacent state rates each year. Both rates are multiplied by the
    selected state's population. Seasonal homes, vacancies, household
    size, and group quarters affect these comparisons.</p>
  <p>Renter cost burden uses ACS 2024 one-year table B25070. It measures
    cash-rent households spending at least 30% of income on rent and
    utilities, excluding households whose ratio cannot be computed.
    These survey estimates are context, not a count of missing homes.</p>
  <h2>What are we measuring?</h2>
  <p>The chart shows changes in Census PEP housing stock estimates, not
    direct counts of construction. These estimates incorporate building
    permits, completion assumptions, manufactured homes, and housing losses.
    We omit the annual change at the 2020 Census boundary.</p>
  <h2>What do the baseline tests establish?</h2>
  <p>We compare no change, drift, recent trend, and damped trend. The latest
    segment has only six annual observations. It cannot rank models at a
    five-year horizon. Archived-release errors also reflect changes in
    Census methods, so they are revision diagnostics, not model-selection
    evidence. No uncertainty interval is validated.</p>
  <h2>From permission to completed homes</h2>
  <p>A transparent accounting model can link eligible properties, the share
    constrained by a rule, take-up, and net homes per project. Translating
    permits into housing requires explicit delivery and completion
    assumptions. These parameters have not yet been calibrated.</p>
  <h2>Which reforms?</h2>
  <p>These reforms match the challenge's policy scenarios and have a research
    base that includes credible causal evaluations of their potential to
    increase housing supply. The strongest causal evidence concerns broader
    density reforms. Evidence for parking reform includes changes in parking
    provision and economic models; its standalone effect on additional homes
    is less firmly established. Local results do not guarantee the same
    effects in every state.</p>
  <ul><li>Missing middle: 2–6 homes on single-family parcels, up to three
    stories, with accommodating setbacks and lot coverage.</li>
    <li>Transit-oriented density: greater permitted density near major
      transit stops. Transit eligibility awaits geographic validation.</li>
    <li>Parking reform: eliminate minimum residential parking requirements.
      Developers may still provide parking.</li></ul>
  <h2>From a local study to a state projection</h2>
  <p>We will match policy exposure and market conditions, estimate local
    contributions, and aggregate them. Urban effects will not automatically
    apply to rural places. Unstudied areas are not assigned zero effects.</p>
  <p>Permits, completed dwellings, net housing stock, and addresses are
    different outcomes. Conversion requires explicit delivery lags,
    completion probabilities, and demolition assumptions.</p>
  <h2>Evidence standards</h2>
  <p>Reforms are screened on design and implementation before outcomes.
    Null and negative results remain eligible. Synthetic-control analyses
    require pretreatment fit, clean comparison areas, placebo checks,
    donor sensitivity, and checks for displacement of construction.</p>
  <h2 id="simulations">How the exploratory simulations work</h2>
  <p>Choose one or more reforms and the share of the state's 2025 housing
    in areas comparable to the research cases (25% by default). This is a
    share of housing in comparable local markets, not the share of rezoned
    parcels, and it is not mapped exposure.</p>
  <p>The baseline extends the average annual net change from 2020 to 2025
    in a straight line. It is an illustrative no-additional-reform
    comparator, not an estimate that separately accounts for economic
    conditions or ongoing implementation of existing reforms.</p>
  <ul>
    <li>Auckland: additional permits equal to 4.11% of 2016 regional stock
      over 2016–2021, from Greenaway-McGrevy and Phillips (2023). We spread
      permits evenly across five years, delay delivery, and apply the
      chosen completion and demolition assumptions. The 95% completion
      setting is the lower end of historical rates cited in the paper.
      The 25% demolition setting illustrates replacing one home with four;
      it is not an estimated local demolition rate. The reform included
      more than missing middle.</li>
    <li>São Paulo: a modeled 1.6% citywide stock gain from Anagol, Ferreira,
      and Rexer (2026). This is an equilibrium package effect, not an
      isolated transit coefficient or a five-year estimate.</li>
    <li>Hägersten, Sweden: Andersson and colleagues (2016) model 1.2%
      less housing with parking requirements. Reversing that comparison
      gives 1 / 0.988 − 1, approximately 1.21% more housing. It is a model
      example, not an observed parking-reform effect.</li>
  </ul>
  <p>For the two equilibrium models, a ten-year linear adjustment after
    the chosen delay is an assumption. It is not a timing estimate from
    either study. Missing-middle permits stop after year five in this
    illustration. None of these references is a calibrated benchmark
    effect for US states.</p>
  <p>Additional net homes = starting stock × comparable-area share ×
    research-reference response × transfer multiplier × net delivery
    factor × (1 − displacement). The net delivery factor is completion
    × (1 − demolition) for permits, and one for stock outcomes. Demolition
    means losses per completed incremental dwelling, not all demolitions.</p>
  <p>Combining reforms: effects are computed separately, then added.
    Reforms that apply in the same places compete for the same land,
    builders and buyers, so each reform after the largest is discounted
    by an overlap assumption (50% by default; 0% adds them in full; 100%
    keeps only the largest). No study estimates this overlap; it is an
    assumption.</p>
  <p>Share of shortfall closed = additional net homes ÷ the state's latest
    estimated shortfall. The two come from different methods, so treat
    the share as a rough scale, not a precise target.</p>
  <p>Controls include a null effect and full displacement. They explore
    sensitivity, not statistical confidence intervals. Ten-year results are
    extrapolations. The CSV download records all inputs and the
    exploratory status.</p>
  <h2>Limitations</h2>
  <p>We have not completed original causal evaluations, local policy
    exposure mapping, or international transfer calibration. The research
    preview is not a forecast of the effect of any particular legislation.
    Local null and negative findings remain in the evidence inventory;
    these three reference cases are not a pooled estimate or a systematic
    measure of typical reform effects.</p>
  <a href={`${base}/dashboard/`}>Explore your state →</a>
</main>
