<script lang="ts">
  import { onMount } from 'svelte';
  import { base } from '$app/paths';
  import '../style.css';
  let { children } = $props();
  let palette = $state('purple');
  let palette_ready = $state(false);
  const palettes = [
    { value: 'purple', label: 'Purple + pink + baby blue',
      colors: ['#9470c4', '#f4b8d0', '#a6d5f5'] },
    { value: 'teal', label: 'Navy + teal',
      colors: ['#274c77', '#91c7bd', '#a6d5f5'] },
    { value: 'plum', label: 'Plum + sage',
      colors: ['#8c4f75', '#b9cfb2', '#f4b8d0'] }
  ];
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
    <a href={`${base}/evidence/`}>Research</a>
  </nav>
</header>
<details class="palette_preview">
  <summary>Try colors</summary>
  <div role="group" aria-label="Preview color combinations">
    {#each palettes as option}
      <button aria-pressed={palette === option.value}
        disabled={!palette_ready}
        onclick={() => apply_palette(option.value)}>
        <span class="palette_chips" aria-hidden="true">
          {#each option.colors as color}
            <span style:background={color}></span>
          {/each}
        </span>
        {option.label}
      </button>
    {/each}
  </div>
  <p class="palette_status" role="status">
    {palettes.find(option => option.value === palette)?.label} selected.
    Applies to graphs, illustrations, and page accents.
  </p>
</details>
{@render children()}
<footer>
  <span>State Housing Supply · Research preview</span>
  <span>Made by the Stacy family: Tina, Brian, Tuli, and Caleb.</span>
</footer>
