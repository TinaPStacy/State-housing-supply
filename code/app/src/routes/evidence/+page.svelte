<script lang="ts">
  import { base } from '$app/paths';import { onMount } from 'svelte';
  import { scenarios } from '$lib/model';
  import MovingChains from '$lib/MovingChains.svelte';
  let { data } = $props();
  let reform = $state('all');
  onMount(() => {
    const selected = new URLSearchParams(location.search).get('reform');
    if (scenarios.some(row => row.id === selected)) reform = selected!;
  });
  const label = (id: string) => scenarios.find(row => row.id === id)?.name
    ?? 'Cross-cutting evidence';</script>
<svelte:head><title>Research & data | State Housing Supply</title></svelte:head>
<main id="main" class="prose">
  <p class="eyebrow">RESEARCH & DATA</p>
  <MovingChains heading_level="h1" />
  <section class="notice" aria-labelledby="beyond_supply_heading">
    <h2 id="beyond_supply_heading">Why aren’t these reforms enough?</h2>
    <p>Households with extremely low incomes, including households with
      incomes below 30 percent of area median income (AMI), need deeply
      affordable homes. Public and assisted housing and rental assistance
      can reach people whom market-rate construction alone is unlikely
      to serve at rents they can afford.</p>
    <p>We also need less costly construction and operations, a skilled
      workforce, stronger household incomes, less income inequality,
      and financing and practical support for more types of housing
      providers, including homeowners adding ADUs.</p>
    <a href={`${base}/affordability/`}>What else needs to happen to make
      housing affordable to everyone? →</a>
  </section>
  <h2>The research behind the reform estimates</h2>
  <p class="lead">Find the studies behind the reform illustrations,
    what they measured, and the limits of applying them to your state.
    The inventory also includes studies reporting no effect.</p>
  <div class="notice">No single study applies to every state. Three
    studies set the reform effects in the simulator; how well they
    transfer to a given state is an assumption you control.</div>
  <p><a href={`${base}/data/evidence.csv`} download>Download evidence inventory CSV</a></p>
  <label for="reform">Filter by reform</label>
  <select id="reform" bind:value={reform}>
    <option value="all">All reforms</option>
    {#each scenarios as item}<option value={item.id}>{item.name}</option>{/each}
  </select>
  <h2>Extracted findings</h2>
  <div class="table_scroll"><table><thead><tr><th>Study</th><th>Outcome</th>
    <th>Reported estimate</th><th>Use in the model</th></tr></thead><tbody>
    {#each data.effects.filter(row => reform === 'all' || row.scenario === reform) as row}
      <tr><td><a href={row.source_url}>{row.authors} ({row.version})</a></td>
        <td>{row.outcome.replaceAll('_', ' ')}</td>
        <td>{row.estimate || 'Not extracted'} {row.unit.replaceAll('_', ' ')}</td>
        <td>{row.reason}</td></tr>
    {/each}</tbody></table></div>
  {#each data.evidence.filter(row => reform === 'all' || row.scenario === reform) as row}
    <section class="panel">
      <p class="eyebrow">{label(row.scenario)} · {row.country}</p>
      <h2>{row.case_name}</h2>
      <p>{row.design}</p>
      <p><strong>Evidence:</strong> {row.finding}</p>
      <p><strong>Key limitation:</strong> {row.limitation}</p>
      <a href={row.source_url} target="_blank" rel="noreferrer">
        Read source ↗</a>
    </section>
  {/each}
  <h2>Historical data</h2>
  <p>Census Population Estimates Program housing stock, using the revised
    2010–2019 intercensal series and Vintage 2025 for 2020–2025. Annual
    change at the 2020 join is omitted. The stock estimates incorporate
    permits, completion assumptions, manufactured homes, and losses.</p>
  <p><a href="https://www.census.gov/about/policies/copyright.html">
    Census reuse policy</a></p>
  <h2>USPS data</h2>
  <p>USPS residential addresses remain a potential validation source.
    Acquisition and sharing rights must be resolved before integration.
    No restricted USPS records are included in this site.</p>
  <h2>Policy status</h2>
  <p>Pennsylvania's local adoption inventory is pending. We do not yet
    classify any state as having fully adopted a benchmark reform.</p>
</main>
