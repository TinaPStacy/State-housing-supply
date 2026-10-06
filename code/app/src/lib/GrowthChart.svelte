<script lang="ts">
  let { state_name, state_rate, national_rate }: {
    state_name: string; state_rate: number; national_rate: number;
  } = $props();
  const percent = (value: number) => `${value.toFixed(1)}%`;
  let minimum = $derived(Math.min(0, state_rate, national_rate));
  let maximum = $derived(Math.max(1, state_rate, national_rate));
  let span = $derived(maximum - minimum);
  const position = (value: number) => 40 + (value - minimum) / span * 365;
</script>
<svg id="housing_chart" xmlns="http://www.w3.org/2000/svg"
  viewBox="0 0 520 310" role="img"
  aria-label={`${state_name} housing growth ${percent(state_rate)},
    United States ${percent(national_rate)}, 2020 to 2025`}>
  <title>Housing-stock growth, 2020–2025</title>
  <rect width="520" height="310" fill="white" />
  <text x="25" y="30" font-size="20">Housing-stock growth, 2020–2025</text>
  {#each [{ name: state_name, rate: state_rate, color: 'var(--accent)' },
    { name: 'United States', rate: national_rate, color: 'var(--secondary)' }]
    as row, index}
    <text x="40" y={75 + index * 90} font-size="17">{row.name}</text>
    <rect x={Math.min(position(0), position(row.rate))}
      y={88 + index * 90} width={Math.abs(row.rate) / span * 365}
      height="30" fill={row.color} />
    <text x={position(row.rate) + 9} y={109 + index * 90}
      font-size="18">{percent(row.rate)}</text>
  {/each}
  <text x="25" y="255" font-size="14">Comparison, not a housing-need target.</text>
  <text x="25" y="280" font-size="13">Source: Census PEP, Vintage 2025.</text>
</svg>
