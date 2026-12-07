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
    transit_density: 'Density near rail', parking: 'Parking reform'
  };
  const homes = (value: number | string | undefined) => value === undefined
    ? 'Unavailable'
    : (Math.round(Number(value) / 100) * 100).toLocaleString('en-US');
  let central = $derived(comparisons.filter(row =>
    row.setting === 'central'));
  let setting = $state('central');
  let year = $state(5);
  let density = $state(1.5);
  let coverage = $state(50);
  let ready = $state(false);
  onMount(() => { ready = true; });
  let shown = $state(Object.keys(labels));
  // Vary only the FAR increase, using the published central transfer.
  const dose = (far: number) => Math.expm1(0.817 * 0.5 * far);
  let bars = $derived(paths.filter(row => row.setting === setting &&
    +row.policy_year === year && shown.includes(row.scenario)).map(row => ({
    scenario: row.scenario,
    value: +row.additional_net_homes * (setting !== 'central' ? 1 :
      row.scenario === 'transit_density' ? dose(density) / dose(1.5) :
      row.scenario === 'missing_middle' && !is_pa ? coverage / 50 : 1)
  })));
  let axis_top = $derived(shortfall > 0 ? shortfall : Math.max(1,
    ...comparisons.map(row => +row.additional_net_homes)));
  const colors: Record<string, string> = {
    missing_middle: 'var(--reform-missing-middle)',
    transit_density: 'var(--reform-transit)',
    parking: 'var(--reform-parking)'
  };
  const x = (index: number) => 190 + index * 190;
  const y = (value: number) => 270 - 220 * Math.min(value, axis_top) / axis_top;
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
        <p>Joint low-to-high cases:
          {homes(bound(row.scenario, 'low'))}–{homes(bound(row.scenario,
            'high'))} additional homes.</p>
      </article>
    {/each}
  </div>
  <fieldset disabled={!ready}>
    <legend>Reforms to compare</legend>
    {#each Object.entries(labels) as [scenario, label]}
      <label><input type="checkbox" value={scenario} bind:group={shown} />
        {label}</label>
    {/each}
  </fieldset>
  <label>Year
    <select bind:value={year} disabled={!ready}>
      {#each [1, 2, 3, 4, 5] as policy_year}
        <option value={policy_year}>{2026 + policy_year}</option>
      {/each}
    </select>
  </label>
  <label>Assumptions
    <select bind:value={setting} disabled={!ready}>
      <option value="low">Low</option>
      <option value="central">Central</option>
      <option value="high">High</option>
    </select>
  </label>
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
    <svg id="pa_benchmark_chart" viewBox="0 0 720 370" role="img"
      data-axis-top={axis_top}
      aria-label="Additional net homes above baseline">
      <title>{state_name}: additional net homes above baseline</title>
      <desc>Each bar compares one reform with the same baseline.
        The scale stays fixed as the settings change.</desc>
      <text x="20" y="24" font-size="18">
        Additional net homes above baseline</text>
      {#each [0, 0.25, 0.5, 0.75, 1] as fraction}
        <line x1="90" x2="650" y1={y(axis_top * fraction)}
          y2={y(axis_top * fraction)} stroke="#d1d3d8"/>
        <text x="80" y={y(axis_top * fraction) + 5} text-anchor="end"
          font-size="16">{homes(axis_top * fraction)}</text>
      {/each}
      {#each bars as bar, index (bar.scenario)}
        <rect x={x(index) - 42} y={y(bar.value)} width="84"
          height={270 - y(bar.value)} fill={colors[bar.scenario]} />
        <text x={x(index)} y={y(bar.value) - 7} text-anchor="middle">
          {homes(bar.value)}</text>
        <text x={x(index)} y="296" text-anchor="middle" font-size="15">
          {labels[bar.scenario]}</text>
      {/each}
    </svg>
  </div>
  <p class="small">A positive state shortfall sets the common axis maximum.
    Bars that exceed it are capped visually and show their full value as a
    label. The transit density control holds the mapped area fixed.</p>
  <p><strong>The ranges are scenarios, not confidence intervals.</strong>
    They vary policy exposure, transfer, delivery and other assumptions
    together. Do not add the three effects to estimate a package.</p>
  <p>Unreviewed local zoning and transferring research from other markets
    remain substantial uncertainties. Parking's production response is
    assumed in a cost model. These are conditional comparisons, not
    validated forecasts of a particular bill.</p>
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
  .chart_scroll { margin-top: 1.5rem; width: 100%; max-width: 100%;
    overflow-x: auto; }
  svg { min-width: 620px; width: 100%; fill: currentColor;
    height: auto; display: block; }
  @media (max-width: 700px) {
    .comparison_grid { grid-template-columns: 1fr; }
  }
</style>
