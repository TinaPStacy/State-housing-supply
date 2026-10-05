<script lang="ts">
  import { base } from '$app/paths';
  import '../style.css';
  let { children } = $props();
</script>

<a class="skip" href="#main">Skip to content</a>
<header class="site_header">
  <a class="brand" href={`${base}/`}>
    <span class="brand_icon" aria-hidden="true">▥</span>
    STATE HOUSING <span class="brand_light">SUPPLY</span>
  </a>
  <nav aria-label="Main navigation">
    <a href={`${base}/`}>The housing story</a>
    <a href={`${base}/dashboard/`}>Dashboard</a>
    <a href={`${base}/methods/`}>Methods</a>
    <a href={`${base}/evidence/`}>Evidence & data</a>
  </nav>
</header>
{@render children()}
<footer>
  <span>State Housing Supply · Research preview</span>
  <span>Transparent assumptions. Reproducible analysis.</span>
</footer>
