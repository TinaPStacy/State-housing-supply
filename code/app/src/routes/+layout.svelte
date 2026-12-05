<script lang="ts">
  import { onMount } from 'svelte';
  import { base } from '$app/paths';
  import '../style.css';
  let { children } = $props();
  let palette = $state('purple');
  let palette_ready = $state(false);
  function apply_palette(value: string) {
    palette = value;
    document.documentElement.dataset.palette = value;
    try { localStorage.setItem('housing_palette', value); } catch { /* Optional. */ }
  }
  onMount(() => {
    try {
      const saved = localStorage.getItem('housing_palette');
      if (saved && ['purple', 'teal', 'plum'].includes(saved)) {
        apply_palette(saved);
      }
    } catch { /* Keep the default when storage is unavailable. */ }
    palette_ready = true;
  });
</script>

<a class="skip" href="#main">Skip to content</a>
<header class="site_header">
  <a class="brand" href={`${base}/`}>
    <span class="brand_icon" aria-hidden="true">▥</span>
    STATE HOUSING <span class="brand_light">SUPPLY</span>
  </a>
  <nav aria-label="Main navigation">
    <a href={`${base}/`}>The story</a>
    <a href={`${base}/dashboard/`}>Your state</a>
    <a href={`${base}/methods/`}>Methods</a>
    <a href={`${base}/evidence/`}>Evidence</a>
  </nav>
</header>
<details class="palette_preview">
  <summary>Try colors</summary>
  <div role="group" aria-label="Preview color combinations">
    {#each [['purple', 'Purple + pink + baby blue'], ['teal', 'Navy + teal'],
      ['plum', 'Plum + sage']] as [value, label]}
      <button aria-pressed={palette === value}
        disabled={!palette_ready}
        onclick={() => apply_palette(value)}>{label}</button>
    {/each}
  </div>
</details>
{@render children()}
<footer>
  <span>State Housing Supply · Research preview</span>
  <span>Transparent assumptions. Reproducible analysis.</span>
</footer>
