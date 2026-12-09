<script lang="ts">
  import { format_number } from './model';

  let { rows, round_to = 1 }: {
    rows: { label: string; color: string; homes: number | null }[];
    round_to?: number;
  } = $props();

  let largest = $derived(Math.max(1, ...rows.map(row => row.homes ?? 0)));
</script>

<ul class="reform_bars" role="list">
  {#each rows as row (row.label)}
    <li>
      <span class="reform_label">{row.label}</span>
      <div class="track">
        <div class="bar" aria-hidden="true"
          style:width={`${(row.homes ?? 0) / largest * 100}%`}
          style:background={row.color}></div>
        <span class="bar_value">{row.homes === null
          ? 'Unavailable' : row.homes > 0 && row.homes < (round_to === 1 ? 1 : round_to / 2)
            ? `<${format_number(round_to)}`
            : format_number(Math.round(row.homes / round_to) * round_to)}</span>
      </div>
    </li>
  {/each}
</ul>

<style>
  .reform_bars { list-style: none; margin: 16px 0; padding: 0;
    display: grid; gap: 8px; }
  li { display: grid; grid-template-columns: minmax(0, 12rem) minmax(0, 1fr);
    align-items: center; gap: 4px 10px; font-size: 14px; line-height: 1.25; }
  .track { display: flex; align-items: center; min-height: 18px;
    padding-right: 6rem; border-left: 1px solid var(--accent-dark); }
  .bar { flex: 0 0 auto; height: 14px; }
  .bar_value { margin-left: 6px; font-weight: 600;
    font-variant-numeric: tabular-nums; white-space: nowrap; }
  @media (max-width: 980px) {
    li { grid-template-columns: 1fr; }
  }
</style>
