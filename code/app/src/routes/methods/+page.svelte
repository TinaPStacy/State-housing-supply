<script lang="ts">import { base } from '$app/paths';</script>
<svelte:head><title>Methods | State Housing Navigator</title></svelte:head>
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
  <h2 id="cost-adjusted-shortfalls">Shortfalls in 2000 and 2024</h2>
  <p>We use Census 2000 and ACS 2024 public use microdata to estimate
    how household formation varies with local rents after accounting for
    housing quality, demographics, and state differences. The central case
    compares each area with the 25th percentile rent in similar labor
    markets and assumes 5% nonseasonal vacancy. We also vary the rent
    benchmark, vacancy target, and marital status controls.</p>
  <p>We calculate the gap separately for each Census Public Use Microdata
    Area and add the positive gaps within each state. These areas approximate
    local markets. Vacancies in one area cannot offset a shortage elsewhere.
    We use weighted Census microdata for local stock in 2000 and ACS tables
    for 2024. Where seasonal vacancy is suppressed, we use its share of local
    vacancies from the ACS five-year estimate. Housing counts are reconciled
    to the state totals before estimating gaps.</p>
  <p>A second, statewide approach uses household formation observed in cheaper peers,
    matched by age, sex, and positive income. Where peer samples are too
    small, the range allows for all possible household formation rates in
    those groups. These estimates describe conditional statewide gaps.
    The older annual series uses observed 2000 rates and is shown separately.</p>
  <h2 id="national-benchmarks">State reform comparisons</h2>
  <p>Each reform uses a common state baseline based on recent net housing
    growth. Permit flows use the 2023–2025 Census Building Permits Survey
    monthly totals. Outside Pennsylvania, detached housing is a proxy for
    where missing middle reform could apply. For transit, we estimate the
    share of recently built homes within a half mile of qualifying existing
    rail stops, using Census block points and ACS construction periods.
    We report the share that could not be assigned to a 2020 housing block
    group in the <a href={`${base}/data/national_benchmark_exposure.csv`}>
      input CSV</a>. Local eligibility and the permit response remain scenario
    assumptions. Low, medium, and high transit density vary the permitted floor
    area at the same mapped locations. Effects are compared separately.</p>
  <p>Low and high hold coverage, policy intensity, and timing at their
    central assumptions. Rail uses the São Paulo estimate of 0.817 plus
    or minus 1.96 robust standard errors (0.192), transformed through the
    model. Auckland reports a point estimate for the annual permit path
    used here. Its chart range varies the historical completion rate from
    95% to 99%, as cited in the study. The parking range also varies costs,
    the share affected, and site capacity. Only rail uses confidence bounds
    on the source response. The resulting housing counts remain conditional.</p>
  <h2 id="additional-reforms">ADUs and development fees</h2>
  <p>The accessory dwelling unit (ADU) benchmark allows one ADU of at
    least 600 square feet on an existing single-family lot with no added
    parking requirement. The starting rate is 26,648 ADUs added in 2024
    divided by 8.35 million detached homes in California (ACS 2024
    five-year table B25024). We apply 10%, 25%, or 50% of that observed
    annual rate to each state's estimated detached stock, with a one-year
    ramp before any additions. These fractions account approximately for
    existing rights, differences in demand and feasibility, and units that
    may already exist. They are assumptions. California is assigned zero
    additional homes from the modeled rule because its existing policy is
    treated as part of the baseline. The reference reflects a broader set
    of California rules. It cannot isolate the effect of allowing multiple
    ADUs per lot. <a href="https://dof.ca.gov/wp-content/sites/352/Forecasting/Demographics/Documents/E-1_2025_Press_Release.pdf">
      California Department of Finance</a>.</p>
  <p>The fee scenario cuts an assumed $50,000 development fee in half. The
    $25,000 saving equals 7.1% of a $350,000 project cost per home.
    The model applies this saving to the existing permit flow and varies
    the assumed responsiveness of construction (elasticities of 0.25,
    0.5, and 1). It assumes 95% completion, a 1.5-year completion lag, and
    a 25% offset for construction shifting within the state. The scenario
    assumes that public infrastructure and service capacity are maintained.
    Actual fees and how strongly they affect building vary by jurisdiction.</p>
  <p><a href={`${base}/data/additional_benchmark_parameters.csv`} download>
    Download ADU and development fee assumptions</a>.</p>
  <h2 id="pa-benchmarks">Pennsylvania's five-year comparisons</h2>
  <p>The Pennsylvania comparison now uses a separate, reproducible model
    for five full years, January 2027 through December 2031. Each reform
    is compared with the same baseline. Joint low, central and high cases
    use the response estimate and bounds described above. The
    effects cannot be added to estimate a reform package.</p>
  <p>The central baseline extends average annual net stock changes during
    2023–2025 within Census PEP Vintage 2025. The July 2025 stock is advanced
    1.5 years to January 2027 using that same trend. Alternative growth
    windows are reported separately, so changing reform assumptions does
    not also change the baseline. This trend is a planning comparator,
    not an economic forecast or an inventory of future enacted changes.</p>
  <p>Private permit flow is the 2023–2025 average of complete annual sums
    of Census monthly Building Permits Survey observations, distributed
    through FRED (PABPPRIV, not seasonally adjusted). Monthly sums need not
    equal revised annual BPS totals. They measure gross authorizations;
    PEP changes measure net stock. We do not substitute one for the other.</p>
  <p>Exposure combines ACS 2024 five-year housing types and construction
    periods, 2020 Census housing-block internal points, BTS National Transit
    Map local and regional rail stops, and official Philadelphia and
    Pittsburgh base zoning maps. Rail proximity uses a half-mile radial
    distance, not walking distance. Recent-construction weights use homes
    built since 2010, not observed future permits. Block allocation,
    overlays, bonuses, variances and unreviewed municipalities limit the
    legal interpretation. Housing form alone does not establish zoning.</p>
  <ul>
    <li>Missing middle uses the annual, spillover-adjusted permit path from
      <a href="https://doi.org/10.1016/j.jue.2023.103555">Greenaway-McGrevy
      and Phillips (2023)</a>. Full post-policy years 2017–2021 provide the
      five-year pattern. Rounded values are reconciled to the published
      total. The denominator is initial Auckland regional housing, not
      eligible parcels. Scaling that regional response by the estimated
      changed Pennsylvania housing footprint and a transfer factor is
      an explicit assumption. Auckland's reform was broader.</li>
    <li>Density near rail uses <a
      href="https://doi.org/10.1257/pol.20230542">Anagol, Ferreira and Rexer
      (2026)</a>, published Table 3, column 5: a 0.817 log building-application
      response per permitted floor-area-ratio point (robust standard error
      0.192). The central case assumes a 1.5-point increase and a 50%
      transfer factor. Applying the proportional response to homes assumes
      unchanged homes per project. This is a conditional dose, not a
      parcel-specific estimate of moving every district to FAR 3.</li>
    <li>Parking reform affects project costs and the number of homes
      that fit on a site. The central case assumes half a space saved per
      affected home and $30,000 per avoided space, about $15,000 saved
      on a $350,000 home. <a href="https://doi.org/10.1016/j.landusepol.2019.104053">
      Seattle evidence</a> informs the cost assumption. The elasticity of
      new project starts is assumed to be 1, with a zero-response
      sensitivity in the downloadable calculations.</li>
  </ul>
  <p>We use the state's share of recently built occupied homes in
    multifamily buildings as a proxy for its building mix. In the central
    case, parking rules bind for 75% of multifamily and 25% of other
    construction. Of the respective baseline flows, 20% and 5% receive a
    10% increase in units per project. Those projects are excluded from
    the calculation of additional starts to avoid counting them twice.
    <a href="https://doi.org/10.1080/01944363.2023.2248093">Evidence from
      Champaign</a> motivates the capacity channel. The study reflects a
    local policy package and does not identify these state assumptions.</p>
  <p>The low case retains the former cost-only estimate. The high case
    assumes higher parking costs, more saved spaces, and a larger capacity
    response. The model does not separately count building conversions.
    The housing mix does not identify actual parking requirements or
    distinguish city, suburban and rural ordinances.
    <a href={`${base}/data/parking_benchmark_parameters.csv`}>Parking
      assumptions</a> · <a href={`${base}/data/parking_recent_housing_mix.csv`}>
      State housing mix</a> · <a href="https://escholarship.org/uc/item/7kp8x4fq">
      UC research synthesis</a> · <a href="https://grattan.edu.au/report/wasted-space-axe-car-parking-rules-to-ease-the-housing-crisis/">
      Grattan Institute report</a>.</p>
  <p>Central cases assign half of the unreviewed footprint to changed
    development rights, with zero and full alternatives. The central
    response-transfer factor for density reforms is 50%, tested from
    zero to 100%. These midpoints are planning choices, not data estimates.
    Missing middle assumes a one-year permit-to-completion lag, 97%
    completion and one incremental loss per four completed homes. Transit
    density assumes two years, 95% completion, 10% incremental losses and
    a 25% within-state construction offset. Parking assumes 1.5 years, 95%
    completion, no additional replacement losses and a 25% offset.</p>
  <p>Permits arrive uniformly within each year. Completed cohorts determine
    additions at each year end. Replacement losses are additional to
    baseline losses. A construction offset means activity shifted from
    elsewhere in the state, not displacement of residents. Missing middle's
    central case applies no second offset because the Auckland estimate
    already adjusts for regional spillovers.</p>
  <p>One-at-a-time sensitivities identify influential assumptions. A separate
    calculation varies the São Paulo coefficient by 1.96 robust standard
    errors while holding other inputs central. That source-coefficient
    interval excludes transfer and other model uncertainty. These
    comparisons do not estimate rents, household displacement, welfare or
    the effects of a particular bill.</p>
  <p>Downloads:
    <a href={`${base}/data/pa_benchmark_evidence.json`}>evidence and parameters
      JSON</a>,
    <a href={`${base}/data/pa_benchmark_parameters.csv`}>parameter CSV</a>,
    <a href={`${base}/data/pa_benchmark_paths.csv`}>annual paths</a>,
    <a href={`${base}/data/pa_benchmark_sensitivity.csv`}>assumption
      sensitivities</a>, and
    <a href={`${base}/data/pa_source_coefficient_sensitivity.csv`}>source
      coefficient sensitivity</a>.</p>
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
      transit stops. The Pennsylvania model uses mapped rail proximity and
      explicitly incomplete base-zoning proxies.</li>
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
  <details id="simulations">
  <summary>Model development history and earlier simulator</summary>
  <h2>How the exploratory simulations work</h2>
  <p>The earlier simulator uses the exploratory assumptions below.</p>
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
  </details>
  <h2>AI assistance</h2>
  <p>Equicity Research used AI tools, including OpenAI Codex, to assist
    with coding, literature searches, data preparation, and drafting.
    Data sources, model assumptions, and validation checks are documented
    in the project's reproducibility materials.</p>
  <h2 id="validation">Validation and reproducibility</h2>
  <p>The automated model checks cover zero policy effects, completion timing,
    and construction shifting within a state. The national comparison sums
    the state estimates and credits additions only up to each state’s gap.
    Browser checks confirm that the statewide results and annual bars use
    the published data. These checks establish that the calculations behave
    as intended. Uncertainty in transferring effects across markets remains.</p>
  <p><a href="https://github.com/TinaPStacy/State-housing-supply/tree/main/code/tests">
    R checks</a> · <a href="https://github.com/TinaPStacy/State-housing-supply/actions">
    GitHub workflow results</a> ·
    <a href="https://github.com/TinaPStacy/State-housing-supply/blob/main/output/national/README.md">
      Reproduction instructions</a>.</p>
  <h2>Limitations</h2>
  <p>We have not completed original causal evaluations, local policy
    exposure mapping, or international transfer calibration. The scenarios
    illustrate possible outcomes under stated assumptions.
    Local null and negative findings remain in the evidence inventory;
    these three reference cases are not a pooled estimate or a systematic
    measure of typical reform effects.</p>
  <a href={`${base}/dashboard/`}>Explore your state →</a>
  <section aria-labelledby="about-equicity">
    <h2 id="about-equicity">About EquiCity Research</h2>
    <p>EquiCity Research is a woman-owned research and consulting practice
      founded by Christina Plerhoples Stacy, PhD. The firm uses data and
      policy research to help communities address challenges in housing,
      land use, transportation, and economic development.</p>
    <p><a href="https://equicity-research.goldensquid4096.chatgpt.site/">
      Visit EquiCity Research</a>.</p>
    <p><strong>Christina Plerhoples Stacy, PhD</strong><br />
      Founder and Principal<br />
      <a href="mailto:equicityresearch@gmail.com">equicityresearch@gmail.com</a>
    </p>
  </section>
</main>
