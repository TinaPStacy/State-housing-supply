<script lang="ts">
  import { onMount } from 'svelte';
  import { base } from '$app/paths';
  import { scaleLinear } from 'd3-scale';
  import { scenarios, format_number } from './model';
  import { combined_paths, type TableRow } from './simulation';
  let { state_fips, state_name, baselines, responses, references,
    shortfall, shortfall_year }: {
    state_fips: string; state_name: string; baselines: TableRow[];
    responses: TableRow[]; references: TableRow[]; shortfall: number;
    shortfall_year: string;
  } = $props();
  const all_ids = scenarios.map(row => row.id);
  let policies = $state<string[]>([...all_ids]);
  let share = $state('25');
  let multiplier = $state(1);
  let delay = $state(2);
  let start = $state(2026);
  let completion = $state(95);
  let demolition = $state(25);
  let displacement = $state(0);
  let overlap = $state(50);
  let horizon = $state(5);
  let ready = $state(false);
  // Keep the stacking order fixed so colors do not jump between years.
  let chosen = $derived(all_ids.filter(id => policies.includes(id)));
  let rows = $derived(combined_paths(baselines, responses, state_fips,
    chosen, { share, multiplier, delay, start, completion, demolition,
      displacement }, overlap / 100));
  let current = $derived(rows.find(row => row.horizon === horizon));
  let closes = $derived(current && shortfall > 0
    ? Math.min(100, current.additional / shortfall * 100) : 0);
  let names = $derived(chosen.map(id =>
    scenarios.find(row => row.id === id)!.name.toLowerCase()));
  // Anchor coverage comparisons to need, independent of slider settings.
  // Without a positive shortfall, use the full allowed response envelope.
  let maximum_paths = $derived(combined_paths(baselines, responses,
    state_fips, all_ids, { share: '50', multiplier: 1.5, delay: 1,
      start: 2026, completion: 99, demolition: 0, displacement: 0 }, 0));
  let axis_top = $derived(shortfall > 0 ? shortfall : Math.max(1,
    ...maximum_paths.map(row => row.additional)));
  let show_shortfall = $derived(shortfall > 0);
  let exceeds_axis = $derived(rows.some(row => row.additional > axis_top));
  let y_scale = $derived(scaleLinear()
    .domain([0, axis_top]).clamp(true).range([290, 70]));
  let y_ticks = $derived([
    ...y_scale.ticks(4).filter(value => value < axis_top * 0.9), axis_top
  ]);
  const bar_x = (index: number) => 95 + index * 46;
  // Headline numbers are rounded to avoid implying false precision.
  const rounded = (value: number) => format_number(Math.round(value / 100) * 100);

  function list(items: string[]) {
    if (items.length < 2) return items.join('');
    return `${items.slice(0, -1).join(', ')} and ${items.at(-1)}`;
  }
  function toggle(id: string) {
    policies = policies.includes(id)
      ? policies.filter(item => item !== id) : [...policies, id];
    update_url();
  }
  function update_url() {
    const query = new URLSearchParams(location.search);
    query.delete('reform');
    query.set('policies', policies.join(','));
    for (const [key, value] of Object.entries({ share, multiplier, delay,
      start, completion, demolition, displacement, overlap, horizon })) {
      query.set(key, String(value));
    }
    window.history.replaceState(null, '', '?' + query);
  }
  function read_settings() {
    const query = new URLSearchParams(location.search);
    const choice = (key: string, options: number[], fallback: number) => {
      const value = query.has(key) ? Number(query.get(key)) : NaN;
      return options.includes(value) ? value : fallback;
    };
    // Older links named one reform; treat that as a one-reform package.
    const requested = (query.get('policies') ?? query.get('reform') ?? '')
      .split(',').filter(id => all_ids.includes(id));
    policies = query.has('policies') || query.has('reform')
      ? requested : [...all_ids];
    share = ['0', '10', '25', '50'].includes(query.get('share') ?? '')
      ? query.get('share')! : '25';
    multiplier = choice('multiplier', [0, 0.5, 1, 1.5], 1);
    delay = choice('delay', [1, 2, 3], 2);
    start = choice('start', [2026, 2027, 2028], 2026);
    completion = choice('completion', [80, 95, 99], 95);
    demolition = choice('demolition', [0, 25, 50], 25);
    displacement = choice('displacement', [0, 25, 50, 100], 0);
    overlap = choice('overlap', [0, 50, 100], 50);
    horizon = choice('horizon', Array.from({ length: 11 }, (_, i) => i), 5);
  }
  function download() {
    const header = ['state_fips', 'policies', 'year', 'baseline',
      'additional_net_homes', ...all_ids.map(id => `from_${id}`),
      'percent_above_baseline', 'percent_of_shortfall', 'comparable_share',
      'multiplier', 'delay', 'completion', 'demolition', 'displacement',
      'overlap', 'start', 'selected_horizon', 'status', 'model_version'];
    const csv = [header.join(','), ...rows.map(row => [state_fips,
      chosen.join(' + '), row.year, row.baseline, row.additional,
      ...all_ids.map(id => row.parts[id] ?? 0), row.percent,
      shortfall > 0 ? row.additional / shortfall * 100 : '',
      share, multiplier, delay, completion, demolition, displacement,
      overlap, start, horizon, 'assumption_driven_not_state_forecast',
      responses[0]?.model_version ?? ''
    ].join(','))].join('\n');
    const url = URL.createObjectURL(new Blob([csv], { type: 'text/csv' }));
    const link = document.createElement('a');
    link.href = url;
    link.download = `exploratory-${state_fips}-combined.csv`;
    link.click();
    URL.revokeObjectURL(url);
  }
  onMount(() => {
    read_settings();
    ready = true;
    window.addEventListener('popstate', read_settings);
    return () => window.removeEventListener('popstate', read_settings);
  });
</script>

<div class="simulation_graphic">
  {#if current}
    <div class="simulation_counter" aria-live="polite">
      <strong>+{rounded(current.additional)}</strong>
      <span>more homes in {state_name} by {current.year}</span>
      {#if shortfall > 0}
        <span class="takeaway">About <b>{closes.toFixed(0)}%</b> of the
          state's estimated shortfall of
          {format_number(Math.round(shortfall / 1000) * 1000)}
          homes ({shortfall_year}).</span>
      {/if}
    </div>
    <!-- svelte-ignore a11y_no_noninteractive_tabindex (Keyboard scrolling.) -->
    <div class="simulation_chart_scroll" tabindex="0" role="region"
      aria-label="Scrollable chart of extra homes by reform">
    <svg id="simulation_chart" viewBox="0 0 640 360" role="img"
      data-axis-top={axis_top}
      xmlns="http://www.w3.org/2000/svg"
      aria-label={`${state_name}: extra homes from ${list(names)}.
        ${rounded(current.additional)} by ${current.year}.`}>
      <title>Extra homes by year and reform, under the chosen
        assumptions</title>
      <rect width="640" height="360" fill="white" />
      {#each chosen as id, index}
        {@const scenario = scenarios.find(row => row.id === id)!}
        <rect x={20 + index * 205} y="20" width="14" height="14"
          fill={scenario.color} />
        <text x={40 + index * 205} y="32" font-size="14">{scenario.name}</text>
      {/each}
      {#each y_ticks as value}
        <line x1="85" x2="610" y1={y_scale(value)} y2={y_scale(value)}
          stroke="#ded9eb" />
        <text x="78" y={y_scale(value) + 5} text-anchor="end"
          font-size="13">{format_number(value)}</text>
      {/each}
      {#each rows as row, index}
        {@const parts = chosen.map(id => row.parts[id] ?? 0)}
        {#each chosen as id, part}
          {@const below = parts.slice(0, part).reduce((a, b) => a + b, 0)}
          <rect x={bar_x(index)} width="34"
            y={y_scale(below + parts[part])}
            height={Math.max(0, y_scale(below) - y_scale(below + parts[part]))}
            fill={scenarios.find(item => item.id === id)!.color}
            opacity={row.horizon === horizon ? 1 : 0.45} />
        {/each}
        {#if [0, 5, 10].includes(row.horizon) || row.horizon === horizon}
          <text x={bar_x(index) + 17} y="312" text-anchor="middle"
            font-size="13" font-weight={row.horizon === horizon ? 700 : 400}
            >{row.year}</text>
        {/if}
      {/each}
      {#if show_shortfall}
        <line x1="85" x2="610" y1={y_scale(shortfall)} y2={y_scale(shortfall)}
          stroke="#303750" stroke-width="2" stroke-dasharray="6 5" />
        <text x="90" y={y_scale(shortfall) - 7} font-size="13"
          font-weight="600">Estimated shortfall ({shortfall_year})</text>
      {/if}
      <text x="20" y="345" font-size="12">Extra homes compared with the
        recent trend. Assumption-driven estimate, not a forecast.</text>
    </svg>
    </div>
    <p class="small">The scale stays fixed as assumptions change.
      {#if show_shortfall}The top is the state's estimated shortfall.
      {:else}No positive shortfall is estimated; the top uses the maximum
        response allowed by the controls.{/if}
      {#if exceeds_axis}Some bars exceed the chart's scale and stop at the
        top. Full totals appear above and in the downloadable table.{/if}
    </p>
    <label for="simulation_year">Year: {current.year}</label>
    <input id="simulation_year" type="range" min="0" max="10" step="1"
      bind:value={horizon} oninput={update_url} />
  {:else}
    <div class="simulation_placeholder">
      <h3>Choose at least one reform.</h3>
      <p>Each reform adds homes based on what happened where it was
        tried.</p>
    </div>
  {/if}
</div>

<div class="scene_copy">
  <p class="eyebrow">{state_name.toUpperCase()}</p>
  <h2 id="heading-1" tabindex="-1">What could reforms add?</h2>
  <p>Pick reforms to explore separately or combine. The illustrations
    scale selected research estimates to {state_name}. Some references
    estimate observed policy effects; others use structural models.</p>
  <fieldset class="policy_picker">
    <legend>Reforms</legend>
    {#each scenarios as scenario}
      {@const source = references.find(row => row.scenario === scenario.id)}
      <label>
        <input type="checkbox" checked={policies.includes(scenario.id)}
          disabled={!ready} onchange={() => toggle(scenario.id)} />
        <span class="swatch" style={`background: ${scenario.color}`}></span>
        <span><b>{scenario.name}.</b> {scenario.detail}
          {#if source}<small>Based on
            <a href={source.source_url}>{source.case_name}</a>.</small>{/if}
        </span>
      </label>
    {/each}
  </fieldset>
  <label for="simulation_share">Share of the state's homes where reforms
    apply</label>
  <select id="simulation_share" bind:value={share} onchange={update_url}
    disabled={!ready}>
    {#each [0, 10, 25, 50] as value}
      <option value={String(value)}>{value}%</option>
    {/each}
  </select>
  <p class="small">Count only places with demand like the study areas,
    such as growing cities and suburbs. This share is your assumption.</p>
  <details class="simulation_assumptions">
    <summary>Adjust the assumptions</summary>
    <label for="simulation_overlap">Overlap between reforms</label>
    <select id="simulation_overlap" bind:value={overlap}
      onchange={update_url}>
      <option value={0}>None: add effects in full</option>
      <option value={50}>Half: count added reforms at 50%</option>
      <option value={100}>Full: count only the largest reform</option>
    </select>
    <label for="simulation_strength">Response relative to research case</label>
    <select id="simulation_strength" bind:value={multiplier}
      onchange={update_url}>
      <option value={0}>No effect (0×)</option>
      <option value={0.5}>Half as large (0.5×)</option>
      <option value={1}>Same size (1×)</option>
      <option value={1.5}>50% larger (1.5×)</option>
    </select>
    <label for="simulation_start">Year the reforms take effect</label>
    <select id="simulation_start" bind:value={start} onchange={update_url}>
      {#each [2026, 2027, 2028] as year}<option value={year}>{year}</option>{/each}
    </select>
    <label for="simulation_delay">Years before new homes arrive</label>
    <select id="simulation_delay" bind:value={delay} onchange={update_url}>
      {#each [1, 2, 3] as years}<option value={years}>{years}</option>{/each}
    </select>
    <label for="simulation_completion">Permits that become homes
      (missing middle)</label>
    <select id="simulation_completion" bind:value={completion}
      onchange={update_url}>
      {#each [80, 95, 99] as value}<option value={value}>{value}%</option>{/each}
    </select>
    <label for="simulation_demolition">Existing homes lost per new home
      (missing middle)</label>
    <select id="simulation_demolition" bind:value={demolition}
      onchange={update_url}>
      <option value={0}>0 (no demolition)</option>
      <option value={25}>0.25 (one replaced by four)</option>
      <option value={50}>0.5 (one replaced by two)</option>
    </select>
    <label for="simulation_displacement">Offset by less building
      elsewhere</label>
    <select id="simulation_displacement" bind:value={displacement}
      onchange={update_url}>
      {#each [0, 25, 50, 100] as value}<option value={value}>{value}%</option>{/each}
    </select>
    <p class="small">Reforms in the same places compete for the same
      land, builders and buyers, so combined effects are discounted.
      Timing and transfer strength are assumptions, not measured
      schedules.</p>
  </details>
  <p class="small"><a href={`${base}/methods/#simulations`}>How this is
    calculated</a> · <a href={`${base}/evidence/`}>The research</a></p>
</div>

{#if current}
  <div class="simulation_results">
    <h3>Takeaway</h3>
    <p class="takeaway_text">
      {#if chosen.length && +share > 0 && multiplier > 0}
        If {state_name} adopted {list(names)} in {share}% of its housing,
        and results matched the research, it could gain about
        <b>{rounded(rows[5].additional)} more homes in five
        years</b>{#if shortfall > 0}, closing about
        {Math.min(100, rows[5].additional / shortfall * 100).toFixed(0)}%
        of its estimated shortfall{/if}.
      {:else}
        Under these assumptions, the reforms add no homes.
      {/if}
    </p>
    <table><thead><tr><th>Years after reform</th><th>Extra homes</th>
      <th>Share of shortfall</th><th>Above recent trend</th></tr></thead><tbody>
      {#each rows.filter(row => [3, 5, 10].includes(row.horizon)) as row}
        <tr><td>{row.horizon}{row.horizon === 10 ? ' (extrapolated)' : ''}</td>
          <td>{format_number(row.additional)}</td>
          <td>{shortfall > 0 ? `${Math.min(100, row.additional / shortfall
            * 100).toFixed(0)}%` : 'No shortfall'}</td>
          <td>{row.percent.toFixed(2)}%</td></tr>
      {/each}
    </tbody></table>
    <button onclick={download}>Download this simulation CSV</button>
    <p class="small">Comparison: the state's average yearly net additions
      from 2020 to 2025, continued forward. No confidence interval is
      available.</p>
  </div>
{/if}

<style>
  .takeaway { font-size: 18px; line-height: 1.5; }
  .policy_picker { border: 0; padding: 0; margin: 16px 0; }
  .policy_picker legend { font-weight: 600; margin-bottom: 6px; }
  .policy_picker label { display: grid;
    grid-template-columns: auto 14px 1fr; gap: 10px; align-items: start;
    padding: 10px 0; border-bottom: 1px solid #ded9eb; line-height: 1.45; }
  .policy_picker input { margin-top: 4px; accent-color: var(--accent-dark); }
  .swatch { width: 14px; height: 14px; margin-top: 4px; }
  .policy_picker small { display: block; color: #535d76; }
  .takeaway_text { font-size: 20px; line-height: 1.55; max-width: 760px;
    padding: 18px 22px; background: var(--accent-soft);
    border-left: 5px solid var(--accent-dark); }
</style>
