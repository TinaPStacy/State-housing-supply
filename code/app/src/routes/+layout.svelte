<script lang="ts">
  import { base } from '$app/paths';
  import { equicity_url } from '$lib/site_links';
  import '../style.css';
  let { children } = $props();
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
    <a href={`${base}/story/states/`}>Explore your state</a>
    <a href={`${base}/dashboard/?slide=1`}>Compare reforms</a>
    <a href={`${base}/methods/`}>Methods &amp; data</a>
    <a href={`${base}/evidence/`}>Research &amp; evidence</a>
    <a href={`${base}/affordability/`}>Affordability for all</a>
  </nav>
  <div class="header_actions">
    <a class="language_link" href={`${base}/language/es/`} lang="es">
      Español
    </a>
    <a class="primary skip_state_link" href={`${base}/dashboard/?slide=1`}>
      Skip to my state →
    </a>
  </div>
</header>
{@render children()}
<footer>
  <span>State Housing Navigator</span>
  <div>
    <strong>Created by Christina Plerhoples Stacy, PhD, and Brian Stacy, PhD</strong>
    <p>Christina is the founder of <a href={equicity_url}>EquiCity Research</a>.<br />
      <a href="mailto:equicityresearch@gmail.com">equicityresearch@gmail.com</a>
    </p>
  </div>
  <a href={equicity_url}>
    <img class="footer_logo" src={`${base}/images/equicity-research.svg`}
      alt="EquiCity Research" width="210" height="77" loading="lazy"/>
  </a>
</footer>
