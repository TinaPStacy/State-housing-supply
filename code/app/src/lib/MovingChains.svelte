<script lang="ts">
  import type { Snippet } from 'svelte';
  let { heading_level = 'h2', children }: {
    heading_level?: 'h1' | 'h2'; children?: Snippet;
  } = $props();
</script>
<section class="moving_chains" aria-labelledby="moving_chain_heading">
  <p class="eyebrow">WHY SUPPLY MATTERS</p>
  <svelte:element this={heading_level} id="moving_chain_heading">
    Why would new housing make housing more affordable?
  </svelte:element>
  <p class="chain_lead">A new home can create opportunities beyond the
    household that moves into it, even when that home is expensive.</p>
  <ol>
    <li><strong>A household moves into a new home.</strong> With more
      options, some households can choose a home that better meets their
      needs instead of competing for existing, less expensive homes.</li>
    <li><strong>The home they leave becomes available.</strong> Another
      household can move into it, freeing up its previous home in turn.</li>
    <li><strong>The chain reaches other parts of the market.</strong>
      These moves can open up homes in neighborhoods where residents have
      lower incomes and reduce competition for existing housing.</li>
  </ol>
  <p>Evan Mast’s <a href="https://doi.org/10.1016/j.jue.2021.103383">
    US moving-chain study (2023)</a> and
    <a href="https://doi.org/10.1016/j.jue.2022.103528">Bratu, Harjunen,
    and Saarimaa’s Helsinki study (2023)</a> trace these connections.
    Their findings show that new market-rate housing can benefit people
    beyond those who occupy the new buildings.</p>
  <p class="chain_limit">The studies track moves and neighborhood incomes.
    They do not show that every vacated home becomes affordable to a
    household with a lower income. Chains can end when a household forms
    or someone moves from outside the area. Public and assisted housing,
    preservation, and income supports remain essential.</p>
  {@render children?.()}
</section>
<style>
  .moving_chains { max-width: 1000px; margin: 40px auto;
    padding: 36px; background: var(--secondary-soft);
    border-radius: 12px; }
  h1, h2 { font-size: clamp(28px, 3.5vw, 40px); line-height: 1.15; }
  .chain_lead { font-size: 20px; }
  ol { padding-left: 24px; }
  li { padding-left: 8px; margin: 20px 0; line-height: 1.6; }
  .chain_limit { font-size: 15px; }
  @media (max-width: 600px) { .moving_chains { padding: 24px 20px; } }
</style>
