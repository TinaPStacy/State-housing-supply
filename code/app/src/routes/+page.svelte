<script lang="ts">
  import { base } from '$app/paths';
  import { onMount, tick } from 'svelte';
  import Chart from '$lib/Chart.svelte';
  import { states, format_number } from '$lib/model';
  import type { HistoryRow } from '$lib/model';
  let { data } = $props();
  let slide = $state(0);
  let state_fips = $state('42');
  let concern = $state('work');
  let ready = $state(false);
  let heading: HTMLHeadingElement;
  const titles = ['A home that fits your life.', 'More homes take time.',
    'Place matters.', 'Choose your next question.'];
  const stories = {
    work: { name: 'Maya wants to live closer to work.',
      text: 'Maya is a nurse who would like a shorter trip home after a late shift. More homes near the hospital could give her more places to look, if they fit her budget.' },
    family: { name: 'Elena wants to stay near family.',
      text: 'Elena wants a smaller home near her grandchildren. A neighborhood with apartments as well as larger houses could let her downsize without moving away.' },
    cost: { name: 'Sam needs room in the budget.',
      text: 'Sam is looking for a first apartment. More available homes could mean more options and less competition, although new supply alone cannot guarantee a rent Sam can afford.' }
  };
  let story = $derived(stories[concern as keyof typeof stories]);
  let state_name = $derived(states.find(row => row.fips === state_fips)?.name);
  let history: HistoryRow[] = $derived((data.history ?? []).filter(
    (row: any) => row.state_fips === state_fips).map((row: any) => ({
      ...row, period: +row.period, value: +row.value
    })));
  let dashboard_url = $derived(`${base}/dashboard/?state=${state_fips}`);
  async function go_to_slide(index: number) {
    slide = index;
    await tick();
    heading?.focus({ preventScroll: true });
  }
  onMount(() => {
    const query = new URLSearchParams(location.search);
    if (states.some(row => row.fips === query.get('state'))) {
      state_fips = query.get('state')!;
    }
    const requested = Number(query.get('slide'));
    if (Number.isInteger(requested) && requested >= 0 && requested <= 3) {
      slide = requested;
    }
    if (query.get('concern') && query.get('concern')! in stories) {
      concern = query.get('concern')!;
    }
    ready = true;
  });
  $effect(() => {
    if (!ready) return;
    const query = new URLSearchParams({ state: state_fips,
      slide: String(slide), concern });
    window.history.replaceState(null, '', `?${query}`);
  });
</script>

<svelte:head>
  <title>Homes and everyday choices | State Housing Supply</title>
  <meta name="description" content="A two-minute introduction to housing
    choices, development time, and local context." />
</svelte:head>
<main id="main" class="story_main">
  <div class="story_top">
    <span class="eyebrow">THE HOUSING STORY · ABOUT 2 MINUTES</span>
    <a href={`${dashboard_url}&view=reforms`}>Skip to dashboard ↗</a>
  </div>
  <nav class="story_progress" aria-label="Introduction chapters">
    {#each titles as title, index}
      <button disabled={!ready} class:active={slide === index}
        aria-current={slide === index ? 'step' : undefined}
        aria-label={`Chapter ${index + 1}: ${title}`}
        onclick={() => go_to_slide(index)}><span>{index + 1}</span></button>
    {/each}
  </nav>
  <div class="story_grid">
    <section class="story_copy">
      <p class="eyebrow">{slide + 1} / 4 ·
        {['MORE CHOICES', 'TIME TO BUILD', 'LOCAL CONTEXT', 'EXPLORE'][slide]}</p>
      <h1 bind:this={heading} tabindex="-1">{titles[slide]}</h1>
      {#if slide === 0}
        <p class="story_lead">A shorter commute. Family nearby.
          Enough left over after rent.</p>
        <p>More housing can expand people's choices. State policy can
          help make room for homes, but affordability also depends on
          incomes, location, and housing assistance.</p>
        <fieldset class="concerns"><legend>Meet an illustrative household</legend>
          <button class:active={concern === 'work'}
            onclick={() => concern = 'work'}>Maya: near work</button>
          <button class:active={concern === 'family'}
            onclick={() => concern = 'family'}>Elena: near family</button>
          <button class:active={concern === 'cost'}
            onclick={() => concern = 'cost'}>Sam: a first apartment</button>
        </fieldset>
        <label for="intro_state">Where would you like to explore?</label>
        <select id="intro_state" bind:value={state_fips} disabled={!ready}>
          {#each states as state}<option value={state.fips}>{state.name}</option>{/each}
        </select>
      {:else if slide === 1}
        <p class="story_lead">A new rule is the beginning, not a completed home.</p>
        <p>Projects need financing, approval, and construction. We aim to
          compare how many extra homes a reform could deliver after three
          and five years, against a future without that new reform.</p>
        <p>Start with {state_name}'s housing estimates. These counts include
          occupied and vacant homes. They do not measure affordability.</p>
        <p class="small">The chart shows changes in estimated housing stock.
          Forecasts and reform effects remain under validation.</p>
      {:else if slide === 2}
        <p class="story_lead">The same policy can have different effects.</p>
        <p>Allowing more homes on a lot, more density near transit, or less
          required parking can remove obstacles. Demand and infrastructure
          still shape what gets built.</p>
        <p>A finding from a city should not automatically become a forecast
          for a rural area. We match evidence to local conditions.</p>
        <p class="small">For {story.name.split(' ')[0]}, permission to build
          is only useful if homes become available where they want to live.</p>
      {:else}
        <p class="story_lead">Bring three ideas to the data.</p>
        <ol class="takeaways">
          <li><strong>More homes can expand choices.</strong></li>
          <li><strong>Development takes time.</strong></li>
          <li><strong>Local conditions matter.</strong></li>
        </ol>
        <p>What would you like to explore in <strong>{state_name}</strong>?</p>
        <div class="adventures">
          <a href={`${dashboard_url}&view=overview`}>See the housing estimates →</a>
          <a href={`${dashboard_url}&view=reforms`}>What do we know about reforms? →</a>
          <a href={`${base}/evidence/`}>Read the research →</a>
        </div>
      {/if}
    </section>
    <section class="story_visual" aria-label="Visual explanation">
      {#if slide === 0 || slide === 2}
        <figure class="story_photo">
          <img src={slide === 0 ? `${base}/images/philadelphia.jpg` :
            `${base}/images/pittsburgh.jpg`}
            alt={slide === 0 ? 'Row houses along a Philadelphia street' :
              'Colorful homes in a Pittsburgh neighborhood'} />
          <figcaption>Illustrative neighborhood photo, not a story location.
            Photo: <a href={slide === 0 ?
              'https://unsplash.com/photos/P9BpA92UcxY' :
              'https://unsplash.com/photos/0bApZ0Yag0I'}>
              {slide === 0 ? 'E. Vitka' : 'Zhen Yao'} / Unsplash</a>.
          </figcaption>
        </figure>
        <div class="visual_caption" aria-live="polite">
          {#if slide === 0}
            <p class="eyebrow">FICTIONAL EXAMPLE · NOT A TESTIMONIAL</p>
            <h2>{story.name}</h2><p>{story.text}</p>
          {:else}
            <h2>More than one kind of neighborhood.</h2>
            <p>City neighborhoods, suburbs, and rural communities need
              evidence that fits their housing markets.</p>
          {/if}
        </div>
      {:else if slide === 1}
        <p class="eyebrow">{state_name?.toUpperCase()} · HOUSING UNITS</p>
        {#if history.length}
          <div class="big_stat">{format_number(history.at(-1)!.value)}</div>
          <p class="small">Census estimate for {history.at(-1)!.period}.</p>
          <Chart {history} projections={[]} state_name={state_name ?? ''} />
        {/if}
        <div class="delivery_steps"><span>Rules take effect</span>
          <span>Projects develop</span><span>Homes are completed</span></div>
      {:else}
        <div class="path_preview">
          <div><b>01</b><span>Explore your state<small>Historical housing levels</small></span></div>
          <div><b>02</b><span>Review three reforms<small>What the evidence tells us</small></span></div>
          <div><b>03</b><span>Compare extra homes<small>Available after validation</small></span></div>
        </div>
        <div class="notice">Historical data are available for every state.
          Reform estimates are still being developed.</div>
      {/if}
    </section>
  </div>
  <div class="story_navigation">
    <button disabled={!ready || slide === 0}
      onclick={() => go_to_slide(slide - 1)}>← Back</button>
    <span>{slide + 1} of 4</span>
    {#if slide < 3}<button class="primary" disabled={!ready}
      onclick={() => go_to_slide(slide + 1)}>Continue →</button>
    {:else}<a class="primary" href={`${dashboard_url}&view=reforms`}>
      Explore reforms →</a>{/if}
  </div>
  <details class="story_sources"><summary>Sources, stories, and photos</summary>
    <p>Maya, Elena, and Sam are fictional examples, not interview subjects.
      Photos show neighborhoods, not their homes. The tool estimates housing
      supply, not household wellbeing or rent changes.</p>
    <a href="https://unsplash.com/license">Photo license</a> ·
    <a href="https://www.philadelphiafed.org/community-development/housing-and-neighborhoods/supply-shock-versus-demand-shock-the-local-effects-of-new-housing-in-low-income-areas">
      Research on supply and rents</a> · <a href={`${base}/methods/`}>Methods</a>
  </details>
</main>
