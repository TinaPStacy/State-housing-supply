<script lang="ts">
  import { states } from './model';
  let { selected, onchange, disabled = false }: {
    selected: string; onchange: (fips: string) => void; disabled?: boolean;
  } = $props();
</script>
<div class="state_tiles" role="group" aria-label="Choose a state on the map">
  {#each states as state}
    <button style={`grid-column:${state.x + 1};grid-row:${state.y + 1}`}
      aria-label={state.name} aria-pressed={selected === state.fips}
      title={state.name} {disabled} onclick={() => onchange(state.fips)}>
      {state.abbreviation}
    </button>
  {/each}
</div>
<p class="map_note">Schematic state map · includes DC</p>
<style>
  .state_tiles { display: grid; grid-template-columns: repeat(12, 24px);
    grid-template-rows: repeat(9, 24px); gap: 2px; }
  button { padding: 0; border-radius: 3px; font-size: 10px;
    background: #e5f2fc; border-color: var(--secondary); }
  button[aria-pressed='true'] { background: var(--accent-dark); color: white;
    border-color: var(--accent-dark); font-weight: 700; }
  .map_note { font-size: 11px; margin: 6px 0 0; }
</style>
