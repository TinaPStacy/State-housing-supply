<script lang="ts">
  import { onMount } from 'svelte';
  import { base } from '$app/paths';
  import { states } from '$lib/model';
  import Neighborhood from '$lib/Neighborhood.svelte';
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
<svelte:head><title>More homes. More possibilities. | State Housing Supply</title></svelte:head>
<main id="main" class="scroll_story">
  <div class="story_toolbar">
    <span>THE HOUSING STORY · 2 MINUTES</span>
    <a href={`${base}/dashboard/?state=${state_fips}`}>Skip to dashboard ↗</a>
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
      <p class="eyebrow">01 · WHY HOMES MATTER</p>
      <h1>More homes. More possibilities.</h1>
      <p>A shorter commute. Family nearby. Enough left after housing
        costs. More homes in places people want to live can expand
        those choices.</p>
      <p class="small">Housing supply is one contributor to affordability,
        alongside incomes and other policies.</p>
      <a href="#permission">Follow the housing story ↓</a>
    </div>
  </section>
  <section id="permission" class="lot_story"
    aria-label="Three ways to add housing">
    <div class="lot_visual"><Neighborhood {stage} /></div>
    <div class="lot_steps">
      <div data-stage="0" class="scene_copy">
        <p class="eyebrow">02 · MORE THAN ONE WAY TO ADD HOMES</p>
        <h2>One neighborhood. Different possibilities.</h2>
        <p>Start with nine lots: eight homes and a parking site near transit.
          Explore three ways rules can make room for housing. Each example
          starts fresh from this same neighborhood.</p>
      </div>
      <div data-stage="1" class="scene_copy">
        <p class="eyebrow">MISSING MIDDLE</p>
        <h2>More homes on one lot.</h2>
        <p>Allow a house to become several homes, through conversion or
          rebuilding. Here, four homes replace one, adding three.
          The lot does not need to be split.</p>
      </div>
      <div data-stage="2" class="scene_copy">
        <p class="eyebrow">TRANSIT-ORIENTED DENSITY</p>
        <h2>More neighbors near transit.</h2>
        <p>Allow an apartment building near a transit stop. In this example,
          eight homes replace one, adding seven. Height and other rules
          must allow a workable building.</p>
      </div>
      <div data-stage="3" class="scene_copy">
        <p class="eyebrow">PARKING REFORM</p>
        <h2>Room for homes, not just cars.</h2>
        <p>Removing parking minimums can free space otherwise required
          for parking. Here, that space holds four homes. Housing must
          already be allowed, and builders can still provide parking.</p>
        <p class="small">Other routes include backyard cottages, parcel
          splits, commercial conversions, and building on vacant land.</p>
      </div>
    </div>
  </section>
  <section class="story_scene">
    <div class="time_visual" aria-label="Rules, projects, completed homes">
      <span>Rules take effect</span><b>↓</b>
      <span>Projects develop</span><b>↓</b><span>Homes become available</span>
    </div>
    <div class="scene_copy">
      <p class="eyebrow">03 · DEVELOPMENT TAKES TIME</p>
      <h2>Change arrives gradually.</h2>
      <p>Financing, approvals, and construction take time. Some projects
        never finish. A reform's effects may take years to appear,
        and an urban example will not fit every rural community.</p>
    </div>
  </section>
  <section class="story_scene">
    <figure>
      <svg class="comparison_chart" viewBox="0 0 520 350" role="img"
        aria-label="Illustration of a baseline and a higher reform path">
        <title>The gap is the additional housing</title>
        <desc>Both paths start at the same stock. The vertical distance
          between their endpoints represents additional homes at the same
          future date. This is a conceptual illustration, not an estimate.</desc>
        <text x="40" y="30">Housing stock</text>
        <path d="M40 55 V285 H430" fill="none" stroke="#718da5" />
        <path d="M40 245 Q220 225 410 195" fill="none"
          stroke="#718da5" stroke-width="4" stroke-dasharray="8 6" />
        <path d="M40 245 Q220 225 410 105" fill="none"
          stroke="var(--accent-dark)" stroke-width="4" />
        <text x="275" y="85">With reform</text>
        <text x="215" y="240">Without new reform</text>
        <path d="M420 105 H432 M426 105 V195 M420 195 H432"
          fill="none" stroke="var(--accent-dark)" stroke-width="2" />
        <text x="442" y="144">Extra</text>
        <text x="442" y="165">homes</text>
        <text x="205" y="325">Time →</text>
      </svg>
      <figcaption>Illustration, not an estimate. No numerical effect implied.</figcaption>
    </figure>
    <div class="scene_copy">
      <p class="eyebrow">04 · COMPARED WITH WHAT?</p>
      <h2>The gap is what matters.</h2>
      <p>Housing can grow without a new reform. We compare two futures
        to ask how many additional homes the reform might deliver.</p>
      <label for="intro_state">Where would you like to explore?</label>
      <select id="intro_state" bind:value={state_fips}>
        {#each states as state}<option value={state.fips}>{state.name}</option>{/each}
      </select>
      <p><a class="primary" href={`${base}/dashboard/?state=${state_fips}`}>
        Explore your state →</a></p>
      <p class="small">Historical data are available. Reform estimates
        are still being developed.</p>
    </div>
  </section>
</main>
