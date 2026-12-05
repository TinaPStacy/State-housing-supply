<script lang="ts">
  import { scaleLinear } from 'd3-scale';
  import { format_number } from './model';
  let { rows, state_name }: {
    rows: Record<string, string>[]; state_name: string;
  } = $props();
  let x = $derived(scaleLinear().domain([2010, 2024]).range([100, 605]));
  let y = $derived(scaleLinear().domain([0,
    Math.max(1000, ...rows.map(row => +row.upper)) * 1.12
  ]).nice().range([300, 95]));
  let segments = $derived([
    rows.filter(row => +row.period < 2020),
    rows.filter(row => +row.period > 2020)
  ]);
  let bridge = $derived(rows.some(row => row.interpolated === 'true')
    ? rows.filter(row => +row.period >= 2019 && +row.period <= 2021) : []);
  function line(segment: Record<string, string>[], field: string) {
    return segment.map((row, i) => `${i ? 'L' : 'M'}${x(+row.period)},${
      y(+row[field])}`).join(' ');
  }
  function band(segment: Record<string, string>[]) {
    return line(segment, 'upper') + ' ' +
      line([...segment].reverse(), 'lower').replace('M', 'L') + ' Z';
  }
</script>
<svg id="stock_chart" viewBox="0 0 640 420" role="img"
  xmlns="http://www.w3.org/2000/svg"
  aria-label={`${state_name}: annual provisional housing shortfall`}>
  <title>{state_name}: estimated housing shortfall</title>
  <desc>Historical benchmark, not a cost-adjusted estimate. Shading changes
    the vacancy assumption by one percentage point. The 2020 point is
    linearly interpolated between 2019 and 2021, shown with a dashed line.
    Annual values are available in the details table.</desc>
  <rect width="640" height="420" fill="white" />
  <text x="20" y="28" font-size="19">{state_name}: homes short</text>
  <path d="M20 52 H43" stroke="var(--accent)" stroke-width="3" />
  <text x="50" y="57" font-size="14">Historical benchmark</text>
  <rect x="260" y="44" width="23" height="13"
    fill="var(--accent)" opacity="0.18" />
  <text x="290" y="57" font-size="14">Vacancy sensitivity</text>
  {#each y.ticks(4) as value}
    <line x1="100" x2="605" y1={y(value)} y2={y(value)}
      stroke="#e2ddea" />
    <text x="92" y={y(value) + 5} text-anchor="end" font-size="14">
      {format_number(value)}</text>
  {/each}
  {#each segments as segment}
    <path d={band(segment)} fill="var(--accent)" opacity="0.18" />
    <path d={line(segment, 'shortage')} fill="none"
      stroke="var(--accent)" stroke-width="3" />
  {/each}
  {#if bridge.length === 3}
    <path d={band(bridge)} fill="var(--accent)" opacity="0.18" />
    <path d={line(bridge, 'shortage')} fill="none"
      stroke="var(--accent)" stroke-width="3" stroke-dasharray="6 4" />
  {/if}
  {#each rows as row}
    <circle cx={x(+row.period)} cy={y(+row.shortage)} r="3"
      data-year={row.period} data-interpolated={row.interpolated === 'true'}
      stroke="var(--accent)"
      fill={row.interpolated === 'true' ? 'white' : 'var(--accent)'}>
      <title>{row.period}: {format_number(+row.shortage)} homes short
        {row.interpolated === 'true' ? '(interpolated)' : ''}</title>
    </circle>
  {/each}
  {#each [2010, 2015, 2020, 2024] as year}
    <text x={x(year)} y="328" text-anchor="middle" font-size="15">
      {year}</text>
  {/each}
  <text x="20" y="360" font-size="13">Provisional. Range is not a confidence interval.</text>
  <text x="20" y="382" font-size="13">Census 2000 and annual ACS.
    Dashed line: 2020 interpolated.</text>
</svg>
<style>
  svg { width: 100%; height: auto; display: block; }
  text { fill: var(--ink, #293b51); font-family: var(--body-font); }
</style>
