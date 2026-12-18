<script lang="ts">
  import { onMount, tick } from 'svelte';
  import { base } from '$app/paths';
  import Chart from '$lib/Chart.svelte';
  import GrowthChart from '$lib/GrowthChart.svelte';
  import StockChart from '$lib/StockChart.svelte';
  import Simulation from '$lib/Simulation.svelte';
  import PaBenchmarks from '$lib/PaBenchmarks.svelte';
  import { states, format_number } from '$lib/model';
  import { detect_visitor_state } from '$lib/visitor_state';
  let { data } = $props();
  let state_fips = $state('42');
  let slide = $state(1);
  let ready = $state(false);
  let share_message = $state('');
  let state_chosen = false;
  const questions = [
    { slide: 1, title: 'What could reforms add?' },
    { slide: 0, title: 'How short is the state?' }
  ];
  let pressure = $derived(data.housing_pressure.find((row: any) =>
    row.state_fips === state_fips)!);
  let peers = $derived(data.peer_states.filter((row: any) =>
    row.state_fips === state_fips).map((row: any) => {
      const stock = data.history.filter((item: any) =>
        item.state_fips === row.peer_fips);
      return { ...row, name: row.peer_name, rate: 100 *
        (+stock.find((item: any) => +item.period === 2025)!.value /
        +stock.find((item: any) => +item.period === 2020)!.value - 1) };
    }));
  let history = $derived(data.history.filter((row: any) =>
    row.state_fips === state_fips).map((row: any) => ({
      ...row, period: +row.period, value: +row.value })));
  let reference = $derived(data.population_reference.filter((row: any) =>
    row.state_fips === state_fips).map((row: any) => ({
      period: +row.period, value: +row.housing_units,
      reference_stock: +row.reference_stock, gap_units: +row.gap_units,
      percentile_90_stock: +row.percentile_90_stock,
      gap_percent: +row.gap_percent
    })));
  let national_shortfalls = $derived(data.national_shortfalls.filter(
    (row: Record<string, string>) => row.state_fips === state_fips));
  let anchors = $derived(national_shortfalls.filter(
    (row: Record<string, string>) => row.specification === 'demographic_controls'
      && +row.rent_percentile === 25 && +row.vacancy_target === 0.05));
  let axis_shortfall = $derived(+(anchors.find(
    (row: Record<string, string>) => row.year === '2024')?.shortfall ?? 0));
  let state_paths = $derived(data.national_benchmark_paths.filter(
    (row: Record<string, string>) => row.state_fips === state_fips));
  let peer_shortfalls = $derived(data.national_peer_shortfalls.filter(
    (row: Record<string, string>) => row.state_fips === state_fips));
  const format_homes = (value: string | number) =>
    format_number(Math.round(Number(value)));
  let latest_reference = $derived(reference.at(-1)!);
  let growth_units = $derived(history.at(-1)!.value -
    history.find((row: any) => row.period === 2020)!.value);
  let state_name = $derived(states.find(row => row.fips === state_fips)!.name);
  let state_rate = $derived((history.find((row: any) =>
    row.period === 2025)!.value / history.find((row: any) =>
    row.period === 2020)!.value - 1) * 100);
  const national_total = (year: number) => data.history.filter((row: any) =>
    Number(row.period) === year).reduce((sum: number, row: any) =>
    sum + Number(row.value), 0);
  let national_rate = $derived((national_total(2025) /
    national_total(2020) - 1) * 100);
  function read_url() {
    const query = new URLSearchParams(location.search);
    const candidate = query.get('state');
    if (candidate && states.some(row => row.fips === candidate)) {
      state_fips = candidate;
      state_chosen = true;
    }
    // Older links used four slides; the reform simulator was slide 3.
    const requested = Number(query.get('slide') ?? query.get('step') ?? 1);
    slide = requested === 1 || requested === 3 ? 1 : 0;
  }
  function save_url() {
    const query = new URLSearchParams(location.search);
    query.set('state', state_fips);
    query.set('slide', String(slide));
    window.history.pushState(null, '', '?' + query);
  }
  async function share_view() {
    try {
      await navigator.clipboard.writeText(location.href);
      share_message = 'Link copied';
    } catch {
      share_message = 'Copy the address from your browser.';
    }
  }
  function export_chart(index: number) {
    const chart = document.querySelector(`#question-${index} svg`);
    if (!chart) return;
    const colors = getComputedStyle(document.documentElement);
    const markup = new XMLSerializer().serializeToString(chart).replace(
      /var\((--[a-z-]+)\)/g, (_, name) => colors.getPropertyValue(name).trim()
    );
    const blob = new Blob([markup], { type: 'image/svg+xml' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.href = url;
    link.download = `housing-${state_fips}-slide-${index + 1}.svg`;
    link.click();
    URL.revokeObjectURL(url);
  }
  async function go_to_slide(value: number) {
    slide = value;
    save_url();
    await tick();
    document.getElementById(`question-${value}`)?.scrollIntoView();
    document.getElementById(`heading-${value}`)?.focus({ preventScroll: true });
  }
  onMount(() => {
    let active = true;
    read_url();
    ready = true;
    if (!state_chosen) void detect_visitor_state().then(fips => {
      if (active && !state_chosen && fips) {
        state_fips = fips;
        const query = new URLSearchParams(location.search);
        query.set('state', fips);
        window.history.replaceState(null, '', '?' + query);
      }
    });
    const restore_view = () => {
      read_url();
      document.getElementById(`question-${slide}`)?.scrollIntoView();
    };
    const query = new URLSearchParams(location.search);
    const frame = query.has('slide') || query.has('step') ||
      query.has('view') ? requestAnimationFrame(restore_view) : undefined;
    const observer = new IntersectionObserver(entries => {
      for (const entry of entries) {
        if (!active || !location.pathname.includes('/dashboard')) return;
        if (!entry.isIntersecting) continue;
        slide = Number((entry.target as HTMLElement).dataset.question);
        const query = new URLSearchParams(location.search);
        query.set('slide', String(slide));
        window.history.replaceState(null, '', '?' + query);
      }
    }, { rootMargin: '-20% 0px -65% 0px', threshold: 0 });
    document.querySelectorAll('[data-question]').forEach(section =>
      observer.observe(section));
    window.addEventListener('popstate', restore_view);
    return () => {
      active = false;
      if (frame !== undefined) cancelAnimationFrame(frame);
      observer.disconnect();
      window.removeEventListener('popstate', restore_view);
    };
  });
</script>
<svelte:head><title>Your state | State Housing Navigator</title></svelte:head>
<main id="main" class="simple_dashboard">
  <aside class="dashboard_sidebar" aria-label="Explore states">
    <div><label for="state">State</label>
      <select id="state" bind:value={state_fips} disabled={!ready}
        onchange={() => { state_chosen = true; save_url(); }}>
        {#each states as state}<option value={state.fips}>{state.name}</option>{/each}
      </select>
    </div>
    <p><a href={`${base}/story/states/`}>Choose another state on the map</a></p>
    <nav class="story_questions" aria-label="Dashboard questions">
      {#each questions as question, index}
        <button aria-label={`Question ${index + 1}: ${question.title}`}
          aria-current={slide === question.slide ? 'step' : undefined}
          disabled={!ready} onclick={() => go_to_slide(question.slide)}>{question.title}</button>
      {/each}
    </nav>
  </aside>
  <div class="dashboard_content">
  <section id="question-1" data-question="1" class="dashboard_question"
    aria-labelledby="heading-1">
    <div class="reforms_content">
      {#key state_fips}
      {@const parking_mix = +data.parking_recent_housing_mix.find(
        row => row.state_fips === state_fips)!.multifamily_share}
      {#if state_fips === '42'}
        <PaBenchmarks comparisons={data.pa_benchmark_comparison}
          paths={data.pa_benchmark_paths}
          shortfall={axis_shortfall} {parking_mix}
          parking_parameters={data.parking_benchmark_parameters}/>
      {:else}
      <PaBenchmarks comparisons={state_paths.filter(
          (row: Record<string, string>) => +row.policy_year === 5)}
        paths={state_paths} shortfall={axis_shortfall} {state_name}
        is_pa={false} {parking_mix}
        existing_reforms={data.existing_state_reforms.filter(
          row => row.state_fips === state_fips)}
        parking_parameters={data.parking_benchmark_parameters}/>
      <details class="quiet_details" open={ready &&
        /[?&](share|policies|reform|horizon)=/.test(location.search)}>
      <summary>Earlier exploratory simulator (does not adjust for existing laws)</summary>
      <Simulation {state_fips} {state_name}
        baselines={data.sandbox_baseline} responses={data.sandbox_responses}
        references={data.simulation_references}
        shortfall={axis_shortfall} shortfall_year="2024" />
      </details>
      {/if}
      {/key}
    </div>
  </section>
  <section id="question-0" data-question="0" class="dashboard_question"
    aria-labelledby="heading-0">
      <div class="scene_copy">
        <p class="eyebrow">{state_name.toUpperCase()}</p>
        <h2 id="heading-0" tabindex="-1">How short is the state?</h2>
        <p><strong>{format_homes(axis_shortfall)} homes</strong>
          in estimated 2024 shortages across local areas.</p>
        <p class="small">{(+pressure.rent_burden_percent).toFixed(0)}% of
          renters spend 30% or more of their income on rent and utilities
          (2024).</p>
        <p class="small">Housing grew {state_rate.toFixed(1)}% from 2020 to
          2025, compared with {national_rate.toFixed(1)}% nationally.</p>
      </div>
    <details class="quiet_details"><summary>Details, context and data</summary>
      <div class="dashboard_visual">
        <section aria-label="Cost-adjusted housing shortfall estimates">
          <h3>Estimated housing gap</h3>
          <p>The central estimate adds local shortages within the state.
            The cheaper-peer check estimates the gap statewide.</p>
          <!-- svelte-ignore a11y_no_noninteractive_tabindex (Keyboard scrolling.) -->
          <div class="stock_scroll" tabindex="0" role="region"
            aria-label="Scrollable housing gap estimates">
            <table>
              <thead><tr><th>Year</th><th>Central estimate</th>
                <th>Rent and vacancy sensitivity</th><th>Cheaper peer comparison</th>
              </tr></thead>
              <tbody>{#each anchors as row}
                {@const alternatives = national_shortfalls.filter(
                  (item: Record<string, string>) => item.year === row.year)
                  .map((item: Record<string, string>) => +item.shortfall)}
                {@const peer = peer_shortfalls.find(
                  (item: Record<string, string>) => item.year === row.year)}
                <tr><th scope="row">{row.year}</th>
                  <td>{format_homes(row.shortfall)}</td>
                  <td>{format_homes(Math.min(...alternatives))} to
                    {format_homes(Math.max(...alternatives))}</td>
                  <td>{#if peer}{format_homes(peer.peer_shortfall_lower)} to
                    {format_homes(peer.peer_shortfall_upper)}{:else}Unavailable
                    {/if}</td></tr>
              {/each}</tbody>
            </table>
          </div>
          <p><a href={`${base}/methods/#cost-adjusted-shortfalls`}>Methods</a> ·
            <a href={`${base}/data/national_shortfalls.csv`} download>
              Download estimates</a> ·
            <a href={`${base}/data/national_peer_shortfalls.csv`} download>
              Download peer comparison</a></p>
        </section>
      </div>
      <h3>Homes added each year</h3>
      <p>{state_name} had {format_number(Math.abs(growth_units))}
        {growth_units >= 0 ? 'more' : 'fewer'} homes in 2025 than in 2020.
        Net change includes new homes, losses and Census updates. 2020 is
        omitted at the Census series break.</p>
      <Chart chart_id="change_chart" {history} {state_name} />
      <h3>Growth compared with similar states</h3>
      <p>Peers are the four states closest in population and income per
        person, preferring the same Census region. They give context, not
        causal comparisons.</p>
      <GrowthChart chart_id="growth_chart" {state_name}
        {state_rate} {national_rate} {peers} />
      <a href={`${base}/data/peer_states.csv`} download>
        Download peer matches CSV</a>
      <h3>Homes per resident</h3>
      <p>Compares the state's housing with the US average per resident.
        This is context, not a shortfall estimate.</p>
      <StockChart chart_id="reference_chart" history={reference} {state_name} />
      <a href={`${base}/data/population_reference.csv`} download>
        Download homes-per-resident CSV</a>
      <p>Sources: Census Population Estimates (2010–2020 intercensal and
        Vintage 2025, through July 2025); ACS 2024 table B25070 for rent
        burden. Release: {data.release[0]?.generated_date}.</p>
      <a href={`${base}/data/history.csv`} download>Download history CSV</a>
      <a href={`${base}/data/housing_pressure.csv`} download>
        Download rent burden CSV</a>
      <p><button onclick={() => export_chart(0)}>Download chart</button>
        <button onclick={() => { slide = 0; save_url(); share_view(); }}>
          Share view</button></p>
      <p aria-live="polite">{share_message}</p>
    </details>
    <p>Supply reforms can help narrow the housing gap. Other policies help
      make homes affordable to households at all income levels.</p>
    <a class="primary" href={`${base}/affordability/`}>
      What else do we need? →</a>
  </section>
  </div>
</main>

<style>
  .reforms_content { min-width: 0; }
  .dashboard_question > .scene_copy { max-width: 64ch; margin-bottom: 24px; }
  .dashboard_question .dashboard_visual { margin-block: 18px 28px; }
</style>
