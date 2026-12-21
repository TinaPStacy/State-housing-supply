<script lang="ts">
  import { onMount } from 'svelte';
  import { base } from '$app/paths';
  import { goto } from '$app/navigation';
  import { states } from './model';
  import { detect_visitor_state } from './visitor_state';
  import Neighborhood from './Neighborhood.svelte';
  import SatelliteScroller from './SatelliteScroller.svelte';
  import NeighborhoodPhotos from './NeighborhoodPhotos.svelte';
  import MovingChains from './MovingChains.svelte';
  import StateMap from './StateMap.svelte';
  import ReformBars from './ReformBars.svelte';
  import type { TableRow } from './simulation';
  let { chapter, data }: { chapter: number;
    data: Record<string, TableRow[]> } = $props();
  let state_fips = $state('42');
  let stage = $state(0);
  let ready = $state(false);
  let state_chosen = false;
  let manual_stage = -1;
  let steps_element: HTMLElement | undefined = $state();
  const reform_names = ['Starting neighborhood', 'More homes per lot',
    'Homes near transit', 'Parking reform', 'Accessory dwelling units',
    'Lower development fees'];
  const slugs = ['', 'why-supply', 'reforms', 'aerials', 'homes', 'states'];
  const titles = ['America is short of homes. States can change that.',
    'Why would new housing make housing more affordable?',
    'Five ways to make it easier to build homes', 'See the change from above',
    'See what the homes look like', 'How many homes could reform add in your state?'];
  const chapter_url = (index: number) => index === 0
    ? `${base}/` : `${base}/story/${slugs[index]}/`;
  const reform_list = [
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
    ...data.national_benchmark_paths, ...data.pa_benchmark_paths
  ].filter(row => row.setting === 'central' && +row.policy_year === 5));
  let national_reforms = $derived(reform_list.map(reform => {
    const rows = benchmark_rows.filter(row => row.scenario === reform.id);
    return { ...reform, homes: rows.length === states.length
      ? rows.reduce((total, row) => total + +row.additional_net_homes, 0)
      : null };
  }));
  function open_state(fips: string) {
    goto(`${base}/dashboard/?state=${fips}&slide=1`);
  }
  function jump_reform(index: number) {
    manual_stage = index;
    stage = index;
    steps_element?.querySelector(`[data-stage="${index}"]`)
      ?.scrollIntoView({ block: 'center' });
  }
  $effect(() => {
    if (!steps_element) return;
    const observer = new IntersectionObserver(entries => {
      for (const entry of entries) {
        if (entry.isIntersecting) {
          const next = Number((entry.target as HTMLElement).dataset.stage);
          if (manual_stage !== -1 && next !== manual_stage) continue;
          manual_stage = -1;
          stage = next;
        }
      }
    }, { rootMargin: '-35% 0px -35% 0px', threshold: 0 });
    steps_element.querySelectorAll('[data-stage]')
      .forEach(el => observer.observe(el));
    const unlock = () => { manual_stage = -1; };
    window.addEventListener('wheel', unlock, { passive: true });
    window.addEventListener('touchstart', unlock, { passive: true });
    window.addEventListener('keydown', unlock);
    return () => {
      observer.disconnect();
      window.removeEventListener('wheel', unlock);
      window.removeEventListener('touchstart', unlock);
      window.removeEventListener('keydown', unlock);
    };
  });
  onMount(() => {
    ready = true;
    let active = true;
    if (chapter === 5) void detect_visitor_state().then(fips => {
      if (active && !state_chosen && fips) state_fips = fips;
    });
    const hashes: Record<string, number> = {
      '#moving_chain_heading': 1, '#permission': 2, '#reform_design': 2,
      '#on_the_ground': 3, '#street_views': 4, '#your_state': 5,
      '#national_reforms': 5
    };
    const requested = hashes[location.hash];
    if (chapter === 0 && requested !== undefined) {
      goto(chapter_url(requested) + location.hash, { replaceState: true });
    }
    return () => { active = false; };
  });
</script>

<svelte:head>
  <title>{titles[chapter]} | State Housing Navigator</title>
</svelte:head>

{#snippet navigation()}
  <nav class="story_navigation" aria-label="Story pages">
    {#if chapter > 0}
      <a rel="prev" href={chapter_url(chapter - 1)}>← Back</a>
    {:else}
      <span></span>
    {/if}
    <span aria-label={`Page ${chapter + 1} of 6`}>{chapter + 1} / 6</span>
    {#if chapter < 5}
      <a class="primary" rel="next" href={chapter_url(chapter + 1)}
        aria-label={`Next: ${titles[chapter + 1]}`}>Next →</a>
    {:else}
      <a href={`${base}/affordability/`}>Affordability for all →</a>
    {/if}
  </nav>
{/snippet}

<main id="main" class:opening_page={chapter === 0} class="scroll_story">
  {#if chapter === 0}
    <section class="navigator_opening" aria-labelledby="opening_title">
      <div>
        <h1 id="opening_title">America is short of homes.
          States can change that.</h1>
        <p>Freddie Mac estimates that the U.S. needed
          <a href="https://www.freddiemac.com/research/insight/housing-supply-still-undersupplied">
            3.7 million more homes in 2024</a>.</p>
        <p>While cities and towns set many of the rules that shape what gets
          built, states can set limits on local restrictions, help
          communities plan together, and help housing be built at scale.</p>
        <p>Explore how five research-informed housing reforms could help
          close your state’s housing shortage.</p>
      </div>
      <figure>
        <img src={`${base}/images/family-walking.jpg`}
          alt="A family smiling and jumping together outside apartment buildings"
          width="800" height="600" />
        <figcaption>Illustrative photo by
          <a href="https://www.pexels.com/photo/4127436/">Gustavo Fring</a>,
          Pexels.</figcaption>
      </figure>
    </section>
  {:else if chapter === 1}
    <MovingChains heading_level="h1" />
  {:else if chapter === 2}
    <div class="reform_steps_menu" role="group"
      aria-label="Choose a housing reform illustration">
      {#each reform_names as name, index}
        <button disabled={!ready} aria-pressed={stage === index}
          onclick={() => jump_reform(index)}>{name}</button>
      {/each}
    </div>
  <section id="permission" class="lot_story"
    aria-label="Five reforms that can help more homes get built">
    <div class="lot_visual"><Neighborhood {stage} /></div>
    <div class="lot_steps" bind:this={steps_element}>
      <div data-stage="0" class="scene_copy">
        <p class="eyebrow">03 · CHANGING WHAT CAN BE BUILT</p>
        <h1>Five ways to make it easier to build homes</h1>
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
        <a href="#reform_design">Why reform design matters ↓</a>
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
    <h3>Design reforms for greater impact</h3>
    <ul class="design_recommendations">
      <li><strong>More homes per lot:</strong> Allow duplexes, triplexes and
        fourplexes by right across a broad area. Align lot-size, setback and
        building-size rules so those homes can actually fit.</li>
      <li><strong>Homes near transit:</strong> Allow apartments by right
        near frequent transit, with enough height and density to support
        financially feasible projects.</li>
      <li><strong>Parking reform:</strong> Eliminate minimum parking
        requirements, rather than just reduce them. Let builders provide
        parking based on residents' needs.</li>
      <li><strong>Accessory dwelling units:</strong> Allow multiple units
        where feasible, reasonable setbacks and sizes, straightforward
        approvals and no additional parking requirement.</li>
      <li><strong>Development fees:</strong> Reduce or defer fees that make
        housing infeasible, especially for smaller homes. Plan for other
        ways to fund necessary infrastructure and services.</li>
    </ul>
    <p>Across reforms, states can set clear standards, simplify approvals,
      track permits and completed homes, and address remaining barriers.
      These are design recommendations, not separate estimates of each
      provision's effect.</p>
  </section>

  {:else if chapter === 3}
  <section id="on_the_ground" class="satellite_section">
    <p class="eyebrow">04 · CHANGE ON THE GROUND</p>
    <h1>See the change from above</h1>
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
  </section>

  {:else if chapter === 4}
  <section id="street_views" class="satellite_section">
    <h1>See what the homes look like</h1>
    <p>Street-level examples of townhomes, apartments, and a backyard cottage.
      Some show different locations from the aerial views.</p>
    <NeighborhoodPhotos photos={data.neighborhood_photos} />
  </section>

  {:else}
    <section id="your_state" class="choose_state">
      <h1>How many homes could reform add in your state?</h1>
      <p>Select your state on the map to explore its estimated housing gap
        and compare five reforms.</p>
      <StateMap selected="" onchange={open_state} disabled={!ready} expanded />
      <form method="get" action={`${base}/dashboard/`} class="state_entry">
        <label for="intro_state">Choose a state</label>
        <select name="state" id="intro_state" bind:value={state_fips}
          disabled={!ready} onchange={() => { state_chosen = true; }}>
          {#each states as state}
            <option value={state.fips}>{state.name}</option>
          {/each}
        </select>
        <button disabled={!ready} type="submit" class="primary">Explore your state →</button>
      </form>
      <details id="national_reforms">
        <summary>How many more homes could the U.S. add?</summary>
        <p>Central five-year estimates for each reform across the 50 states
          and DC, rounded to the nearest thousand. The same homes may
          appear in more than one scenario.</p>
        <ReformBars rows={national_reforms} round_to={1000} />
        <a href={`${base}/methods/#national-benchmarks`}>Methods &amp; data</a>
      </details>
    </section>
  {/if}
  {@render navigation()}
</main>
<style>
  .opening_page { padding-block: 20px; }
  .navigator_opening { display: grid; align-items: center;
    grid-template-columns: minmax(0, 1fr) minmax(0, 1fr);
    gap: clamp(20px, 4vw, 54px); }
  .navigator_opening h1 { font-size: clamp(30px, 4vw, 53px);
    line-height: 1.08; }
  .navigator_opening img { width: 100%; height: auto;
    max-height: 43svh; object-fit: cover; }
  .story_navigation { display: grid; align-items: center;
    grid-template-columns: 1fr auto 1fr; gap: 12px;
    border-top: 1px solid var(--accent-soft); padding-top: 16px;
    margin-top: 24px; }
  .story_navigation a { min-height: 44px; display: inline-flex;
    align-items: center; justify-content: center; }
  .story_navigation a:first-child { justify-self: start; }
  .story_navigation a:last-child { justify-self: end; }
  .story_navigation span { font-size: 14px; }
  .gap_story { max-width: 68ch; padding: 42px 0; }
  .gap_story h2 { font-size: clamp(24px, 3vw, 36px); }
  .design_recommendations { padding-inline-start: 1.4em; }
  .design_recommendations li { margin-block: 0.65em; }
  .reform_steps_menu { display: flex; flex-wrap: wrap; gap: 6px;
    margin-bottom: 20px; }
  .reform_steps_menu button[aria-pressed='true'] {
    color: white; background: var(--accent-dark); }
  .choose_state { max-width: 850px; margin: auto; }
  .state_entry { display: flex; flex-wrap: wrap; gap: 10px;
    align-items: center; margin: 20px 0; }
  .state_entry select { max-width: 100%; }
  .choose_state details { margin-top: 30px; }
  .scroll_story :global([id]) { scroll-margin-top: 3rem; }
  @media (max-width: 760px) {
    .navigator_opening { grid-template-columns: 1fr; }
    .navigator_opening img { max-height: 28svh; }
  }
  @media (prefers-reduced-motion: reduce) {
    .scroll_story :global(*) { scroll-behavior: auto !important;
      transition-duration: 0s !important; }
  }
</style>
