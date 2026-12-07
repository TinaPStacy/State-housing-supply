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
<main id="main" class="scroll_story">
  <div class="story_toolbar">
    <span>ABOUT 3 MINUTES</span>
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
      <p>Estimates of the national shortfall range from 1.2 million to
        4.7 million homes. Freddie Mac puts it at
        <a href="https://www.freddiemac.com/research/insight/housing-supply-still-undersupplied">3.7 million</a>.</p>
      <p>State rules decide much of what can be built. Changing them is
        one of the most direct ways to get more homes.</p>
      <a href="#moving_chain_heading">Why would more homes help? ↓</a>
      <p class="small"><a href={`${base}/affordability/`}>What else is
        needed to make housing affordable to everyone?</a></p>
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
    </div>
  </section>
  <MovingChains />
  <section id="permission" class="lot_story"
    aria-label="Three reforms that allow more homes">
    <div class="lot_visual"><Neighborhood {stage} /></div>
    <div class="lot_steps">
      <div data-stage="0" class="scene_copy">
        <p class="eyebrow">03 · CHANGING WHAT CAN BE BUILT</p>
        <h2>Three reforms that allow more homes.</h2>
        <p>Start with nine lots: eight houses and a parking lot near
          transit. Each reform below changes what can be built.</p>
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
    </div>
  </section>
  <section id="on_the_ground" class="satellite_section">
    <p class="eyebrow">04 · CHANGE ON THE GROUND</p>
    <h2>See the change from above.</h2>
    <p>Aerial photos of six neighborhoods, grouped by reform. Scroll to move
      through the years, or jump to a reform or place. These views
      illustrate development, rather than isolate a reform’s causal effect.</p>
    <SatelliteScroller sites={data.satellite_sites}
      story={data.satellite_story} />
    <NeighborhoodPhotos photos={data.neighborhood_photos} />
  </section>
  <section class="story_scene">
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
    </div>
  </section>
  <section class="affordability_next">
    <p class="eyebrow">06 · BEYOND SUPPLY</p>
    <h2>How do we make housing affordable to all households?</h2>
    <p>More homes are part of the answer. Public and assisted housing,
      lower construction and operating costs, stronger household incomes,
      and better financing matter too.</p>
    <a class="primary" href={`${base}/affordability/`}>What else do we need? →</a>
  </section>
</main>
<style>
  .affordability_next { max-width: 850px; margin: 40px auto;
    padding: 36px 0; }
  .affordability_next h2 { font-size: clamp(28px, 3.5vw, 40px); }
  .affordability_next p { margin-bottom: 28px; }
</style>
