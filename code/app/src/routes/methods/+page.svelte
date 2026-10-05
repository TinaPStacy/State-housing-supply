<script lang="ts">import { base } from '$app/paths';</script>
<svelte:head><title>Methods | State Housing Supply</title></svelte:head>
<main id="main" class="prose">
  <p class="eyebrow">METHODS & ASSUMPTIONS</p>
  <h1>Start with the evidence.</h1>
  <p class="lead">A no-new-policy baseline, three separate reforms,
    and a clear account of what we can estimate.</p>
  <div class="notice">Consistent housing history is available for every
    state. Baseline candidates and policy effects remain under validation.</div>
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
    a combined package. The comparison horizon is five years.</p>
  <h2>Limitations</h2>
  <p>We have not completed original causal evaluations, local policy
    exposure mapping, or international transfer calibration. The research
    preview is not a forecast of the effect of any particular legislation.</p>
  <a href={`${base}/dashboard/`}>Return to explorer →</a>
</main>
