<script lang="ts">
  import { base } from '$app/paths';
  import { onMount } from 'svelte';
  import type { TableRow } from './simulation';
  let { comparisons, paths, shortfall, state_name = 'Pennsylvania',
    is_pa = true }: {
    comparisons: TableRow[]; paths: TableRow[]; shortfall: number;
    state_name?: string; is_pa?: boolean;
  } = $props();
  const labels: Record<string, string> = {
    missing_middle: 'Missing middle',
    transit_density: 'Density near rail', parking: 'Parking reform',
    adu: 'Accessory dwelling units', development_fees: 'Lower development fees'
  };
  const range_labels: Record<string, string> = {
    missing_middle: 'Range with Auckland completion rates',
    transit_density: 'Range using the São Paulo study bounds',
    parking: 'Range under different parking cost assumptions',
    adu: 'Range under different ADU take-up assumptions',
    development_fees: 'Range under different construction responses'
  };
  const homes = (value: number | string | undefined) => value === undefined
    ? 'Unavailable'
    : Number(value) > 0 && Number(value) < 1 ? '<1'
    : Number(value) < 1000 ? Math.round(Number(value)).toLocaleString('en-US')
    : (Math.round(Number(value) / 100) * 100).toLocaleString('en-US');
  let central = $derived(comparisons.filter(row =>
    row.setting === 'central'));
  let setting = $state('central');
  const years = [1, 2, 3, 4, 5];
  let density = $state(1.5);
  let coverage = $state(50);
  let ready = $state(false);
  onMount(() => { ready = true; });
  let shown = $state(Object.keys(labels));
  // Vary only the FAR increase, using the published central transfer.
  const dose = (far: number) => Math.expm1(0.817 * 0.5 * far);
  let bars = $derived(paths.filter(row => row.setting === setting &&
    +row.policy_year > 0 && shown.includes(row.scenario)).map(row => ({
    year: +row.policy_year,
    scenario: row.scenario,
    value: +row.additional_net_homes * (setting !== 'central' ? 1 :
      row.scenario === 'transit_density' ? dose(density) / dose(1.5) :
      row.scenario === 'missing_middle' && !is_pa ? coverage / 50 : 1)
  })));
  let axis_top = $derived(shortfall > 0 ? shortfall : Math.max(1,
    ...['low', 'central', 'high'].map(case_name => comparisons
      .filter(row => row.setting === case_name)
      .reduce((sum, row) => sum + +row.additional_net_homes *
        (case_name === 'central' && row.scenario === 'transit_density'
          ? dose(2) / dose(1.5) : 1), 0))));
  const colors: Record<string, string> = {
    missing_middle: 'var(--reform-missing-middle)',
    transit_density: 'var(--reform-transit)',
    parking: 'var(--reform-parking)', adu: '#6a8f78',
    development_fees: '#b48857'
  };
  const year_x = (year: number) => 148 + (year - 1) * 122;
  let selected_reforms = $derived(Object.keys(labels).filter(scenario =>
    shown.includes(scenario)));
  let stacks = $derived(years.map(year => {
    let total = 0;
    const segments = selected_reforms.map(scenario => {
      const value = bars.find(bar => bar.year === year &&
        bar.scenario === scenario)?.value ?? 0;
      const bottom = total;
      total += value;
      return { scenario, value, bottom, top: total };
    });
    return { year, segments, total };
  }));
  const exact_homes = (value: number) => Math.round(value).toLocaleString('en-US');
  const y = (value: number) => 270 - 206 * Math.min(value, axis_top) / axis_top;
  const bound = (scenario: string, setting: string) =>
    comparisons.find(row => row.scenario === scenario &&
      row.setting === setting)?.additional_net_homes;
</script>

<section aria-labelledby="heading-1">
  <p class="eyebrow">{state_name.toUpperCase()} · FIVE FULL YEARS · 2027–2031</p>
  <h2 id="heading-1" tabindex="-1">What could each reform add?</h2>
  <p>Each reform is compared separately with the same baseline:
    <strong>{homes(central[0]?.baseline_additions)} net homes added</strong>
    without the additional reform. These conditional planning scenarios
    use measured housing data, research findings, and stated assumptions.</p>
  <div class="comparison_grid">
    {#each central as row}
      <article>
        <h3>{labels[row.scenario]}</h3>
        <p class="result">+{homes(row.additional_net_homes)}</p>
        <p>additional net homes by the end of 2031</p>
        {#if row.scenario === 'adu' && state_name === 'California'}
          <p>The benchmark rule is treated as already in the baseline.</p>
        {:else}
        <p>{range_labels[row.scenario]}:
          {homes(bound(row.scenario, 'low'))}–{homes(bound(row.scenario,
            'high'))} additional homes.</p>
        {/if}
      </article>
    {/each}
  </div>
  <fieldset disabled={!ready}>
    <legend>Reforms to compare</legend>
    {#each Object.entries(labels) as [scenario, label]}
      <label><input type="checkbox" value={scenario} bind:group={shown} />
        <span class="reform_swatch" style:background={colors[scenario]}
          aria-hidden="true"></span> {label}</label>
    {/each}
  </fieldset>
  <label>Assumptions
    <select bind:value={setting} disabled={!ready}>
      <option value="low">Low</option>
      <option value="central">Central</option>
      <option value="high">High</option>
    </select>
  </label>
  <p class="small">Each stacked bar adds the selected reforms’ separate
    estimates through that year. If reforms apply to the same projects,
    some homes could be counted twice. The bars show additions above expected
    construction. The dotted line shows the gap already estimated for 2024.</p>
  {#if !selected_reforms.length}
    <p>Select a reform to show its bars.</p>
  {/if}
  {#if !is_pa}
  <label>Detached homes covered by missing middle reform (central case)
    <select bind:value={coverage} disabled={!ready || setting !== 'central'}>
      <option value={0}>0%</option><option value={10}>10%</option>
      <option value={25}>25%</option><option value={50}>50%</option>
    </select>
  </label>
  {/if}
  <label>Allowed density near transit (central case)
    <select bind:value={density} disabled={!ready || setting !== 'central'}>
      <option value={0.5}>Low (+0.5 FAR)</option>
      <option value={1.5}>Medium (+1.5 FAR)</option>
      <option value={2}>High (+2.0 FAR)</option>
    </select>
  </label>
  <!-- svelte-ignore a11y_no_noninteractive_tabindex (Chart scrolling.) -->
  <div class="chart_scroll" tabindex="0" role="region"
    aria-label={`Scrollable ${state_name} reform comparison`}>
    <svg id="pa_benchmark_chart" viewBox="0 0 720 320" role="img"
      data-axis-top={axis_top}
      aria-label="Additional net homes above baseline">
      <title>{state_name}: additional net homes above baseline</title>
      <desc>One stacked bar per year from 2027 to 2031 shows the sum of
        cumulative additions estimated separately for the selected reforms.
        {shortfall > 0 ? 'The top tick marks the total housing gap.' :
          'The estimated gap is zero, so the scale uses the scenario maximum.'}
        The scale stays fixed as the settings change.</desc>
      <text x="20" y="24" font-size="18">
        Additional net homes above baseline</text>
      <text class="gap_label" x="85" y="48" font-size="15">
        {shortfall > 0
          ? `Estimated 2024 housing gap: ${exact_homes(shortfall)} homes`
          : 'Scale based on reform scenarios'}</text>
      {#each [0, 0.25, 0.5, 0.75, 1] as fraction}
        <line x1="85" x2="700" y1={y(axis_top * fraction)}
          y2={y(axis_top * fraction)} stroke={fraction === 1 && shortfall > 0
            ? 'var(--accent-dark)' : '#d1d3d8'}
          stroke-dasharray={fraction === 1 && shortfall > 0 ? '2 5' : undefined}
          stroke-width={fraction === 1 && shortfall > 0 ? 2 : 1}/>
        <text x="80" y={y(axis_top * fraction) + 5} text-anchor="end"
          font-size="15">{exact_homes(axis_top * fraction)}</text>
      {/each}
      {#each stacks as stack (stack.year)}
        {#each stack.segments as segment (segment.scenario)}
          <rect x={year_x(stack.year) - 28} y={y(segment.top)} width="56"
            height={y(segment.bottom) - y(segment.top)}
            fill={colors[segment.scenario]} data-scenario={segment.scenario}
            data-year={2026 + stack.year}>
            <title>{2026 + stack.year}, {labels[segment.scenario]}:
              {exact_homes(segment.value)} extra homes</title>
          </rect>
        {/each}
        {#if stack.total > axis_top}
          <text x={year_x(stack.year)} y="61" text-anchor="middle"
            font-size="14">↑</text>
        {/if}
      {/each}
      {#each years as year}
        <text x={year_x(year)} y="296" text-anchor="middle" font-size="16">
          {2026 + year}</text>
      {/each}
    </svg>
  </div>
  {#if selected_reforms.length}
    <details>
      <summary>View values by year</summary>
      <div class="chart_scroll">
        <table>
          <thead><tr><th scope="col">Year</th>
            {#each selected_reforms as scenario}
              <th scope="col">{labels[scenario]}</th>
            {/each}
            <th scope="col">Sum of estimates</th>
          </tr></thead>
          <tbody>{#each stacks as stack}
            <tr><th scope="row">{2026 + stack.year}</th>
              {#each stack.segments as segment}
                <td>{exact_homes(segment.value)}</td>
              {/each}
              <td>{exact_homes(stack.total)}</td>
            </tr>
          {/each}</tbody>
        </table>
      </div>
    </details>
  {/if}
  <p class="small">{shortfall > 0
      ? 'The 2024 estimate is a fixed reference for all five years.'
      : 'The 2024 model estimates a statewide gap of 0 homes. The chart ' +
        'uses a fixed scenario scale so you can still compare the bars.'}
    An arrow marks bars that exceed it. See the table for their full values.
    The transit density control holds the mapped area fixed.</p>
  <p>The ranges hold policy coverage, timing, and other inputs fixed.
    The rail range uses uncertainty from the source study. The other two
    vary completion rates or parking costs. None is a confidence interval
    for statewide housing production. Compare the reforms separately.</p>
  <p>Unreviewed local zoning and transferring research from other markets
    remain substantial uncertainties. Parking's production response is
    assumed in a cost model. These are conditional comparisons, not
    validated forecasts of a particular bill.</p>
  <p>ADUs and lower fees use illustrative assumptions about take-up and
    construction costs. <a href={`${base}/methods/#additional-reforms`}>
      See how these two scenarios are modeled</a>.</p>
  {#if is_pa}
  <p><a href={`${base}/methods/#pa-benchmarks`}>Methods and limits</a> ·
    <a href={`${base}/data/pa_benchmark_comparison.csv`} download>
      Comparison CSV</a> ·
    <a href={`${base}/data/pa_benchmark_sensitivity.csv`} download>
      Sensitivity CSV</a> ·
    <a href={`${base}/data/pa_benchmark_evidence.json`} download>
      Evidence and parameters JSON</a></p>
  {:else}
  <p><a href={`${base}/methods/#national-benchmarks`}>Methods and limits</a> ·
    <a href={`${base}/data/national_benchmark_paths.csv`} download>
      State comparison CSV</a></p>
  {/if}
</section>

<style>
  section { grid-column: 1 / -1; min-width: 0; }
  .comparison_grid { display: grid; gap: 1rem;
    grid-template-columns: repeat(3, minmax(0, 1fr)); }
  article { border: 1px solid var(--reform-missing-middle);
    border-radius: 1rem;
    padding: 1rem; }
  h3 { margin-top: 0; }
  .result { font-size: 2rem; font-weight: bold; margin: 0.5rem 0; }
  .reform_swatch { display: inline-block; width: 0.75em; height: 0.75em;
    border-radius: 0.15em; }
  .gap_label { fill: var(--accent-dark); font-weight: bold; }
  .chart_scroll { margin-top: 1.5rem; width: 100%; max-width: 100%;
    overflow-x: auto; }
  svg { min-width: 620px; width: 100%; fill: currentColor;
    height: auto; display: block; }
  @media (max-width: 700px) {
    .comparison_grid { grid-template-columns: 1fr; }
  }
</style>
