<script lang="ts">let { data } = $props();</script>
<svelte:head><title>Evidence & data | State Housing Supply</title></svelte:head>
<main id="main" class="prose">
  <p class="eyebrow">EVIDENCE & DATA</p>
  <h1>Trace the research.</h1>
  <p class="lead">Candidate reforms are assessed for policy fit,
    implementation, identification, and transferability.</p>
  <div class="notice">All entries are screening records. Inclusion does
    not imply that a study's coefficient can be used in this simulator.</div>
  <p><a href="/data/evidence.csv" download>Download evidence inventory CSV</a></p>
  {#each data.evidence as row}
    <section class="panel">
      <p class="eyebrow">{row.scenario} · {row.country}</p>
      <h2>{row.case_name}</h2>
      <p>{row.design}</p>
      <p><strong>Evidence:</strong> {row.finding}</p>
      <p><strong>Key limitation:</strong> {row.limitation}</p>
      <a href={row.source_url} target="_blank" rel="noreferrer">
        Read source ↗</a>
    </section>
  {/each}
  <h2>Historical data</h2>
  <p>Census American Community Survey one-year table B25001, total housing
    units (B25001_001E) and margin of error (B25001_001M). The fixed initial
    window is 2005–2024, excluding 2020. Data are retrieved through the
    Census API and stored with their source vintage.</p>
  <p><a href="https://api.census.gov/data/2024/acs/acs1/groups/B25001.html">
    Census variable documentation</a> ·
    <a href="https://www.census.gov/about/policies/copyright.html">
      Census reuse policy</a></p>
  <h2>USPS data</h2>
  <p>USPS residential addresses remain a potential validation source.
    Acquisition and sharing rights must be resolved before integration.
    No restricted USPS records are included in this site.</p>
  <h2>Policy status</h2>
  <p>Pennsylvania's local adoption inventory is pending. We do not yet
    classify any state as having fully adopted a benchmark reform.</p>
</main>
