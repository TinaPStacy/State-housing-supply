<script lang="ts">
  import { base } from '$app/paths';
  let { data } = $props();
  const millions = (value: string) => (+value / 1e6).toFixed(2);
</script>
<svelte:head>
  <title>Housing affordable to all households | State Housing Supply</title>
  <meta name="description" content="Beyond supply: deeply affordable homes,
    construction and operating costs, household incomes, and financing." />
</svelte:head>
<main id="main" class="prose affordability_page">
  <p class="eyebrow">THE NEXT STEPS</p>
  <h1>What else do we need to ensure that there is housing affordable
    to all households?</h1>
  <p class="opening">Even if every state adopted all five reforms and each
    delivered its high-case estimate, about <strong>{millions(
    data.summary.remaining)} million homes</strong> of the estimated 2024
    gap would remain after five years in this illustration. To make homes
    affordable to households at all income levels, other policies matter too.</p>
  <p>Our local estimates add up to {millions(data.summary.gap)} million
    homes across the 50 states and DC in 2024. For comparison, Freddie Mac
    estimated 3.7 million in 2024 and Up for Growth estimated 3.78 million
    in 2023. The estimates use different methods.
    <a href="https://www.freddiemac.com/research/insight/housing-supply-still-undersupplied">Freddie Mac</a> ·
    <a href="https://upforgrowth.org/news_insights/2025-hup/">Up for Growth</a>.</p>
  <p>The five high cases sum to {millions(data.summary.high_reform_sum)}
    million additional homes above baseline. Counting additions only up to
    each state's own gap gives {millions(data.summary.credited)} million
    homes, or {Math.round(+data.summary.share * 100)}% of the national gap.
    The same project may benefit from more than one reform. This comparison
    holds the 2024 gap fixed and does not project the shortage in 2031.
    <a href={`${base}/data/national_reform_by_state.csv`} download>
      Download the state calculations</a>.</p>
  <p>More homes can ease competition and improve choices.
    Affordability also depends on household incomes, what it costs to build
    and operate housing, and support for homes the market cannot provide
    at rents people can afford.</p>

  <section aria-labelledby="deep_affordability">
    <h2 id="deep_affordability">Invest in deeply affordable homes</h2>
    <p>Market-rate construction alone is very unlikely to provide homes at
      rents affordable to households with extremely low incomes.</p>
    <p>Leaders should expand and preserve public and assisted housing,
      including public housing and Housing Choice Vouchers, provide rental
      assistance, and fund ongoing maintenance for these deeply affordable
      homes.</p>
    <p class="small">Read: <a href="https://www.huduser.gov/portal/publications/Worst-Case-Housing-Needs-2025-Report-to-Congress.html">
      HUD’s Worst Case Housing Needs (2025)</a> and
      <a href="https://www.urban.org/urban-wire/building-more-homes-isnt-enough-solve-housing-crisis">
      Solari, Stacy, and Chen (2025)</a>.</p>
  </section>

  <section aria-labelledby="construction_costs">
    <h2 id="construction_costs">Make homes less costly to build</h2>
    <p>Leaders should allow safe construction innovations, including modular
      and other off-site methods, reduce material waste, improve access to
      building inputs, and make permitting and inspections more predictable.
      They should invest in apprenticeships and technical training for
      construction
      workers, designers, and inspectors. These changes can improve
      productivity while maintaining safety, quality, and fair pay.</p>
    <p class="small">Read: <a href="https://www.gao.gov/products/gao-27-108037">
      GAO’s housing construction technology assessment (2026)</a>.
      Cost savings depend on the project and implementation.</p>
  </section>

  <section aria-labelledby="operating_costs">
    <h2 id="operating_costs">Keep existing homes affordable to operate</h2>
    <p>Leaders should help housing providers lower operating costs through
      efficiency upgrades, preventive maintenance, risk reduction, and
      insurance solutions. Both assisted and market-rate properties face
      insurance, utilities,
      maintenance, and management costs. Rising insurance premiums can
      strain property budgets.</p>
    <p>Leaders should help address these growing costs by building a stronger
      property-management and maintenance workforce through training,
      career pathways, competitive compensation, and support
      that helps retain staff. An industry survey reports recruitment
      difficulties and burnout. Those pressures can disrupt service and
      add costs, even when total staffing levels are stable.</p>
    <p class="small">Read: <a href="https://www.federalreserve.gov/econres/notes/feds-notes/rising-property-insurance-costs-and-pass-through-to-rents-for-apartment-buildings-20250919.html">
      Hughes and Molloy, Federal Reserve (2025)</a>, and the
      <a href="https://naahq.org/research/industry-trends/holding-line-rental-housing-operators-risk-staffing-and-cash-flow-management">
      NAA and Flex operator survey (2026)</a>. Lower operating costs do not
      automatically translate into lower rents.</p>
  </section>

  <section aria-labelledby="household_stability">
    <h2 id="household_stability">Help households meet basic needs and
      stay housed</h2>
    <p>Leaders should strengthen rental assistance, emergency help, benefits
      access, and eviction prevention. When income does not cover food,
      health care, child care, utilities,
      and rent, households can fall behind through no lack of effort.
      These supports can protect residents and make rental revenue more
      reliable. Stable tenancies also reduce vacancy and turnover costs.</p>
    <p>Income growth among households with higher incomes can also increase
      competition for housing and put upward pressure on prices where supply
      cannot respond. The effects depend on local market conditions.</p>
    <p>Leaders should pursue policies that raise and stabilize incomes for
      households with fewer resources and reduce income inequality.
      A city’s inequality measure can fall simply because residents with
      lower incomes have been displaced. Leaders should judge success by
      whether people can afford homes and remain in their communities.</p>
    <p class="small">Read: <a href="https://www.urban.org/urban-wire/building-more-homes-isnt-enough-solve-housing-crisis">
      Solari, Stacy, and Chen (2025)</a> and
      <a href="https://www.urban.org/urban-wire/income-inequality-good-measure-equity-cities">
      Stacy and Meixell on inequality and inclusion (2019)</a>, and
      <a href="https://www.sciencedirect.com/science/article/pii/S1051137708000223">
        Matlack and Vigdor on inequality and housing affordability (2008)</a>.
    </p>
  </section>

  <section aria-labelledby="financing_gaps">
    <h2 id="financing_gaps">Close financing gaps</h2>
    <p>Leaders should close financing gaps through predevelopment funds,
      patient capital, credit guarantees, grants, and loans with favorable
      terms. A project may be allowed by zoning but still unable to secure
      financing. Leaders should pair public support with clear affordability
      and quality requirements
      and accountability for results. The deepest affordability generally
      requires subsidy, rather than a different loan product alone.</p>
    <p class="small">Read: <a href="https://www.urban.org/research/publication/challenges-facing-small-or-emerging-multifamily-housing-developers-and">
      Theodos, González-Hermoso, and McDaniel (2025)</a>.</p>
  </section>

  <section aria-labelledby="more_builders">
    <h2 id="more_builders">Make room for more people to build and
      operate homes</h2>
    <p>Leaders should make it easier for homeowners adding an accessory
      dwelling unit (ADU), small landlords, community-based and nonprofit
      developers, and larger housing providers to build and operate homes.
      Smaller projects can benefit from
      preapproved plans, practical guidance, construction financing,
      and shared management services. Larger providers may spread some
      construction and operating costs across more homes.</p>
    <p>Leaders should help people without established development businesses
      navigate
      design, permits, lending, and responsible property management.
      Financing and technical assistance can turn permission to build
      into a realistic opportunity.</p>
    <p class="small">Read: <a href="https://www.urban.org/research/publication/increase-housing-supply-focus-adu-financing">
      Goodman on ADU financing (2024)</a> and
      <a href="https://www.urban.org/research/publication/challenges-facing-small-or-emerging-multifamily-housing-developers-and">
      Urban’s research on small and emerging developers (2025)</a>.</p>
  </section>

  <p class="notice">This is a broader policy agenda. The supply simulator
    illustrates housing quantities under selected land-use reforms.
    It does not estimate rents, household affordability, or the effects
    of the additional policies discussed here.</p>
  <p><a href={`${base}/story/why-supply/#moving_chain_heading`}>Revisit how moving chains work</a>
    · <a href={`${base}/dashboard/`}>Explore your state</a></p>
</main>
<style>
  .affordability_page { max-width: 900px; }
  h1 { max-width: 820px; line-height: 1.15; }
  .opening { font-size: 20px; }
  section { margin: 32px 0; padding-bottom: 16px;
    border-bottom: 1px solid var(--secondary); }
  section h2 { margin-top: 0; }
</style>
