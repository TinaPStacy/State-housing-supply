<script lang="ts">
  import { scaleLinear } from 'd3-scale';
  import { line } from 'd3-shape';
  import { format_number, scenarios } from './model';
  import type { HistoryRow, ProjectionRow } from './model';
  let { history, projections, band = 'baseline' }: {
    history: HistoryRow[]; projections: ProjectionRow[]; band?: string;
  } = $props();
  const width = 880, height = 340;
  let values = $derived([
    ...history.map(row => row.value),
    ...projections.flatMap(row => [row.lower, row.upper])
  ]);
  let periods = $derived([
    ...history.map(row => row.period),
    ...projections.map(row => row.period)
  ]);
  let x_scale = $derived(scaleLinear()
    .domain([Math.min(...periods), Math.max(...periods)])
    .range([85, width - 20]));
  let y_scale = $derived(scaleLinear()
    .domain([Math.min(...values) * 0.995, Math.max(...values) * 1.005])
    .nice().range([height - 45, 20]));
  let path_line = $derived(line<[number, number]>()
    .x(point => x_scale(point[0])).y(point => y_scale(point[1])));
  let band_rows = $derived(projections.filter(row => row.scenario === band));
  let band_points = $derived([
    ...band_rows.map(row => `${x_scale(row.period)},${y_scale(row.upper)}`),
    ...[...band_rows].reverse().map(row =>
      `${x_scale(row.period)},${y_scale(row.lower)}`)
  ].join(' '));
</script>

<svg id="housing_chart" viewBox="0 0 {width} {height}" role="img"
  aria-label="Housing stock over time; exact values in the table below">
  <title>Housing stock over time</title>
  <rect width={width} height={height} fill="#ffffff" />
  {#each y_scale.ticks(5) as tick}
    <line x1="85" x2={width - 20} y1={y_scale(tick)}
      y2={y_scale(tick)} stroke="#e1e6e3" />
    <text x="75" y={y_scale(tick) + 4} text-anchor="end"
      fill="#52645e" font-size="13">{format_number(tick)}</text>
  {/each}
  {#each x_scale.ticks(7).filter(Number.isInteger) as tick}
    <text x={x_scale(tick)} y={height - 15} text-anchor="middle"
      fill="#52645e" font-size="13">{tick}</text>
  {/each}
  {#if history.length}
    <line x1={x_scale(history.at(-1)!.period)}
      x2={x_scale(history.at(-1)!.period)} y1="20" y2={height - 45}
      stroke="#80918a" stroke-dasharray="3 4" />
    {#each history as row}
      <circle cx={x_scale(row.period)} cy={y_scale(row.value)} r="4"
        fill="#66518d"><title>{row.period}: {format_number(row.value)}
        housing units; vintage-specific Census estimate</title></circle>
    {/each}
  {/if}
  {#if band_rows.length}
    <polygon points={band_points} fill="#d2e1db" opacity="0.6" />
  {/if}
  {#each ['baseline', ...scenarios.map(row => row.id)] as scenario, index}
    {@const rows = projections.filter(row => row.scenario === scenario)}
    <path d={path_line(rows.map(row => [row.period, row.estimate])) ?? ''}
      fill="none" stroke={scenarios.find(row => row.id === scenario)?.color
        ?? '#173f3d'} stroke-width="3"
      stroke-dasharray={['8 5', '3 4', '12 4', '10 3 2 3'][index]} />
  {/each}
</svg>
<p class="small">Housing units (vertical axis does not start at zero).
  Each point is a separate Census vintage. Revisions can affect differences;
  these are not estimates of annual construction. Source: Census ACS.</p>
