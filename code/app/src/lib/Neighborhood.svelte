<script lang="ts">
  let { stage = 0 }: { stage?: number } = $props();
  const labels = ['Starting neighborhood', 'Missing middle',
    'Transit-oriented density', 'Parking reform', 'Backyard cottage',
    'Lower development fees'];
  const sites = [-1, 3, 2, 7, 4, 5];
  const before = [0, 1, 1, 0, 1, 1];
  const after = [0, 4, 8, 4, 2, 1];
</script>
<figure class="neighborhood_visual">
  <p class="eyebrow">ILLUSTRATION, NOT AN ESTIMATE</p>
  <svg viewBox="0 0 480 490" role="img"
    aria-label={`${labels[stage]}: nine lots, separate illustrative example`}>
    <title>{labels[stage]}</title>
    <desc>Each reform starts from the same neighborhood. Only the outlined
      site changes. Examples are not added together. A train icon marks
      the transit stop.</desc>
    <g aria-hidden="true" transform="translate(18, 3)">
      <rect x="3" y="1" width="28" height="29" rx="7"
        fill="var(--accent-dark)" />
      <rect x="7" y="6" width="20" height="11" rx="2"
        fill="var(--secondary-soft)" />
      <path d="M17 6 V17" stroke="var(--accent-dark)" stroke-width="2" />
      <circle cx="10" cy="24" r="2" fill="var(--secondary-soft)" />
      <circle cx="24" cy="24" r="2" fill="var(--secondary-soft)" />
      <path d="M10 29 L5 36 M24 29 L29 36 M8 33 H26"
        fill="none" stroke="var(--accent-dark)" stroke-width="2" />
    </g>
    <text x="62" y="27">Transit stop</text>
    {#each Array(9) as _, index}
      {@const selected = index === sites[stage]}
      {@const homes = selected ? after[stage] : index === 7 ? 0 : 1}
      <g data-lot={index}
        transform={`translate(${index % 3 * 155 + 10},${Math.floor(index / 3) * 145 + 48})`}>
        <rect width="140" height="130" rx="8"
          fill={selected ? 'var(--accent-soft)' : 'var(--secondary-soft)'}
          stroke={selected ? 'var(--accent-dark)' : 'var(--secondary)'}
          stroke-width={selected ? 3 : 1} />
        {#if homes === 0}
          <rect x="20" y="20" width="100" height="70" fill="#d5dce4" />
          {#each [0, 1, 2] as space}
            <path d={`M${35 + space * 30} 30 V80`} stroke="white"
              stroke-width="3" />
          {/each}
          <text x="70" y="117" text-anchor="middle">Parking</text>
        {:else if selected && stage === 4}
          <path d="M16 57 L45 30 L74 57 V94 H16 Z"
            fill="var(--secondary-dark)" />
          <path d="M82 69 L104 48 L126 69 V94 H82 Z"
            fill="var(--accent-dark)" />
          <text x="70" y="117" text-anchor="middle">Home + ADU</text>
        {:else if selected && stage === 5}
          <text x="70" y="55" text-anchor="middle">$50,000 fee</text>
          <text x="70" y="88" text-anchor="middle">↓ $25,000</text>
        {:else if homes === 1}
          <path d="M37 55 L70 25 L103 55 V93 H37 Z"
            fill="var(--secondary-dark)" />
          <rect x="64" y="69" width="14" height="24" fill="var(--secondary-soft)" />
          <text x="70" y="117" text-anchor="middle">1 home</text>
        {:else}
          <rect x="30" y={homes === 8 ? 12 : 35} width="80"
            height={homes === 8 ? 84 : 61} rx="3" fill="var(--accent-dark)" />
          {#each Array(homes) as _, home}
            <rect x={44 + home % 2 * 35}
              y={(homes === 8 ? 20 : 48) + Math.floor(home / 2) * 18}
              width="15" height="11" fill="var(--secondary-soft)" />
          {/each}
          <text x="70" y="117" text-anchor="middle">{homes} homes</text>
        {/if}
      </g>
    {/each}
  </svg>
  <p class="small">Separate examples. Counts illustrate the mechanism,
    not typical project sizes or predicted policy effects.</p>
  <figcaption aria-live="polite">
    {#if stage === 0}Nine lots: eight homes and one parking site.
    {:else if stage === 5}An example project saves $25,000 per home.
    {:else}Selected site: {before[stage]} before → {after[stage]} after
      · +{after[stage] - before[stage]} net homes{/if}
  </figcaption>
</figure>
