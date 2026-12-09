<script lang="ts">
  import { onMount } from 'svelte';
  import { base } from '$app/paths';
  import { equicity_url } from '$lib/site_links';
  import { states } from '$lib/model';
  import Neighborhood from '$lib/Neighborhood.svelte';
  import SatelliteScroller from '$lib/SatelliteScroller.svelte';
  import NeighborhoodPhotos from '$lib/NeighborhoodPhotos.svelte';
  import ReformBars from '$lib/ReformBars.svelte';
  import MovingChains from '$lib/MovingChains.svelte';
  let { data } = $props();
  let national_pressure = $derived(data.housing_pressure.find((row: any) =>
    row.state_fips === '00')!);
  let state_fips = $state('42');
  let stage = $state(0);
  let selected_state = $derived(states.find(state => state.fips === state_fips));
  const reforms = [
    { id: 'missing_middle', label: 'More homes per lot',
      color: 'var(--reform-missing-middle)' },
    { id: 'transit_density', label: 'More homes near rail',
      color: 'var(--reform-transit)' },
    { id: 'parking', label: 'Parking reform',
      color: 'var(--reform-parking)' },
    { id: 'adu', label: 'Accessory dwelling units', color: '#6a8f78' },
    { id: 'development_fees', label: 'Lower development fees',
      color: '#b48857' }
  ];
  let benchmark_rows = $derived([
    ...data.national_benchmark_paths,
    ...data.pa_benchmark_paths
  ].filter(row => row.setting === 'central' && +row.policy_year === 5));
  let state_reforms = $derived(reforms.map(reform => {
    const row = benchmark_rows.find(row =>
      row.state_fips === state_fips && row.scenario === reform.id);
    return { ...reform, homes: row ? +row.additional_net_homes : null };
  }));
  let national_reforms = $derived(reforms.map(reform => {
    const rows = benchmark_rows.filter(row => row.scenario === reform.id);
    return { ...reform, homes: rows.length === states.length
      ? rows.reduce((total, row) => total + +row.additional_net_homes, 0)
      : null };
  }));

  onMount(() => {
    const requested = new URLSearchParams(location.search).get('state');
    if (states.some(row => row.fips === requested)) state_fips = requested!;
    const observer = new IntersectionObserver(entries => {
      for (const entry of entries) {
        if (entry.isIntersecting) {
          stage = Number((entry.target as HTMLElement).dataset.stage);
        }
      }
    }, { rootMargin: '-35% 0px -35% 0px', threshold: 0 });
    document.querySelectorAll('[data-stage]').forEach(el => observer.observe(el));
    return () => observer.disconnect();
  });
</script>
<svelte:head>
  <title>America is short of homes. States can change that. | State Housing Navigator</title>
  <meta name="description" content="Compare five housing reforms and see how
    many additional homes they could help build in your state." />
</svelte:head>
{#snippet next_section(target: string, title: string)}
  <a class="story_next" href={`#${target}`} aria-label={`Next: ${title}`}>
    Next <span aria-hidden="true">↓</span></a>
{/snippet}
<main id="main" class="scroll_story">
  <section class="navigator_opening" aria-labelledby="opening_title">
    <div class="opening_copy">
      <h1 id="opening_title">America is short of homes. States can change that.</h1>
      <p class="lead">Explore how five research-informed housing reforms
        could help close your state’s housing shortage.</p>
      <form class="state_entry" method="get" action={`${base}/dashboard/`}>
        <div>
          <label for="intro_state">Choose a state</label>
          <select id="intro_state" name="state" bind:value={state_fips}>
            {#each states as state}
              <option value={state.fips}>{state.name}</option>
            {/each}
          </select>
        </div>
        <button type="submit" class="primary">Explore your state</button>
      </form>
      <p class="opening_credit">Developed by
        <a href={equicity_url}>EquiCity Research</a>, using published housing
        research and transparent modeling assumptions.</p>
      <a class="story_next" href="#moving_chain_heading">
        How housing reform works <span aria-hidden="true">↓</span></a>
    </div>
    <section class="state_preview" aria-labelledby="state_preview_title">
      <div aria-live="polite" aria-atomic="true">
        <h2 id="state_preview_title">How many more homes could
          {selected_state?.name} add?</h2>
        <p class="chart_context">Estimated additional homes over five years,
          compared with current trends. Central estimates.</p>
        <ReformBars rows={state_reforms} />
      </div>
      <a href={`${base}/dashboard/?state=${state_fips}&slide=1`}>
        Explore {selected_state?.name} →
      </a>
    </section>
    <dl class="opening_stats">
      <div>
        <dt>Estimated US housing shortfall</dt>
        <dd>3.7 million homes</dd>
        <dd class="stat_source">
          <a href="https://www.freddiemac.com/research/insight/housing-supply-still-undersupplied">
            Freddie Mac, 2024</a>
        </dd>
      </div>
      <div>
        <dt>Renters spending at least 30% of income on housing</dt>
        <dd>{Math.round(+national_pressure.rent_burden_percent)}%</dd>
        <dd class="stat_source">
          <a href="https://data.census.gov/table/ACSDT1Y2024.B25070">
            American Community Survey, 2024</a>
        </dd>
      </div>
    </dl>
  </section>
  <section id="national_reforms" class="national_reforms"
    aria-labelledby="national_reforms_title">
    <h2 id="national_reforms_title">What if every state adopted the same
      housing reform?</h2>
    <p class="chart_context">Estimated additional homes over five years,
      compared with current trends. Central estimates for all 50 states
      and DC.</p>
    <ReformBars rows={national_reforms} />
    <p>Each bar sums the additional homes across states for one reform.
      Projects can benefit from several reforms, so adding the bars could
      count the same homes twice.</p>
    <a href={`${base}/methods/#national-benchmarks`}>Methods &amp; data</a>
  </section>
  <MovingChains>
    {@render next_section('permission', 'Five housing reforms')}
  </MovingChains>
  <section id="permission" class="lot_story"
    aria-label="Five reforms that can help more homes get built">
    <div class="lot_visual"><Neighborhood {stage} /></div>
    <div class="lot_steps">
      <div data-stage="0" class="scene_copy">
        <p class="eyebrow">03 · CHANGING WHAT CAN BE BUILT</p>
        <h2>Five ways to make it easier to build homes.</h2>
        <p>Start with nine lots: eight houses and a parking lot near
          transit. These reforms change what can be built or what it costs.</p>
      </div>
      <div data-stage="1" class="scene_copy">
        <p class="eyebrow">MISSING MIDDLE</p>
        <h2>More homes on one lot.</h2>
        <p>Allow two to six homes where only one was allowed. Here, four
          homes replace one.</p>
        <p class="research_example">Auckland, New Zealand: about
          <strong>21,800 more homes permitted</strong> in five years after
          upzoning.
          <a href="https://doi.org/10.1016/j.jue.2023.103555">
            Greenaway-McGrevy &amp; Phillips (2023)</a>.</p>
      </div>
      <div data-stage="2" class="scene_copy">
        <p class="eyebrow">HOMES NEAR TRANSIT</p>
        <h2>Apartments near stations.</h2>
        <p>Allow apartment buildings near transit stops. Here, eight homes
          replace one.</p>
        <p class="research_example">São Paulo, Brazil: a structural model
          estimates <strong>1.6% more housing citywide</strong> from
          rezoning. This is a modeled estimate, not an observed increase.
          <a href="https://doi.org/10.1257/pol.20230542">
            Anagol, Ferreira &amp; Rexer (2026)</a>.</p>
      </div>
      <div data-stage="3" class="scene_copy">
        <p class="eyebrow">PARKING REFORM</p>
        <h2>Homes instead of required parking.</h2>
        <p>Let builders decide how much parking to provide. Here, a parking
          lot becomes four homes.</p>
        <p class="research_example">Historical context, Los Angeles:
          dropping parking rules
          helped turn old downtown buildings into <strong>thousands of
          homes</strong>.
          <a href="https://doi.org/10.1080/01944363.2013.785346">
            Manville (2013)</a>.</p>
      </div>
      <div data-stage="4" class="scene_copy">
        <p class="eyebrow">ACCESSORY DWELLING UNITS</p>
        <h2>A small home beside an existing one.</h2>
        <p>Allow one additional home on a lot with a single-family house.
          It could be a backyard cottage or a converted garage.</p>
        <p>California recorded 26,648 ADUs added in 2024.
          Its rules allow more than one on some lots.
          <a href="#reform_design">See why the rules matter</a>.</p>
      </div>
      <div data-stage="5" class="scene_copy">
        <p class="eyebrow">LOWER DEVELOPMENT FEES</p>
        <h2>Lower the cost of getting a project built.</h2>
        <p>Our example cuts fees from $50,000 to $25,000 per home. The
          savings can make a project financially feasible, while communities
          still need to fund infrastructure and services.</p>
        {@render next_section('reform_design', 'Why reform design matters')}
      </div>
    </div>
  </section>
  <section id="reform_design" class="gap_story"
    aria-labelledby="reform_design_title">
    <h2 id="reform_design_title">How a reform is designed matters</h2>
    <p>Two places can pass reforms with the same name and see very different
      results. Consider accessory dwelling units (ADUs), such as backyard
      cottages or garage conversions. A rule might allow one ADU per lot.
      If it also requires large setbacks (space between the home and the
      property line) or caps the unit at a very small size, fewer lots may
      work and fewer owners may build.</p>
    <p>California saw ADU permitting rise after a series of state reforms
      made it easier to build. State law allows multiple units in certain
      configurations and limits how restrictive local setback and size
      rules can be. <a href="https://www.huduser.gov/portal/periodicals/cityscape/vol25num2/ch5.pdf">
      California permitting study</a> ·
      <a href="https://www.hcd.ca.gov/building-standards/adu/handbook">
      California ADU handbook</a></p>
    <p>The Navigator starts with California’s observed production rate and
      uses a fraction of it to model a rule allowing one ADU without
      requiring another parking space. California’s experience reflects
      several changes together, so the estimate cannot tell us how many
      extra homes a particular setback, size cap, or unit limit would
      produce on its own.
      <a href={`${base}/methods/#additional-reforms`}>See the ADU assumptions</a></p>
    {@render next_section('on_the_ground', 'What the changes look like')}
  </section>
  <section id="on_the_ground" class="satellite_section">
    <p class="eyebrow">04 · CHANGE ON THE GROUND</p>
    <h2>See the change from above.</h2>
    <p>Scroll through the years or jump to a reform. Use the year buttons to
      compare the same view. Gold outlines point to selected building changes.
      In the backyard-home examples, individual projects are difficult to
      identify from above.</p>
    <SatelliteScroller sites={data.satellite_sites} story={data.satellite_story} />
    <div id="portland_fee_example" class="story_scene">
      <div class="housing_gap_visual">
        <span class="large_stat">$25,221</span>
        <p>Average fee exemption per qualifying home</p>
      </div>
      <div class="scene_copy">
        <p class="eyebrow">LOWER DEVELOPMENT FEES · PORTLAND, OREGON</p>
        <h3>A change you can see in project costs.</h3>
        <p>In the first five months of Portland’s temporary exemption,
          265 housing units met the program requirements. The city reports
          the fees waived. Its report does not establish how many of those
          homes would have been built without the exemption.</p>
        <a href="https://www.portland.gov/ppd/documents/report-temporary-sdc-exemptions-housing-aug-15-2025-through-jan-15-2026/download">Read Portland’s report ↗</a>
      </div>
    </div>
    {@render next_section('street_views', 'See what the homes look like')}
  </section>
  <section id="street_views" class="satellite_section">
    <h2>See what the homes look like.</h2>
    <p>Street-level examples of townhomes, apartments, and a backyard cottage.
      Some show different locations from the aerial views.</p>
    <NeighborhoodPhotos photos={data.neighborhood_photos} />
    {@render next_section('your_state', 'Explore your state')}
  </section>
  <section id="your_state" class="story_scene">
    <div class="housing_gap_visual">
      <span class="large_stat">Your state</span>
      <p>Shortfall · reforms · homes added</p>
    </div>
    <div class="scene_copy">
      <p class="eyebrow">05 · WHAT IT MEANS FOR YOUR STATE</p>
      <h2>How many homes could reform add?</h2>
      <p>See your state's shortfall. Then combine reforms and see how many
        homes they could add, and how much of the gap they could close.</p>
      <p><a class="primary" href={`${base}/dashboard/?state=${state_fips}`}>
        Explore your state →</a></p>
      <p class="small">Estimates scale research results to each state using
        stated assumptions. They are not forecasts.</p>
      {@render next_section('beyond_supply', 'Housing affordable to all')}
    </div>
  </section>
  <section id="beyond_supply" class="affordability_next">
    <p class="eyebrow">06 · BEYOND SUPPLY</p>
    <h2>How do we make housing affordable to all households?</h2>
    <p>More homes are part of the answer. Public and assisted housing,
      lower construction and operating costs, stronger household incomes,
      and better financing matter too.</p>
    <a class="primary" href={`${base}/affordability/`}>What else do we need? →</a>
  </section>
</main>
<style>
  .story_next { display: inline-flex; align-items: center; gap: 0.6rem;
    min-height: 44px; margin-top: 1rem; padding: 0.25rem 1rem;
    color: var(--accent-dark); border: 1px solid currentColor;
    border-radius: 1.5rem; font-weight: 600; text-decoration: none; }
  .story_next:hover { background: var(--accent-soft); }
  .navigator_opening { display: grid; align-items: center;
    grid-template-columns: minmax(0, 1fr) minmax(0, 1fr);
    gap: 24px clamp(24px, 4vw, 56px); padding: 8px 0 24px; }
  .opening_copy h1 { font-size: clamp(34px, 5vw, 66px);
    line-height: 1.04; margin-bottom: 14px; }
  .opening_copy .lead { font-size: clamp(17px, 2vw, 21px); }
  .state_entry { display: flex; flex-wrap: wrap; align-items: end;
    gap: 8px 12px; margin-top: 18px; }
  .state_entry label { display: block; font-weight: 600; margin-bottom: 4px; }
  .state_entry select, .state_entry button { min-height: 44px; }
  .state_entry button { cursor: pointer; }
  .opening_credit { font-size: 13px; margin: 12px 0 0; }
  .state_preview { background: var(--accent-soft);
    border-left: 3px solid var(--accent); padding: clamp(16px, 3vw, 30px); }
  .state_preview h2 { margin: 0; }
  .chart_context { margin: 6px 0 0; font-size: 14px; }
  .national_reforms { max-width: 54rem; padding: 30px 0; }
  .national_reforms > p:last-of-type { font-size: 14px; }
  .opening_stats { grid-column: 1 / -1; display: grid;
    grid-template-columns: 1fr 1fr; gap: 12px 26px; margin: 0;
    padding: 15px 0; border-block: 1px solid #ded9eb; }
  .opening_stats > div { display: flex; flex-direction: column; }
  .opening_stats dd { order: -1; margin: 0; color: var(--accent-dark);
    font-size: clamp(24px, 4vw, 38px); }
  .opening_stats .stat_source { order: 1; font-size: 12px; margin-top: 4px; }
  .gap_story { max-width: 68ch; padding: 42px 0; }
  .gap_story h2 { font-size: clamp(24px, 3vw, 36px); }
  @media (max-width: 760px) {
    .navigator_opening { grid-template-columns: minmax(0, 1fr); }
  }
  .scroll_story :global([id]) { scroll-margin-top: 5.5rem; }
  .affordability_next { max-width: 850px; margin: 40px auto;
    padding: 36px 0; }
  .affordability_next h2 { font-size: clamp(28px, 3.5vw, 40px); }
  .affordability_next p { margin-bottom: 28px; }
</style>
