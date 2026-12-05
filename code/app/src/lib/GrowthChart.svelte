<script lang="ts">
  let { chart_id = 'housing_chart', state_name, state_rate, national_rate, peers = [] }: {
    chart_id?: string;
    state_name: string; state_rate: number; national_rate: number;
    peers?: { name: string; rate: number }[];
  } = $props();
  let rows = $derived([
    { name: state_name, rate: state_rate, color: 'var(--accent)' },
    { name: 'United States', rate: national_rate,
      color: 'var(--secondary-dark)' },
    ...peers.map(row => ({ ...row, color: 'var(--secondary)' }))
  ]);
  const percent = (value: number) => `${value.toFixed(1)}%`;
  let minimum = $derived(Math.min(0, ...rows.map(row => row.rate)));
  let maximum = $derived(Math.max(1, ...rows.map(row => row.rate)));
  let span = $derived(maximum - minimum);
  const position = (value: number) => 40 + (value - minimum) / span * 365;
</script>
<svg id={chart_id} xmlns="http://www.w3.org/2000/svg"
  viewBox="0 0 520 560" role="img"
  aria-label={`Housing growth, 2020 to 2025: ${rows.map(row =>
    `${row.name} ${percent(row.rate)}`).join(', ')}`}>
  <title>Housing-stock growth, 2020–2025</title>
  <rect width="520" height="560" fill="white" />
  <text x="25" y="30" font-size="20">Housing-stock growth, 2020–2025</text>
  {#each rows as row, index}
    <text x="40" y={70 + index * 70} font-size="17">{row.name}</text>
    <rect x={Math.min(position(0), position(row.rate))}
      y={80 + index * 70} width={Math.abs(row.rate) / span * 365}
      height="24" fill={row.color} />
    <text x={position(row.rate) + 9} y={99 + index * 70}
      font-size="18">{percent(row.rate)}</text>
  {/each}
  <text x="25" y="505" font-size="14">Peers matched on size, income, and region.</text>
  <text x="25" y="535" font-size="13">Source: Census PEP, Vintage 2025.</text>
</svg>
