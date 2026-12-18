<script lang="ts">
  import { base } from '$app/paths';
  import { onMount } from 'svelte';
  import ReformBars from './ReformBars.svelte';
  import type { TableRow } from './simulation';
  let { comparisons, paths, shortfall, state_name = 'Pennsylvania',
    is_pa = true, parking_mix, parking_parameters, existing_reforms = [] }: {
    comparisons: TableRow[]; paths: TableRow[]; shortfall: number;
    state_name?: string; is_pa?: boolean;
    parking_mix: number; parking_parameters: TableRow[];
    existing_reforms?: TableRow[];
  } = $props();
  const labels: Record<string, string> = {
    missing_middle: 'Missing middle',
    transit_density: 'Density near rail', parking: 'Parking reform',
    adu: 'Accessory dwelling units', development_fees: 'Lower development fees'
  };
  const range_labels: Record<string, string> = {
    missing_middle: 'Range with Auckland completion rates',
    transit_density: 'Range using the São Paulo study bounds',
    parking: 'Range from cost savings alone to a larger capacity response',
    adu: 'Range under different ADU take-up assumptions',
    development_fees: 'Range under different construction responses'
  };
  const evidence: Record<string, [string, string, string]> = {
    missing_middle: ['Quasi-experimental', 'pa-benchmarks',
      'Auckland reports an annual permit response that accounts for spillovers. Its upzoning was broader than this benchmark.'],
    transit_density: ['Quasi-experimental', 'pa-benchmarks',
      'São Paulo estimates how applications respond to permitted floor area. Local rail access is observed; transferring that response and translating projects into homes requires assumptions.'],
    parking: ['Cost and site-capacity model', 'pa-benchmarks',
      'Seattle informs parking costs and Champaign motivates a capacity response. The model separates additional project starts from extra homes on projects already expected to proceed.'],
    adu: ['Observed production', 'additional-reforms',
      'California gives a documented take-up reference under a broader policy. The share attributable to this benchmark is assumed.'],
    development_fees: ['Cost model', 'additional-reforms',
      'The benchmark cuts fees by $25,000 per home. The increase in permits depends on an assumed construction response.']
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
  const parking_default = (key: string) => +parking_parameters.find(
    row => row.parameter === key)!.central;
  let parking_cost = $state(30000);
  let parking_response = $state(1);
  function parking_rate(cost: number, response: number) {
    const p = parking_default;
    const binding = p('binding_construction_share');
    const capacity = parking_mix * p('multifamily_capacity_share') +
      (1 - parking_mix) * p('other_capacity_share');
    const cost_share = binding * (parking_mix *
      p('multifamily_binding_multiplier') + (1 - parking_mix) *
      p('other_binding_multiplier')) - capacity;
    const saving = cost * (p('required_spaces') - p('voluntary_spaces')) /
      p('development_cost');
    return cost_share * Math.expm1(-response * Math.log1p(-saving)) +
      capacity * p('capacity_uplift');
  }
  onMount(() => {
    const query = new URLSearchParams(location.search);
    const requested = query.get('case');
    if (requested && ['low', 'central', 'high'].includes(requested)) {
      setting = requested;
    }
    const far = Number(query.get('far'));
    const share = Number(query.get('coverage'));
    if ([0.5, 1.5, 2].includes(far)) density = far;
    if (query.has('coverage') && [0, 10, 25, 50].includes(share)) coverage = share;
    const cost = Number(query.get('parking_cost'));
    const response = Number(query.get('parking_response'));
    if ([15000, 30000, 40000].includes(cost)) parking_cost = cost;
    if (query.has('parking_response') && [0, 0.5, 1, 1.5].includes(response)) {
      parking_response = response;
    }
    if (query.has('compare')) {
      shown = Object.keys(labels).filter(id =>
        query.get('compare')!.split(',').includes(id));
    }
    ready = true;
  });
  let share_message = $state('');
  async function share_scenario() {
    const url = new URL(location.href);
    url.searchParams.set('slide', '1');
    url.searchParams.set('case', setting);
    url.searchParams.set('far', String(density));
    url.searchParams.set('coverage', String(coverage));
    url.searchParams.set('compare', shown.join(','));
    url.searchParams.set('parking_cost', String(parking_cost));
    url.searchParams.set('parking_response', String(parking_response));
    history.replaceState(history.state, '', url);
    try {
      await navigator.clipboard.writeText(url.href);
      share_message = 'Scenario link copied.';
    } catch {
      share_message = 'Scenario link ready in your address bar.';
    }
  }
  let shown = $state(Object.keys(labels));
  // Vary only the FAR increase, using the published central transfer.
  const dose = (far: number) => Math.expm1(0.817 * 0.5 * far);
  let bars = $derived(paths.filter(row => row.setting === setting &&
    +row.policy_year > 0 && shown.includes(row.scenario)).map(row => ({
    year: +row.policy_year,
    scenario: row.scenario,
    value: +row.additional_net_homes * (setting !== 'central' ? 1 :
      row.scenario === 'transit_density' ? dose(density) / dose(1.5) :
      row.scenario === 'missing_middle' && !is_pa ? coverage / 50 :
      row.scenario === 'parking' ? parking_rate(parking_cost, parking_response) /
        parking_rate(parking_default('avoidable_space_cost'),
          parking_default('cost_response_elasticity')) : 1)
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
  let central_reforms = $derived(central.map(row => ({
    label: labels[row.scenario] + (row.status === 'partial_unquantified'
      ? ' (unadjusted)' : ''),
    color: colors[row.scenario],
    homes: +row.additional_net_homes
  })));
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
  function download_brief() {
    const results = stacks.at(-1)?.segments ?? [];
    const brief = [`${state_name} housing policy brief`,
      'State Housing Navigator | 2027–2031',
      'Model: five-reform benchmarks, December 2026', '',
      `Estimated 2024 housing gap: ${exact_homes(shortfall)} homes`,
      `Five-year baseline: ${central[0]?.baseline_additions ?
        exact_homes(+central[0].baseline_additions) : 'Unavailable'} net homes`,
      `Selected case: ${setting}`, '',
      ...results.map(row => `${labels[row.scenario]}: ${exact_homes(row.value)} ` +
        `additional net homes. ${evidence[row.scenario][2]}`), '',
      ...existing_reforms.map(row => `${labels[row.scenario]}: ${row.notes} ` +
        `Source: ${row.source_url}`),
      'A partial reform without measured coverage retains the conditional, unadjusted estimate.',
      ...(setting === 'central' ? [
        `Additional floor area ratio near rail: ${density}`,
        ...(!is_pa ? [`Missing middle coverage: ${coverage}%`] : []),
        `Parking space cost: $${parking_cost}; cost response: ${parking_response}`
      ] : []),
      'The estimates compare each reform independently with the baseline.',
      'Projects affected by multiple reforms may overlap.',
      'Growth uses recent Census stock changes. Reform ranges use',
      'study bounds or assumption changes, depending on the reform.',
      'Sources and assumptions:',
      new URL(`${base}/methods/`, location.origin).href];
    const url = URL.createObjectURL(new Blob([brief.join('\n')],
      { type: 'text/plain;charset=utf-8' }));
    const link = document.createElement('a');
    link.href = url;
    link.download = `${state_name.toLowerCase().replaceAll(' ', '-')}-brief.txt`;
    link.click();
    setTimeout(() => URL.revokeObjectURL(url), 1000);
  }
</script>

<section aria-labelledby="heading-1">
  <p class="eyebrow">{state_name.toUpperCase()} · FIVE FULL YEARS · 2027–2031</p>
  <h2 id="heading-1" tabindex="-1">What could each reform add?</h2>
  {#if existing_reforms.length}
    <details class="quiet_details" open>
      <summary>Reforms already enacted in {state_name}</summary>
      <ul>
        {#each existing_reforms as row}
          <li><strong>{labels[row.scenario]}:</strong>
            {#if row.policy_status === 'benchmark_in_baseline'}
              Already in baseline; zero additional homes from repeating the rule.
            {:else if row.policy_status === 'partial_adjusted'}
              Estimate scaled to approximately {Math.round(+row.remaining_scope * 100)}%
              of the original exposure.
            {:else}
              Partial reform; remaining exposure not quantified. Estimate is unadjusted.
            {/if}
            {row.notes} <a href={row.source_url}>Source</a></li>
        {/each}
      </ul>
    </details>
  {/if}
  <fieldset class="reform_controls" disabled={!ready}>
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
  <!-- svelte-ignore a11y_no_noninteractive_tabindex (Chart scrolling.) -->
  <div class="chart_scroll" tabindex="0" role="region"
    aria-label={`Scrollable ${state_name} reform comparison`}>
    <svg id="pa_benchmark_chart" viewBox="0 0 720 320" role="img"
      data-axis-top={axis_top}
      aria-label="Additional net homes above baseline">
      <title>{state_name}: additional net homes above baseline</title>
      <desc>One stacked bar per year from 2027 to 2031 shows the sum of
        cumulative additions estimated separately for the selected reforms.
        {shortfall > 0 ? 'The top tick marks the estimated 2024 housing gap.' :
          'The estimated gap is zero, so the scale uses the scenario maximum.'}
        The scale stays fixed as the settings change.</desc>
      <text x="20" y="24" font-size="18">
        Additional net homes above baseline</text>
      <text class="gap_label" x="85" y="48" font-size="15">
        {shortfall > 0
          ? `Estimated 2024 housing gap: ${exact_homes(shortfall)} homes`
          : 'Estimated 2024 housing gap: 0 homes'}</text>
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
  <p><button type="button" onclick={share_scenario} disabled={!ready}>
    Copy scenario link</button>
    <button type="button" onclick={download_brief} disabled={!ready}>
      Download policy brief</button> <span role="status">{share_message}</span></p>
  <details>
    <summary>Advanced parking assumptions</summary>
    <p>Adjust the central case. The site-capacity response stays fixed.</p>
    <label>Cost per parking space
      <select bind:value={parking_cost} disabled={!ready || setting !== 'central'}>
        <option value={15000}>$15,000</option><option value={30000}>$30,000</option>
        <option value={40000}>$40,000</option>
      </select>
    </label>
    <label>Construction response to lower costs
      <select bind:value={parking_response} disabled={!ready || setting !== 'central'}>
        <option value={0}>0</option><option value={0.5}>0.5</option>
        <option value={1}>1</option><option value={1.5}>1.5</option>
      </select>
    </label>
    <button type="button" onclick={() => {
      parking_cost = parking_default('avoidable_space_cost');
      parking_response = parking_default('cost_response_elasticity');
    }}>Reset parking assumptions</button>
    <p>Modeled statewide permit increase before timing and offsets:
      {(parking_rate(parking_cost, parking_response) * 100).toFixed(2)}%.</p>
  </details>
  <p class="small">Each stacked bar adds the selected reforms’ separate
    estimates through that year. If reforms apply to the same projects,
    some homes could be counted twice. The bars show additions above expected
    construction. The chart uses the estimated 2024 housing gap as a fixed
    reference. By 2031, the gap will likely change as the number of
    households and available homes changes.</p>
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
  <section class="central_summary" aria-labelledby="central_reform_title">
    <h3 id="central_reform_title">How many homes could each reform add?</h3>
    <p>Central estimates of additional net homes by the end of 2031.</p>
    <ReformBars rows={central_reforms} />
    <details>
      <summary>Ranges and calculations by reform</summary>
      <ul class="reform_ranges">
        {#each central as row}
          <li>
            <strong>{labels[row.scenario]}</strong>
            {#if row.status === 'benchmark_in_baseline'}
              <p>The benchmark rule is treated as already in the baseline.</p>
            {:else}
              <p>{range_labels[row.scenario]}:
                {homes(bound(row.scenario, 'low'))}–{homes(bound(row.scenario,
                  'high'))} additional homes.</p>
            {/if}
            <p>{evidence[row.scenario][2]}
              <a href={`${base}/methods/#${evidence[row.scenario][1]}`}>
                Evidence and assumptions</a>
            </p>
          </li>
        {/each}
      </ul>
    </details>
  </section>
  <p>Each reform is compared separately with the same baseline:
    <strong>{homes(central[0]?.baseline_additions)} net homes added</strong>
    without the additional reform. These conditional planning scenarios
    use measured housing data, research findings, and stated assumptions.</p>
  <details>
    <summary>State data availability</summary>
    <dl>
      <dt>Observed</dt>
      <dd>Census housing counts, ACS housing types, and building permits.
        <a href={`${base}/methods/#cost-adjusted-shortfalls`}>Source vintages</a></dd>
      <dt>Proxies</dt>
      <dd>Detached homes approximate lots that could be affected. Recent
        construction near mapped rail approximates where density could change.
        {is_pa ? 'Pennsylvania also uses a partial local zoning review.' :
          'Local zoning coverage is assumed where parcel data are unavailable.'}</dd>
      <dt>Assumptions and transferred evidence</dt>
      <dd>Parking rules that bind, builder response, completion time and
        local take-up. <a href={`${base}/methods/#national-benchmarks`}>
          See how those inputs vary</a>.</dd>
    </dl>
  </details>
  <p class="small">{#if shortfall > 0}
      An arrow marks bars that exceed the estimated 2024 gap.
      See the table for their full values.
    {:else}
      The 2024 model estimates a statewide gap of 0 homes. The chart
      uses a fixed scenario scale so you can still compare the bars.
    {/if}
    The transit density control holds the mapped area fixed.</p>
  <p>The rail range uses uncertainty from the source study. The parking
    range varies costs, coverage and the number of homes that fit on a site.
    None is a confidence interval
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
  .reform_controls { display: flex; gap: 6px 18px; flex-wrap: wrap;
    margin: 12px 0; }
  .reform_controls label { margin: 0; }
  .central_summary { margin-top: 28px; }
  .reform_ranges p { margin: 4px 0 12px; }
  .reform_swatch { display: inline-block; width: 0.75em; height: 0.75em;
    border-radius: 0.15em; }
  .gap_label { fill: var(--accent-dark); font-weight: bold; }
  .chart_scroll { margin-top: 1.5rem; width: 100%; max-width: 100%;
    overflow-x: auto; }
  svg { min-width: 620px; width: 100%; fill: currentColor;
    height: auto; display: block; }
</style>
