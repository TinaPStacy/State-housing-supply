<svelte:head><title>Methods | State Housing Supply</title></svelte:head>
<main id="main" class="prose">
  <p class="eyebrow">METHODS & ASSUMPTIONS</p>
  <h1>Start with the evidence.</h1>
  <p class="lead">A no-new-policy baseline, three separate reforms,
    and a clear account of what we can estimate.</p>
  <div class="notice">Review update: forecasts have been withdrawn pending
    a revision-consistent Census series. Historical levels are available
    for all 50 states and DC. No policy effect is validated yet.</div>
  <h2>What are we measuring?</h2>
  <p>The public-data implementation uses annual Census ACS housing-unit
    estimates, not USPS addresses. Standard 2020 ACS one-year estimates
    are unavailable and are omitted. We retain actual calendar years in
    all calculations. Housing-unit totals are controlled to Census
    population-estimate vintages. Revisions can affect comparisons.</p>
  <h2>The earlier baseline (withdrawn from the dashboard)</h2>
  <p>We compare a five-observation recent trend with a damped trend using
    historical forecasts three and five years ahead. Damping reduces
    annual trend increments by a factor of 0.9. The simpler trend wins
    when the improvement is less than five percent. Both start at the
    latest observed stock.</p>
  <p>Displayed ranges use the 90th percentile of absolute historical
    forecast errors. These are exploratory error ranges, not calibrated
    prediction intervals or causal confidence intervals. They do not yet
    explicitly model implementation of existing policies.</p>
  <h2>Which reforms?</h2>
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
  <h2>Reading the scenarios</h2>
  <p>Years are counted from implementation, including delivery delays.
    Selecting two reforms compares two separate paths; it does not estimate
    a combined package. Ten-year results remain unavailable until an
    extrapolation method is justified.</p>
  <h2>Limitations</h2>
  <p>We have not completed original causal evaluations, local policy
    exposure mapping, or international transfer calibration. The research
    preview is not a forecast of the effect of any particular legislation.</p>
  <a href="/dashboard/">Return to explorer →</a>
</main>
