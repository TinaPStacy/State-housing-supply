<script lang="ts">
  import { scaleLinear } from 'd3-scale';
  import { format_number } from './model';
  let { history, state_name }: {
    history: { period: number; value: number; reference_stock: number }[];
    state_name: string;
  } = $props();
  let values = $derived(history.flatMap(row =>
    [row.value, row.reference_stock]));
  let x_scale = $derived(scaleLinear().domain([2020, 2025])
    .range([105, 605]));
  let y_scale = $derived(scaleLinear().domain([
    Math.min(...values) * 0.97, Math.max(...values) * 1.04
  ]).nice().range([300, 105]));
  function line_path(field: 'value' | 'reference_stock') {
    return history.map((row, index) => `${index ? 'L' : 'M'}${
      x_scale(row.period)},${y_scale(row[field])}`).join(' ');
  }
</script>
<svg id="housing_chart" viewBox="0 0 640 420"
  xmlns="http://www.w3.org/2000/svg" role="img"
  aria-label={`${state_name}: housing stock and national per-person reference`}>
  <title>{state_name}: housing stock and national-rate reference</title>
  <desc>The solid line shows actual housing. The dashed line applies the
    national homes-per-resident rate to the state's population each year.
    The vertical axis does not start at zero. Not a housing-need target.</desc>
  <rect width="640" height="420" fill="white" />
  <text x="20" y="28" font-size="19">{state_name}: housing units</text>
  <path d="M20 52 H50" stroke="var(--accent)" stroke-width="4" />
  <text x="60" y="58" font-size="16">Actual housing stock</text>
  <path d="M20 78 H50" stroke="var(--secondary-dark)" stroke-width="3"
    stroke-dasharray="8 5" />
  <text x="60" y="84" font-size="16">At the US homes-per-resident rate</text>
  {#each y_scale.ticks(4) as value}
    <line x1="100" x2="605" y1={y_scale(value)} y2={y_scale(value)}
      stroke="#e2ddea" />
    <text x="95" y={y_scale(value) + 5} text-anchor="end"
      font-size="15">{format_number(value)}</text>
  {/each}
  <path d={line_path('reference_stock')} fill="none" stroke="var(--secondary-dark)"
    stroke-width="3" stroke-dasharray="8 5" />
  <path d={line_path('value')} fill="none" stroke="var(--accent)"
    stroke-width="4" />
  {#each history as row}
    <circle cx={x_scale(row.period)} cy={y_scale(row.value)} r="4"
      fill="var(--accent)"><title>{row.period}: actual {format_number(row.value)};
        reference {format_number(row.reference_stock)}</title></circle>
    <text x={x_scale(row.period)} y="325" text-anchor="middle"
      font-size="16">{row.period}</text>
  {/each}
  <text x="20" y="355" font-size="14">Vertical axis does not start at zero.</text>
  <text x="20" y="380" font-size="14">Comparison, not a shortage estimate.</text>
  <text x="20" y="405" font-size="14">Source: Census PEP, Vintage 2025, July 1.</text>
</svg>
