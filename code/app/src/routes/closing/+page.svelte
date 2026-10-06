<script lang="ts">
  import { onMount } from 'svelte';
  import { base } from '$app/paths';
  import { states } from '$lib/model';
  import StateMap from '$lib/StateMap.svelte';
  let state_fips = $state('42');
  onMount(() => {
    const requested = new URLSearchParams(location.search).get('state');
    if (states.some(row => row.fips === requested)) state_fips = requested!;
  });
</script>
<svelte:head><title>More places to call home | State Housing Supply</title></svelte:head>
<main id="main" class="closing_story">
  <p class="eyebrow">LOOKING AHEAD</p>
  <h1>More places to call home.</h1>
  <p class="lead">A country with more housing choices can give people more
    freedom to live near work, stay close to family, and put down roots.</p>
  <svg viewBox="0 0 640 160" aria-hidden="true" class="closing_homes">
    {#each [0, 1, 2, 3, 4, 5] as home}
      <g transform={`translate(${home * 105 + 12},${home % 2 ? 10 : 40})`}>
        <path d="M0 40 L40 5 L80 40 V110 H0 Z"
          fill={home % 2 ? 'var(--accent)' : 'var(--secondary)'} />
        <rect x="30" y="70" width="20" height="40" fill="var(--page-bg)" />
        <rect x="12" y="48" width="15" height="15" fill="var(--page-bg)" />
        <rect x="53" y="48" width="15" height="15" fill="var(--page-bg)" />
      </g>
    {/each}
  </svg>
  <p>There is no single path for every state. Well-designed reforms can
    create room for more homes, but results depend on local conditions
    and follow-through. Evidence helps us choose, learn, and improve.</p>
  <p class="small">This research preview shows housing trends and a national
    reference. State reform impacts are still being estimated.</p>
  <section class="closing_explore" aria-labelledby="explore_heading">
    <div>
      <h2 id="explore_heading">Where would you like to explore next?</h2>
      <label for="next_state">Choose a state</label>
      <select id="next_state" bind:value={state_fips}>
        {#each states as state}<option value={state.fips}>{state.name}</option>{/each}
      </select>
      <p><a class="primary" href={`${base}/dashboard/?state=${state_fips}`}>
        Explore this state →</a></p>
    </div>
    <StateMap selected={state_fips} onchange={value => state_fips = value} />
  </section>
  <p><a href={`${base}/`}>Return to the housing story</a></p>
</main>
<style>
  .closing_story { max-width: 960px; text-align: center; }
  h1 { font-size: clamp(36px, 5vw, 58px); font-weight: 500; }
  .lead { font-size: 22px; line-height: 1.6; }
  .closing_homes { width: 100%; max-width: 640px; margin: 25px auto; }
  .closing_story > p { max-width: 720px; margin: 22px auto; line-height: 1.7; }
  .closing_explore { display: flex; gap: 35px; flex-wrap: wrap;
    justify-content: center; align-items: center; margin-top: 50px;
    text-align: left; }
  h2 { font-size: 23px; max-width: 320px; font-weight: 500; }
  select { max-width: 100%; }
</style>
