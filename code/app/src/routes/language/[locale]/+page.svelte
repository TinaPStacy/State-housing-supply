<script lang="ts">
  import { onMount } from 'svelte';
  import { base } from '$app/paths';
  import { states, format_number } from '$lib/model';
  import { detect_visitor_state } from '$lib/visitor_state';
  import { guides } from '$lib/language_guides';
  import ReformBars from '$lib/ReformBars.svelte';
  let { data } = $props();
  let guide = $derived(guides[data.locale as keyof typeof guides]);
  let state_fips = $state('42');
  let ready = $state(false);
  let state_chosen = false;
  onMount(() => {
    ready = true;
    let active = true;
    void detect_visitor_state().then(fips => {
      if (active && !state_chosen && fips) state_fips = fips;
    });
    return () => { active = false; };
  });
  const slugs = ['why-supply', 'reforms', 'aerials', 'homes'];
  const reform_ids = ['missing_middle', 'transit_density', 'parking',
    'adu', 'development_fees'];
  const colors = ['var(--reform-missing-middle)', 'var(--reform-transit)',
    'var(--reform-parking)', '#6a8f78', '#b48857'];
  let gap = $derived(data.tables.national_shortfalls.find(row =>
    row.state_fips === state_fips && row.year === '2024' &&
    row.specification === 'demographic_controls' &&
    +row.rent_percentile === 25 && +row.vacancy_target === 0.05));
  let rows = $derived(reform_ids.map((id, index) => {
    const paths = state_fips === '42' ? data.tables.pa_benchmark_paths
      : data.tables.national_benchmark_paths;
    const row = paths.find(row => row.state_fips === state_fips &&
      row.scenario === id && row.setting === 'central' &&
      +row.policy_year === 5);
    return { label: guide.labels[index], color: colors[index],
      homes: row ? +row.additional_net_homes : null };
  }));
</script>
<svelte:head><title>{guide.title}</title></svelte:head>
<main id="main" class="prose language_guide" lang={data.locale}>
  <h1>{guide.title}</h1>
  <p class="notice">{guide.note}</p>
  <h2>{guide.intro}</h2>
  <p>{guide.lead}</p>
  {#each guide.chapters as chapter, index}
    <section>
      <h2>{chapter.title}</h2>
      <p>{chapter.body}</p>
      {#if index === 1}
        <h3>{guide.design_title}</h3>
        <ul>
          {#each guide.design_recommendations as recommendation}
            <li>{recommendation}</li>
          {/each}
        </ul>
        <p>{guide.design_note}</p>
      {/if}
      <a href={`${base}/story/${slugs[index]}/`}>{guide.english}</a>
    </section>
  {/each}
  <section aria-labelledby="translated_state">
    <h2 id="translated_state">{guide.state_title}</h2>
    <label for="translated_state_select">{guide.state_label}</label>
    <select id="translated_state_select" bind:value={state_fips}
      disabled={!ready} onchange={() => { state_chosen = true; }}>
      {#each states as item}
        <option value={item.fips} lang="en">{item.name}</option>
      {/each}
    </select>
    <div aria-live="polite" aria-atomic="true">
      <p>{guide.gap}: <strong>{gap ? format_number(+gap.shortfall) : '—'}</strong></p>
      <p>{guide.chart}</p>
      <ReformBars {rows} />
    </div>
    <p>{guide.overlap}</p>
    <a class="primary" href={`${base}/dashboard/?state=${state_fips}&slide=1`}>
      {guide.detail} →</a>
  </section>
  <p><a href={`${base}/affordability/`}>{guide.beyond} →</a></p>
</main>
<style>
  select { margin: 8px 0; max-width: 100%; }
  section { margin-bottom: 26px; }
</style>
