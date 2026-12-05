<script lang="ts">
  import { scaleLinear } from 'd3-scale';
  import { format_number } from './model';
  import type { HistoryRow, ProjectionRow } from './model';
  let { chart_id = 'housing_chart', history, projections = [], state_name = '' }: {
    chart_id?: string;
    history: HistoryRow[]; projections?: ProjectionRow[]; state_name?: string;
  } = $props();
  const width = 880, height = 390;
  let changes = $derived(history.slice(1).filter((row, index) =>
    row.period !== 2020 && row.period === history[index].period + 1
  ).map(row => ({ period: row.period,
    value: row.value - history.find(prior => prior.period === row.period - 1)!.value
  })));
  let x_scale = $derived(scaleLinear().domain([2010, 2026])
    .range([100, width - 25]));
  let y_scale = $derived(scaleLinear().domain([
    Math.min(0, ...changes.map(row => row.value)),
    Math.max(1, ...changes.map(row => row.value))
  ]).nice().range([height - 95, 65]));
</script>
<!-- svelte-ignore a11y_no_noninteractive_tabindex (Keyboard users need to scroll the chart.) -->
<div class="chart_scroll" tabindex="0" role="region"
  aria-label="Scrollable housing chart"><svg id={chart_id} xmlns="http://www.w3.org/2000/svg"
  viewBox="0 0 {width} {height}" role="img"
  aria-label={`${state_name} annual change in estimated housing stock`}>
  <title>{state_name}: annual change in estimated housing stock</title>
  <desc>2020 change is omitted at the Census benchmark boundary.
    Changes include administrative updates, not only construction.</desc>
  <rect width={width} height={height} fill="white" />
  <text x="20" y="28" font-size="19" fill="#303750">
    {state_name}: annual change in estimated housing stock</text>
  {#each y_scale.ticks(5) as tick}
    <line x1="100" x2={width - 25} y1={y_scale(tick)} y2={y_scale(tick)}
      stroke="#ddd8e8" />
    <text x="90" y={y_scale(tick) + 5} text-anchor="end"
      font-size="15" fill="#303750">{format_number(tick)}</text>
  {/each}
  {#each changes as row}
    <rect x={x_scale(row.period) - 13}
      y={Math.min(y_scale(row.value), y_scale(0))} width="26"
      height={Math.max(1, Math.abs(y_scale(row.value) - y_scale(0)))}
      fill="var(--accent)"><title>{row.period}: {format_number(row.value)}
        housing units</title></rect>
  {/each}
  {#each [2011, 2013, 2015, 2017, 2019, 2021, 2023, 2025] as year}
    <text x={x_scale(year)} y={height - 70} text-anchor="middle"
      font-size="15" fill="#303750">{year}</text>
  {/each}
  <text x="20" y={height - 42} font-size="14" fill="#303750">
    Bars: annual stock change. 2020 omitted at the Census boundary.</text>
  <text x="20" y={height - 20} font-size="14" fill="#303750">
    Source: Census PEP, 2010–2020 intercensal and Vintage 2025.</text>
</svg></div>
