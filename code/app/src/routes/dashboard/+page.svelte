<script lang="ts">
  import { onMount } from 'svelte';
  import Chart from '$lib/Chart.svelte';
  import { states, scenarios, format_number } from '$lib/model';
  import type { HistoryRow, ProjectionRow } from '$lib/model';
  let { data } = $props();
  let state_fips = $state('42');
  let selected = $state<string[]>([]);
  let implementation_year = $state(2025);
  let horizon = $state(5);
  let band = $state('baseline');
  let share_message = $state('');
  let ready = $state(false);
  let stage = $state(0);
  const stage_titles = ['See the starting point', 'Understand the baseline',
    'Explore a reform', 'Compare the possibilities'];
  const stage_copy = [
    'First, look at how the number of homes has changed. This tells us the starting point, not whether every household can find a home it can afford.',
    'Next, ask what might happen without a new reform. Forecasts are under review while we resolve Census revisions. The baseline will retain existing policies.',
    'Choose a policy to compare with the same baseline. The difference would represent additional homes, after allowing time for development. Estimates are still under review.',
    'Compare each reform separately. Read the extra homes alongside uncertainty and evidence coverage. These effects cannot simply be added together.'
  ];
  let history: HistoryRow[] = $derived((data.history ?? []).filter(
    (row: any) => row.state_fips === state_fips
  ).map((row: any) => ({ ...row, period: +row.period, value: +row.value })));
  let all_projections = $derived((data.projections ?? []).map((row: any) => ({
    ...row, period: +row.period, estimate: +row.estimate,
    lower: +row.lower, upper: +row.upper,
    implementation_year: +row.implementation_year
  })) as ProjectionRow[]);
  let available_years = $derived([...new Set(all_projections.filter(
    row => row.state_fips === state_fips && row.scenario !== 'baseline'
  ).map(row => row.implementation_year))].sort());
  let forecast_origin = $derived(history.at(-1)?.period ?? 2024);
  let projections = $derived(stage === 0 ? [] : all_projections.filter(row =>
    row.state_fips === state_fips &&
    (row.scenario === 'baseline' ||
      (selected.includes(row.scenario) &&
        row.implementation_year === implementation_year)) &&
    row.period <= implementation_year + horizon - 1));
  let state_name = $derived(states.find(row => row.fips === state_fips)?.name);
  let has_ten = $derived(all_projections.some(row =>
    row.state_fips === state_fips && row.period >= implementation_year + 9));
  let summaries = $derived((data.summaries ?? []).filter((row: any) =>
    row.state_fips === state_fips &&
    +row.implementation_year === implementation_year));
  function available(scenario: string) {
    return all_projections.some(row => row.state_fips === state_fips &&
      row.scenario === scenario &&
      row.implementation_year === implementation_year);
  }
  function choose_state(fips: string) {
    state_fips = fips;
    selected = [];
    const last_year = (data.history ?? []).filter(
      (row: any) => row.state_fips === fips).at(-1)?.period;
    implementation_year = last_year ? +last_year + 1 : 2025;
    band = 'baseline';
    horizon = 5;
  }
  onMount(() => {
    const query = new URLSearchParams(location.search);
    const candidate = query.get('state');
    choose_state(states.some(row => row.fips === candidate) ? candidate! : '42');
    const requested_year = Number(query.get('year'));
    if (available_years.includes(requested_year)) {
      implementation_year = requested_year;
    }
    selected = (query.get('scenarios') ?? '').split(',').filter(available);
    if (query.get('horizon') === '10' && has_ten) horizon = 10;
    const requested_stage = Number(query.get('step'));
    if (Number.isInteger(requested_stage) && requested_stage >= 0 &&
      requested_stage <= 3) stage = requested_stage;
    ready = true;
  });
  $effect(() => {
    if (!ready) return;
    const query = new URLSearchParams({ state: state_fips,
      scenarios: selected.join(','), year: String(implementation_year),
      horizon: String(horizon), step: String(stage) });
    window.history.replaceState(null, '', `?${query}`);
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
    const markup = new XMLSerializer().serializeToString(chart);
    const blob = new Blob([markup], { type: 'image/svg+xml' });
    const link = document.createElement('a');
    link.href = URL.createObjectURL(blob);
    link.download = `housing-${state_fips}.svg`;
    link.click();
    URL.revokeObjectURL(link.href);
  }
</script>

<svelte:head>
  <title>Explore housing futures | State Housing Supply</title>
  <meta name="description" content="Compare housing reform scenarios
    against a no-new-policy baseline, with transparent evidence." />
</svelte:head>

<main id="main">
  <div class="intro">
    <div>
      <p class="eyebrow">HOUSING POLICY EXPLORER</p>
      <h1>Your state's housing story.</h1>
      <p class="lead">Start with today. Then explore what policy could change.</p>
    </div>
    <span class="pill">50 states + DC · Research in progress</span>
  </div>
  <nav class="journey_steps" aria-label="Dashboard steps">
    {#each stage_titles as title, index}
      <button class:active={stage === index}
        aria-current={stage === index ? 'step' : undefined}
        onclick={() => stage = index}>{index + 1}. {title}</button>
    {/each}
  </nav>
  <section class="narrative_strip" aria-live="polite">
    <h2>{stage_titles[stage]}</h2><p>{stage_copy[stage]}</p>
    {#if stage < 3}<button onclick={() => stage += 1}>
      Next: {stage_titles[stage + 1]} →</button>{/if}
  </section>
  <div class="notice" role="status">
    <strong>Research preview.</strong>
    {#if history.length}
      Historical levels are available for every state. Forecasts and reform
      estimates are paused while Census vintage differences are resolved.
    {:else}
      Data access and policy estimates are pending. No illustrative
      numbers are presented as findings.
    {/if}
  </div>
  <div class="workspace">
    <aside>
      <section class="panel">
        <p class="eyebrow">01 / CHOOSE A STATE</p>
        <label for="state">State</label>
        <select id="state" value={state_fips}
          onchange={event => choose_state(event.currentTarget.value)}>
          {#each states as state}
            <option value={state.fips}>{state.name}
            </option>
          {/each}
        </select>
        <p class="small">Select any state to view its published housing
          estimates. Policy estimates are still under development.</p>
      </section>
      {#if stage >= 2}<section class="panel">
        <p class="eyebrow">02 / COMPARE REFORMS</p>
        {#each scenarios as scenario}
          <label class="policy" style:border-left-color={scenario.color}>
            <input type="checkbox" value={scenario.id} bind:group={selected}
              disabled={!available(scenario.id)} />
            <span><strong>{scenario.name}</strong>
              <span class="small">{scenario.detail}</span>
              {#if !available(scenario.id)}
                <span class="pending">Not yet estimated</span>
              {/if}
            </span>
          </label>
        {/each}
        <p class="small">Each reform is compared separately with the
          baseline. Effects are not added together.</p>
        <label for="year">Implementation year</label>
        <select id="year" bind:value={implementation_year}
          disabled={!available_years.length}>
          {#if !available_years.length}
            <option value={implementation_year}>Pending calibration</option>
          {:else}
            {#each available_years as year}
              <option value={year}>{year}</option>{/each}
          {/if}
        </select>
      </section>{/if}
    </aside>
    <div class="results">
      <section class="panel chart_panel">
        <div class="panel_heading">
          <div><p class="eyebrow">{state_name?.toUpperCase()}</p>
            <h2>Housing supply over time</h2>
            <p class="small">Housing units · Census vintage-specific levels</p>
          </div>
          <button onclick={share_view}>Share view ↗</button>
        </div>
        <span class="small" aria-live="polite">{share_message}</span>
        {#if history.length}
          <Chart {history} {projections} {band} />
          <div class="legend"><span>● Census housing estimates</span>
            {#if projections.length}<span>┄ Trend projection</span>{/if}
            {#each scenarios.filter(row => selected.includes(row.id)) as row}
              <span style:color={row.color}>{row.name}</span>
            {/each}
          </div>
          <div class="actions">
            <button onclick={export_chart}>Download chart</button>
            {#if projections.length}<label>Uncertainty range
              <select bind:value={band}>
                <option value="baseline">Baseline</option>
                {#each scenarios.filter(row => selected.includes(row.id)) as row}
                  <option value={row.id}>{row.name}</option>
                {/each}
              </select>
            </label>{/if}
            {#if has_ten}
              <label>Horizon
                <select bind:value={horizon}>
                  <option value={5}>5 years</option>
                  <option value={10}>10 years (extrapolation)</option>
                </select>
              </label>
            {/if}
          </div>
          {#if projections.length}<p class="small">Forecast boundary: {forecast_origin}.
            Baseline ranges reflect historical forecast errors, not a
            causal confidence interval.</p>{/if}
        {:else}
          <div class="empty_chart">
            <span class="empty_icon" aria-hidden="true">▥</span>
            <h3>{state_fips === '42' ? 'Preparing the baseline' :
              'This state is not yet estimated'}</h3>
            <p>{state_fips === '42'
              ? 'Verified historical housing data will appear here once the API connection is ready.'
              : 'The first release focuses on Pennsylvania. Choose the pilot to see research progress.'}</p>
            <a href="/evidence/">See data sources and research status →</a>
          </div>
        {/if}
      </section>
      {#if stage >= 2}<section class="panel">
        <p class="eyebrow">THE DIFFERENCE A REFORM COULD MAKE</p>
        <h2>Additional housing above the baseline</h2>
        <div class="table_scroll"><table>
          <thead><tr><th>Reform</th><th>After 3 years</th>
            <th>After 5 years</th></tr></thead>
          <tbody>{#each scenarios as scenario}
            <tr><th>{scenario.name}</th>
              {#each [3, 5] as years}
                {@const row = summaries.find((item: any) =>
                  item.scenario === scenario.id && +item.horizon === years)}
                <td>{#if row && selected.includes(scenario.id)}
                  {format_number(+row.additional_stock)}
                  <span class="small">{(+row.percent_difference).toFixed(2)}%
                    · range {format_number(+row.lower)} to
                    {format_number(+row.upper)}</span>
                {:else}<span class="muted">{row ? 'Select reform' :
                  'Not yet estimated'}</span>{/if}</td>
              {/each}
            </tr>
          {/each}</tbody>
        </table></div>
        <p class="small">Years are counted from implementation, including
          development delays. Missing estimates are not zero effects.</p>
      </section>{/if}
      <div class="two_columns">
        <section class="panel"><p class="eyebrow">EVIDENCE FIRST</p>
          <h3>Local context matters</h3><p>Evidence from urban reforms
            will apply only to comparable places. Rural areas will not
            inherit a citywide effect.</p><a href="/methods/">Our approach →</a>
        </section>
        <section class="panel"><p class="eyebrow">OPEN METHODS</p>
          <h3>Follow every assumption</h3><p>Separate policy design,
            implementation timing, and causal evidence before estimating
            a statewide response.</p><a href="/evidence/">Review the evidence →</a>
        </section>
      </div>
      {#if history.length}
        <details class="panel"><summary>Historical and projected values</summary>
          <a href="/data/history.csv" download>Download history CSV</a>
          <a href="/data/projections.csv" download>Download projections CSV</a>
          <table><thead><tr><th>Year</th><th>Series</th><th>Housing units</th>
            </tr></thead><tbody>
            {#each history as row}<tr><td>{row.period}</td>
              <td>Observed</td><td>{format_number(row.value)}</td></tr>{/each}
            {#each projections as row}<tr><td>{row.period}</td>
              <td>{row.scenario}</td><td>{format_number(row.estimate)}</td>
            </tr>{/each}
          </tbody></table>
        </details>
      {/if}
    </div>
  </div>
</main>

