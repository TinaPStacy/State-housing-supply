<script lang="ts">
  import { onMount } from 'svelte';
  import { base } from '$app/paths';
  import { equicity_url } from '$lib/site_links';
  import '../style.css';
  let { children } = $props();
  let palette = $state('equicity');
  const default_background = 'cream';
  let background = $state(default_background);
  let font = $state('georgia');
  let palette_ready = $state(false);
  const palettes = [
    { value: 'equicity', label: 'Equicity blush + lavender',
      colors: ['#967aab', '#d6a0af', '#95afc5'] },
    { value: 'purple', label: 'Purple + pink + baby blue',
      colors: ['#9470c4', '#f4b8d0', '#a6d5f5'] },
    { value: 'teal', label: 'Navy + teal',
      colors: ['#274c77', '#91c7bd', '#a6d5f5'] },
    { value: 'plum', label: 'Plum + sage',
      colors: ['#8c4f75', '#b9cfb2', '#f4b8d0'] }
  ];
  const backgrounds = [
    { value: 'blush', label: 'Equicity soft blush', color: '#faf5f7' },
    { value: 'parchment', label: 'Soft beige', color: '#f7f2e9' },
    { value: 'sage', label: 'Sage mist', color: '#eef4ef' },
    { value: 'stone', label: 'Cool stone', color: '#f1f2f4' },
    { value: 'cream', label: 'Warm white', color: '#fffdf8' },
    { value: 'white', label: 'White', color: '#ffffff' },
    { value: 'lavender', label: 'Soft lavender', color: '#f3eef9' },
    { value: 'pink', label: 'Light pink', color: '#fff0f4' },
    { value: 'blue', label: 'Baby blue', color: '#edf6fc' }
  ];
  const fonts = [
    { value: 'friendly', label: 'Original style',
      family: "'Trebuchet MS', 'Segoe UI', sans-serif" },
    { value: 'simple', label: 'Simple sans serif',
      family: "Arial, Helvetica, sans-serif" },
    { value: 'georgia', label: 'Georgia',
      family: "Georgia, 'Times New Roman', serif" },
    { value: 'comic', label: 'Comic Sans',
      family: "'Comic Sans MS', 'Comic Sans', cursive" }
  ];
  function apply_font(value: string) {
    font = value;
    document.documentElement.dataset.font = value;
    try {
      localStorage.setItem('housing_font_v2', value);
    } catch { /* Optional. */ }
  }
  function apply_background(value: string) {
    background = value;
    document.documentElement.dataset.background = value;
    try {
      localStorage.setItem('housing_background_v6', value);
    } catch { /* Optional. */ }
  }
  function apply_palette(value: string) {
    palette = value;
    document.documentElement.dataset.palette = value;
    try { localStorage.setItem('housing_palette_v3', value); } catch { /* Optional. */ }
  }
  onMount(() => {
    try {
      const saved = localStorage.getItem('housing_palette_v3');
      apply_palette(palettes.some(option => option.value === saved)
        ? saved! : 'equicity');
      const current_background = localStorage.getItem('housing_background_v6');
      const previous_background = localStorage.getItem('housing_background_v5')
        ?? localStorage.getItem('housing_background_v4')
        ?? localStorage.getItem('housing_background_v3');
      const saved_background = current_background ??
        (['blush', 'stone', 'pink', 'parchment'].includes(
          previous_background ?? '')
          ? default_background : previous_background);
      apply_background(backgrounds.some(option =>
        option.value === saved_background) ? saved_background! :
        default_background);
      // Start with the newly selected default, then retain future choices.
      const saved_font = localStorage.getItem('housing_font_v2');
      apply_font(fonts.some(option => option.value === saved_font)
        ? saved_font! : 'georgia');
    } catch { /* Keep the default when storage is unavailable. */ }
    palette_ready = true;
  });
</script>

<svelte:head>
  <link rel="icon" href={`${base}/images/equicity-research.svg`} />
</svelte:head>

<a class="skip" href="#main">Skip to content</a>
<header class="site_header">
  <div class="brand">
    <a href={equicity_url}>
      <img class="equicity_logo" src={`${base}/images/equicity-research.svg`}
        alt="EquiCity Research" width="180" height="66"/>
    </a>
    <a class="project_name" href={`${base}/`}>STATE HOUSING
      <span class="brand_light">NAVIGATOR</span></a>
  </div>
  <nav aria-label="Main navigation">
    <a href={`${base}/`}>The story</a>
    <a href={`${base}/dashboard/`}>Explore your state</a>
    <a href={`${base}/dashboard/?slide=1`}>Compare reforms</a>
    <a href={`${base}/methods/`}>Methods &amp; data</a>
    <a href={`${base}/evidence/`}>Research &amp; evidence</a>
    <a href={`${base}/affordability/`}>Affordability for all</a>
  </nav>
  <details class="palette_preview">
    <summary>Appearance settings</summary>
    <p class="palette_label">Graph and accent colors</p>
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
    <p class="palette_label">Page background</p>
    <div role="group" aria-label="Preview page backgrounds">
      {#each backgrounds as option}
        <button aria-pressed={background === option.value}
          disabled={!palette_ready}
          onclick={() => apply_background(option.value)}>
          <span class="palette_chips background_chip" aria-hidden="true">
            <span style:background={option.color}></span>
          </span>
          {option.label}
        </button>
      {/each}
    </div>
    <p class="palette_status" role="status">
      {backgrounds.find(option => option.value === background)?.label}
      background selected.
    </p>
    <p class="palette_label">Font</p>
    <div role="group" aria-label="Preview fonts">
      {#each fonts as option}
        <button aria-pressed={font === option.value}
          style:font-family={option.family} disabled={!palette_ready}
          onclick={() => apply_font(option.value)}>{option.label}</button>
      {/each}
    </div>
    <p class="palette_status" role="status">
      {fonts.find(option => option.value === font)?.label} selected.
      Font availability depends on your device.
    </p>
  </details>
</header>
{@render children()}
<footer>
  <span>State Housing Navigator</span>
  <div>
    <a href={equicity_url}>
      Made by EquiCity Research</a>
    <p>Christina Plerhoples Stacy, PhD · Founder and Principal<br />
      <a href="mailto:equicityresearch@gmail.com">equicityresearch@gmail.com</a>
    </p>
  </div>
  <a href={equicity_url}>
    <img class="footer_logo" src={`${base}/images/equicity-research.svg`}
      alt="EquiCity Research" width="210" height="77" loading="lazy"/>
  </a>
</footer>
