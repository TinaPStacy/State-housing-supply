<script lang="ts">
  import { onMount } from 'svelte';
  import { base } from '$app/paths';
  import Chart from '$lib/Chart.svelte';
  import { states, scenarios, format_number } from '$lib/model';
  let { data } = $props();
  let state_fips = $state('42');
  let view = $state('overview');
  let ready = $state(false);
  let share_message = $state('');
  let history = $derived(data.history.filter((row: any) =>
    row.state_fips === state_fips).map((row: any) => ({
      ...row, period: +row.period, value: +row.value })));
  let state_name = $derived(states.find(row => row.fips === state_fips)?.name);
  const evidence_notes: Record<string, string> = {
    missing_middle: 'Lower Hutt research estimates additional dwelling consents. Completion delays and transfer to US states still need validation.',
    transit_density: 'Los Angeles studies report differing results. More applications do not necessarily become more homes; null findings remain in the evidence.',
    parking: 'Buffalo research measures parking provision, not additional housing. Its broader code changes cannot identify a parking-only housing effect.'
  };
  onMount(() => {
    const query = new URLSearchParams(location.search);
    const candidate = query.get('state');
    if (states.some(row => row.fips === candidate)) state_fips = candidate!;
    if (query.get('view') === 'reforms' || ['2', '3'].includes(
      query.get('step') ?? '')) view = 'reforms';
    ready = true;
  });
  $effect(() => {
    if (ready) window.history.replaceState(null, '', '?' +
      new URLSearchParams({ state: state_fips, view }));
  });
  async function share_view() {
    try {
      await navigator.clipboard.writeText(location.href);
      share_message = 'Link copied';
    } catch { share_message = 'Copy the address from your browser.'; }
  }
  function export_chart() {
    const chart = document.getElementById('housing_chart');
    if (!chart) return;
    const blob = new Blob([new XMLSerializer().serializeToString(chart)],
      { type: 'image/svg+xml' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.href = url; link.download = `housing-${state_fips}.svg`;
    link.click(); URL.revokeObjectURL(url);
  }
</script>
<svelte:head><title>State housing overview | State Housing Supply</title></svelte:head>
<main id="main">
  <p class="eyebrow">HOUSING POLICY EXPLORER</p>
  <h1>{state_name}'s housing story.</h1>
  <p class="lead">Housing estimates today, and the evidence behind reforms.</p>
  <label for="state">State</label>
  <select id="state" bind:value={state_fips} disabled={!ready}>
    {#each states as state}<option value={state.fips}>{state.name}</option>{/each}
  </select>
  <nav class="journey_steps" aria-label="Dashboard views">
    <button class:active={view === 'overview'}
      aria-pressed={view === 'overview'} onclick={() => view = 'overview'}>
      State overview</button>
    <button class:active={view === 'reforms'}
      aria-pressed={view === 'reforms'} onclick={() => view = 'reforms'}>
      Explore reforms</button>
  </nav>
  <div class="actions">
    <button onclick={share_view}>Share view</button>
    <button onclick={() => window.print()}>Print state brief</button>
    <span aria-live="polite">{share_message}</span>
  </div>
  {#if view === 'overview'}
    <section class="panel">
      <h2>{format_number(history.at(-1)?.value ?? 0)} housing units</h2>
      <p>Estimated total in {history.at(-1)?.period}, including vacant homes.</p>
      <p class="small">Data through July 2025. Website data release:
        {data.release[0]?.generated_date}.</p>
      <Chart {history} projections={[]} state_name={state_name ?? ''} />
      <button onclick={export_chart}>Download chart</button>
      <p>Changes include new housing, losses, and administrative updates.
        They are not a direct count of completed construction. Pennsylvania's
        2022 increase remains under investigation.</p>
    </section>
    <details class="panel"><summary>Data table and CSV</summary>
      <a href={`${base}/data/history.csv`} download>Download history CSV</a>
      <table><thead><tr><th>Year</th><th>Housing units</th><th>Annual change</th></tr></thead>
        <tbody>{#each history as row, index}<tr><td>{row.period}</td>
          <td>{format_number(row.value)}</td><td>{index === 0 || row.period === 2020
            ? 'Not compared' : format_number(row.value - history[index - 1].value)}</td></tr>{/each}</tbody></table>
    </details>
  {:else}
    <h2>Explore reforms</h2>
    <p>Each reform will be compared separately over five years. Estimates
      and geographic exposure are still being developed.</p>
    {#each scenarios as scenario}
      <section class="panel">
        <h3>{scenario.name}</h3><p>{scenario.detail}</p>
        <p><strong>How much of {state_name} could it reach?</strong>
          Exposure not yet measured. Existing local rules must be checked.</p>
        <p>{evidence_notes[scenario.id]}</p>
        <a href={`${base}/evidence/?reform=${scenario.id}`}>
          Review studies and limitations</a>
      </section>
    {/each}
  {/if}
  <section class="notice">
    <h2>What this tool cannot yet tell you</h2>
    <p>Policy effects are not yet estimated. This preview does not predict
      rents, local displacement, or the effect of combining reforms.
      Urban findings will not automatically apply to rural areas.</p>
    <a href={`${base}/methods/`}>Methods and remaining work</a>
  </section>
</main>
