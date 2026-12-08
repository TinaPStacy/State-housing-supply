<script lang="ts">
  import { onMount } from 'svelte';
  import { base } from '$app/paths';
  import { states } from '$lib/model';
  import Neighborhood from '$lib/Neighborhood.svelte';
  import SatelliteScroller from '$lib/SatelliteScroller.svelte';
  import NeighborhoodPhotos from '$lib/NeighborhoodPhotos.svelte';
  import MovingChains from '$lib/MovingChains.svelte';
  let { data } = $props();
  let national_pressure = $derived(data.housing_pressure.find((row: any) =>
    row.state_fips === '00')!);
  let state_fips = $state('42');
  let stage = $state(0);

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
  <title>More homes are possible | State Housing Navigator</title>
</svelte:head>
{#snippet next_section(target: string, title: string)}
  <a class="story_next" href={`#${target}`} aria-label={`Next: ${title}`}>
    Next <span aria-hidden="true">↓</span></a>
{/snippet}
<main id="main" class="scroll_story">
  <div class="story_toolbar">
    <a href={`${base}/dashboard/?state=${state_fips}`}>Skip to your state ↗</a>
  </div>
  <section class="story_scene">
    <figure>
      <img class="opening_photo" src={`${base}/images/family-walking.jpg`}
        alt="A family smiling and jumping together outside apartment buildings" />
      <figcaption>Photo:
        <a href="https://www.pexels.com/photo/4127436/">Gustavo Fring</a>,
        Pexels. Illustrative photo.</figcaption>
    </figure>
    <div class="scene_copy">
      <p class="eyebrow">01 · THE PROBLEM</p>
      <h1>America is short of homes. States can change that.</h1>
      <p class="lead">How much more housing could your state have?</p>
      <p>Estimates of the national housing shortfall vary by method.
        Freddie Mac puts it at
        <a href="https://www.freddiemac.com/research/insight/housing-supply-still-undersupplied">3.7 million</a>.</p>
      <p>While cities and towns set many of the rules that shape what gets
        built, states can set limits on what local rules can restrict, help
        communities plan together, and help housing be built at scale.
        That matters when people live, work, and look for homes across
        city and town lines.</p>
      {@render next_section('housing_gap', 'Why the housing gap matters')}
      <span class="scroll_hint">Or scroll to see more.</span>
    </div>
  </section>
  <section id="housing_gap" class="story_scene">
    <div class="housing_gap_visual">
      <span class="large_stat">{Math.round(+national_pressure.rent_burden_percent)}%</span>
      <p>of renters spend 30% or more of income on housing</p>
      <span class="small">Census American Community Survey, 2024</span>
    </div>
    <div class="scene_copy">
      <p class="eyebrow">02 · WHY IT MATTERS</p>
      <h2>Too few homes means higher costs.</h2>
      <p>When homes are scarce, families pay more, live farther from work,
        or cannot move to where jobs are.
        <a href="https://data.census.gov/table/ACSDT1Y2024.B25070">Census
        rent data</a>.</p>
      {@render next_section('moving_chain_heading', 'Why new housing helps')}
    </div>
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
        <p>California recorded 26,648 ADUs added in 2024 under a broader
          set of policies. <a href={`${base}/methods/#additional-reforms`}>
          See how we use that example</a>.</p>
      </div>
      <div data-stage="5" class="scene_copy">
        <p class="eyebrow">LOWER DEVELOPMENT FEES</p>
        <h2>Lower the cost of getting a project built.</h2>
        <p>Our example cuts fees from $50,000 to $25,000 per home. The
          savings can make a project financially feasible, while communities
          still need to fund infrastructure and services.</p>
        {@render next_section('on_the_ground', 'What the changes look like')}
      </div>
    </div>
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
      <label for="intro_state">Choose a state</label>
      <select id="intro_state" bind:value={state_fips}>
        {#each states as state}<option value={state.fips}>{state.name}</option>{/each}
      </select>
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
  .scroll_hint { margin-left: 0.75rem; font-size: 0.9rem; }
  .scroll_story :global([id]) { scroll-margin-top: 5.5rem; }
  .affordability_next { max-width: 850px; margin: 40px auto;
    padding: 36px 0; }
  .affordability_next h2 { font-size: clamp(28px, 3.5vw, 40px); }
  .affordability_next p { margin-bottom: 28px; }
</style>
