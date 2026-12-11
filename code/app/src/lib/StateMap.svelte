<script lang="ts">
  import { states } from './model';
  let { selected, onchange, disabled = false, expanded = false }: {
    selected: string; onchange: (fips: string) => void; disabled?: boolean; expanded?: boolean;
  } = $props();
</script>
<div class="state_tiles" class:expanded role="group" aria-label="Choose a state on the map">
  {#each states as state}
    <button style:left={`${(state.x * 25 + (state.y % 2) * 12.5)
        / 312.5 * 100}%`}
      style:top={`${state.y * 21 / 196 * 100}%`}
      aria-label={state.name} aria-pressed={selected === state.fips}
      title={state.name} {disabled} onclick={() => onchange(state.fips)}>
      {state.abbreviation}
    </button>
  {/each}
</div>
<p class="map_note">Each hexagon represents one state or DC.</p>
<style>
  .state_tiles { position: relative; width: 312.5px; max-width: 100%;
    aspect-ratio: 312.5 / 196; }
  .state_tiles.expanded { width: 750px; margin: 28px auto 8px; }
  .expanded button { font-size: clamp(12px, 2vw, 19px); font-weight: 650; }
  .expanded button::before { inset: 2px; background: var(--accent-soft); }
  .expanded button:hover::before { background: var(--secondary); }
  button { position: absolute; width: 7.68%; height: 14.286%;
    padding: 0; border: 0; border-radius: 0; font-size: 10px;
    background: transparent; isolation: isolate; }
  button::before { content: ''; position: absolute; inset: 0; z-index: -1;
    background: var(--secondary); clip-path: polygon(50% 0, 100% 25%,
      100% 75%, 50% 100%, 0 75%, 0 25%); }
  button:hover::before { background: var(--accent-soft); }
  button[aria-pressed='true'] { color: white; font-weight: 700; }
  button[aria-pressed='true']::before { background: var(--accent-dark); }
  button:focus-visible { z-index: 1; }
  .map_note { font-size: 11px; margin: 6px 0 0; }
</style>
