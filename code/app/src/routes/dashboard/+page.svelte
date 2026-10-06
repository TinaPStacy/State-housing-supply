<script lang="ts">
  import { onMount, tick } from 'svelte';
  import { base } from '$app/paths';
  import Chart from '$lib/Chart.svelte';
  import StateMap from '$lib/StateMap.svelte';
  import GrowthChart from '$lib/GrowthChart.svelte';
  import StockChart from '$lib/StockChart.svelte';
  import { states, scenarios, format_number } from '$lib/model';
  let { data } = $props();
  let state_fips = $state('42');
  let slide = $state(0);
  let reform = $state('missing_middle');
  const evidence_notes = {
    missing_middle: 'Lower Hutt research estimates additional dwelling consents. Consents are not completed homes, and transfer to US states has not been established.',
    transit_density: 'Los Angeles studies report differing findings. One study reports more applications without a higher housing supply rate. These findings need reconciliation.',
    parking: 'Buffalo research found less parking in mixed-use developments. That is not an estimate of additional homes, and the broader code reform cannot isolate a parking-only effect.'
  };
  let reform_index = $derived(scenarios.findIndex(row => row.id === reform));
  let ready = $state(false);
  let share_message = $state('');
  let heading: HTMLHeadingElement;
  const titles = ['How many homes?', 'How quickly is that changing?',
    'How does growth compare?', 'How many additional homes?'];
  let history = $derived(data.history.filter((row: any) =>
    row.state_fips === state_fips).map((row: any) => ({
      ...row, period: +row.period, value: +row.value })));
  let reference = $derived(data.population_reference.filter((row: any) =>
    row.state_fips === state_fips).map((row: any) => ({
      period: +row.period, value: +row.housing_units,
      reference_stock: +row.reference_stock, gap_units: +row.gap_units,
      gap_percent: +row.gap_percent
    })));
  let latest_reference = $derived(reference.at(-1)!);
  let state_name = $derived(states.find(row => row.fips === state_fips)!.name);
  let state_rate = $derived((history.find((row: any) =>
    row.period === 2025)!.value / history.find((row: any) =>
    row.period === 2020)!.value - 1) * 100);
  const national_total = (year: number) => data.history.filter((row: any) =>
    Number(row.period) === year).reduce((sum: number, row: any) =>
    sum + Number(row.value), 0);
  let national_rate = $derived((national_total(2025) /
    national_total(2020) - 1) * 100);
  function select_state(fips: string) {
    state_fips = fips;
    save_url();
  }
  function read_url() {
    const query = new URLSearchParams(location.search);
    const candidate = query.get('state');
    state_fips = states.some(row => row.fips === candidate) ? candidate! : '42';
    const candidate_reform = query.get('reform');
    reform = scenarios.some(row => row.id === candidate_reform)
      ? candidate_reform! : 'missing_middle';
    const requested = Number(query.get('slide') ?? query.get('step') ??
      (query.get('view') === 'reforms' ? 3 : 0));
    slide = Number.isInteger(requested) && requested >= 0 && requested < 4
      ? requested : 0;
  }
  function save_url() {
    window.history.pushState(null, '', '?' +
      new URLSearchParams({ state: state_fips, slide: String(slide), reform }));
  }
  async function share_view() {
    try {
      await navigator.clipboard.writeText(location.href);
      share_message = 'Link copied';
    } catch {
      share_message = 'Copy the address from your browser.';
    }
  }
  function export_chart() {
    const chart = document.getElementById('housing_chart');
    if (!chart) return;
    const colors = getComputedStyle(document.documentElement);
    const markup = new XMLSerializer().serializeToString(chart).replace(
      /var\((--[a-z-]+)\)/g, (_, name) => colors.getPropertyValue(name).trim()
    );
    const blob = new Blob([markup], { type: 'image/svg+xml' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.href = url;
    link.download = `housing-${state_fips}-slide-${slide + 1}.svg`;
    link.click();
    URL.revokeObjectURL(url);
  }
  async function go_to_slide(value: number) {
    slide = value;
    save_url();
    await tick();
    heading?.focus({ preventScroll: true });
  }
  onMount(() => {
    read_url();
    ready = true;
    window.addEventListener('popstate', read_url);
    return () => window.removeEventListener('popstate', read_url);
  });
</script>
<svelte:head><title>Your state's housing story | State Housing Supply</title></svelte:head>
<main id="main" class="simple_dashboard">
  <div class="dashboard_toolbar">
    <div><label for="state">State</label>
      <select id="state" bind:value={state_fips} disabled={!ready}
        onchange={save_url}>
        {#each states as state}<option value={state.fips}>{state.name}</option>{/each}
      </select>
    </div>
    <details class="map_picker"><summary>Explore the state map</summary>
      <StateMap selected={state_fips} onchange={select_state}
        disabled={!ready} />
    </details>
    <span>{slide + 1} / 4</span>
  </div>
  <div class="dashboard_scene">
    <div class="dashboard_visual">
      {#if slide === 0}
        <!-- svelte-ignore a11y_no_noninteractive_tabindex (Keyboard scrolling.) -->
        <div class="stock_scroll" tabindex="0" role="region"
          aria-label="Scrollable housing stock chart">
          <StockChart history={reference} {state_name} />
        </div>
      {:else if slide === 1}
        <Chart {history} {state_name} />
      {:else if slide === 2}
        <GrowthChart {state_name} {state_rate} {national_rate} />
      {:else}
        <div class="pending_result">
          <p class="eyebrow">THREE- AND FIVE-YEAR COMPARISONS</p>
          <h2>Not yet estimated</h2>
          <p>We are checking the evidence before publishing
            reform effects for {state_name}.</p>
          <a href={`${base}/evidence/`}>Explore the evidence →</a>
        </div>
      {/if}
    </div>
    <div class="scene_copy">
      <p class="eyebrow">{state_name.toUpperCase()}</p>
      <h1 bind:this={heading} tabindex="-1">{titles[slide]}</h1>
      {#if slide === 0}
        <p>{state_name} has
          <strong>{format_number(Math.abs(latest_reference.gap_units))}
          {latest_reference.gap_units >= 0 ? 'more' : 'fewer'} homes</strong>
          than its national-rate reference in {latest_reference.period}.</p>
        <p class="small">The difference is
          {Math.abs(latest_reference.gap_percent).toFixed(1)}%
          {latest_reference.gap_units >= 0 ? 'above' : 'below'} the stock
          implied by the national number of homes per resident.</p>
        <p class="small">This is a comparison, not a shortage estimate.
          Household size, seasonal homes, and local demand differ.</p>
      {:else if slide === 1}
        <p>Each bar shows the change from the previous year. Changes include
          new homes, losses, and administrative updates. They are not a
          direct count of completed construction.</p>
        <p class="small">2020 is omitted at the Census source boundary.
          {#if state_fips === '42'}Pennsylvania's 2022 increase remains
            under investigation.{/if}</p>
      {:else if slide === 2}
        <p>Housing stock in {state_name} grew {state_rate.toFixed(1)}%
          from 2020 to 2025, compared with {national_rate.toFixed(1)}%
          nationally.</p>
        <p class="small">Faster growth does not prove a state has enough
          housing. Slower growth does not prove a shortage. Population,
          household formation, and available homes provide needed context.</p>
      {:else}
        <label for="reform">Explore a policy</label>
        <select id="reform" bind:value={reform} onchange={save_url}>
          {#each scenarios as scenario}
            <option value={scenario.id}>{scenario.name}</option>
          {/each}
        </select>
        <p>{scenarios[reform_index].detail}</p>
        <p class="small">{evidence_notes[reform as keyof typeof evidence_notes]}</p>
        <a href={`${base}/evidence/?reform=${reform}`}>
          Read the policy evidence →</a>
        <p class="small">{state_name} impacts: not yet estimated.
</p>
        <p>Subtract the baseline from a reform projection to find the
          additional homes at three and five years for
          {scenarios[reform_index].name.toLowerCase()}. These comparisons
          will not add separate reforms together.</p>
      {/if}
    </div>
  </div>
  <nav class="slide_controls" aria-label="Dashboard slides">
    <button disabled={!ready || slide === 0}
      onclick={() => go_to_slide(slide - 1)}>← Back</button>
    <div>{#each titles as title, index}
      <button aria-label={`Slide ${index + 1}: ${title}`}
        aria-current={slide === index ? 'step' : undefined}
        disabled={!ready} onclick={() => go_to_slide(index)}>{index + 1}</button>
    {/each}</div>
    {#if slide === 3}
      <a class="primary" href={`${base}/closing/?state=${state_fips}`}>
        Looking ahead →</a>
    {:else}
      <button disabled={!ready}
        onclick={() => go_to_slide(slide + 1)}>Next →</button>
    {/if}
  </nav>
  <details class="quiet_details"><summary>Details and data</summary>
    {#if slide === 0}
      <p>Reference = state population × (US housing units / US population).
        Both series use July 1 estimates from Census Vintage 2025, covering
        50 states and DC. The US rate includes the selected state.
        Population includes group quarters residents. Vacant and seasonal
        homes are included in housing stock. This is not a regression.</p>
      <a href={`${base}/data/population_reference.csv`} download>
        Download national-rate comparison CSV</a>
      <table><thead><tr><th>Year</th><th>Actual homes</th>
        <th>National-rate reference</th><th>Difference</th></tr></thead>
        <tbody>{#each reference as row}<tr><td>{row.period}</td>
          <td>{format_number(row.value)}</td>
          <td>{format_number(row.reference_stock)}</td>
          <td>{format_number(row.gap_units)}</td></tr>{/each}</tbody></table>
    {/if}
    {#if slide < 3}
      <p>Source: Census PEP, 2010–2020 intercensal and Vintage 2025.
        Data through July 2025. Release: {data.release[0]?.generated_date}.</p>
      <a href={`${base}/data/history.csv`} download>Download history CSV</a>
      <button onclick={export_chart}>Download chart</button>
      {#if slide === 2}
        <table><thead><tr><th>Geography</th><th>2020–2025 growth</th></tr></thead>
          <tbody><tr><td>{state_name}</td><td>{state_rate.toFixed(1)}%</td></tr>
            <tr><td>United States</td><td>{national_rate.toFixed(1)}%</td></tr>
          </tbody></table>
      {/if}
      <div class="table_scroll"><table>
        <thead><tr><th>Year</th><th>Housing units</th><th>Annual change</th></tr></thead>
        <tbody>{#each history as row, index}<tr><td>{row.period}</td>
          <td>{format_number(row.value)}</td>
          <td>{index === 0 || row.period === 2020 ? 'Not compared' :
            format_number(row.value - history[index - 1].value)}</td>
        </tr>{/each}</tbody>
      </table></div>
    {:else}
      {#each scenarios as scenario}
        <h2>{scenario.name}</h2><p>{scenario.detail}</p>
        <p>Exposure and effects have not yet been estimated.</p>
        <a href={`${base}/evidence/?reform=${scenario.id}`}>Research and limitations</a>
      {/each}
      <p>This preview does not estimate rents or household wellbeing.</p>
    {/if}
    <p><button onclick={share_view}>Share slide</button>
      <button onclick={() => window.print()}>Print slide</button></p>
    <p aria-live="polite">{share_message}</p>
    <a href={`${base}/methods/`}>Methods</a>
  </details>
</main>
