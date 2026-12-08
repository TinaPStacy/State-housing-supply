<script lang="ts">
  import { base } from '$app/paths';
</script>

<svelte:head>
  <title>EquiCity Research, LLC</title>
  <meta name="description" content="Independent research and policy analysis
    on housing, land use, transportation, and economic development." />
</svelte:head>

<main id="main" class="prose">
  <section class="firm" aria-labelledby="firm_title">
    <img src={`${base}/images/equicity-research.svg`} width="600" height="220"
      alt="" />
    <h1 id="firm_title">EquiCity Research, LLC</h1>
    <p class="lead">Independent research on housing, transportation,
      and economic opportunity.</p>
    <p>EquiCity Research is a woman-owned research and consulting firm.
      We use data and policy analysis to help communities understand what
      shapes housing affordability, access to opportunity, and local growth.</p>
  </section>

  <section aria-labelledby="founder">
    <h2 id="founder">Christina Plerhoples Stacy, PhD</h2>
    <p class="role">Founder and Principal</p>
    <p>Christina is an urban economist whose research examines how housing,
      land use, and transportation policies affect affordability and access
      to opportunity.</p>
    <p><a href="mailto:equicityresearch@gmail.com">equicityresearch@gmail.com</a></p>
    <p><a href="https://www.urban.org/author/christina-plerhoples-stacy">
      View Christina’s professional profile and photo</a>.</p>
  </section>

  <section aria-labelledby="featured_work">
    <h2 id="featured_work">Featured project</h2>
    <p><a href={`${base}/`}>State Housing Navigator</a> shows how five
      housing reforms could affect supply in all 50 states and DC.</p>
  </section>
</main>

<style>
  main { max-width: 780px; }
  .firm { padding-bottom: 1.5rem; border-bottom: 1px solid var(--accent-soft); }
  img { display: block; width: min(100%, 300px); height: auto; }
  h1 { font-size: clamp(2rem, 6vw, 3.25rem); margin-bottom: 0.6rem; }
  .lead { font-size: clamp(1.2rem, 3vw, 1.55rem); color: var(--accent-dark); }
  .role { color: var(--accent-dark); margin-top: -0.5rem; }
  p { max-width: 62ch; overflow-wrap: anywhere; }
</style>
