<script lang="ts">
  import { base } from '$app/paths';
  import { aerial_highlights } from './aerial_highlights';
  type Row = Record<string, string>;
  let { sites, story }: { sites: Row[]; story: Row[] } = $props();

  // Reform groups in the order the homepage introduces them.
  const groups = [
    { id: 'missing_middle', name: 'More homes per lot' },
    { id: 'transit_density', name: 'Homes near transit' },
    { id: 'parking', name: 'Parking reform' },
    { id: 'adu', name: 'Accessory dwelling units' },
    { id: 'development_fees', name: 'Lower development fees' },
    { id: 'code_rewrite', name: 'Rewriting the whole code' }
  ];
  type Step = { kind: 'group' | 'card'; group: string; site: Row;
    year: string; card?: Row };

  // One flat list of scroll steps: a heading per reform group, then the
  // cards for each place in that group. The pinned image follows the list.
  let steps = $derived(groups.flatMap(group => {
    const members = sites.filter(site => site.reform_group === group.id);
    if (members.length === 0) return [];
    const cards = members.flatMap(site => story
      .filter(row => row.site_id === site.site_id)
      .sort((a, b) => +a.step - +b.step)
      .map(row => ({ kind: 'card', group: group.id, site, year: row.year,
        card: row }) as Step));
    return [{ kind: 'group', group: group.id, site: members[0],
      year: cards[0]?.year ?? '' } as Step, ...cards];
  }));
  let frames = $derived(steps.filter(step => step.kind === 'card'));
  let index = $state(0);
  let current = $derived(steps[Math.min(index, steps.length - 1)]);
  let override_year = $state('');
  let show_highlights = $state(true);
  let highlight = $derived(aerial_highlights[current?.site.site_id ?? '']);
  let site_frames = $derived(frames.filter(frame =>
    frame.site.site_id === current?.site.site_id)
    .sort((first, second) => +first.year - +second.year));
  let displayed = $derived(site_frames.find(frame =>
    frame.year === override_year) ?? current);
  let earliest = $derived(site_frames[0]);
  let latest = $derived(site_frames.at(-1));
  let steps_element: HTMLElement | undefined = $state();

  const frame_key = (step: Step) => `${step.site.site_id}_${step.year}`;
  // A new story step resumes the automatic image sequence.
  $effect(() => {
    if (index >= 0) override_year = '';
  });
  function phase(step: Step) {
    const gap = +step.year - +step.site.reform_year;
    if (gap < 0) return 'Before the reform';
    if (gap === 0) return 'Reform year';
    return `${gap} year${gap === 1 ? '' : 's'} after the reform`;
  }
  // A bar about a fifth of the frame width, drawn to the image width.
  const scale_m = (site: Row) => +site.width_m >= 2000 ? 500
    : +site.width_m >= 600 ? 200 : 100;
  function jump(target: number) {
    steps_element?.querySelector(`[data-satellite-step="${target}"]`)
      ?.scrollIntoView({ block: 'center' });
  }

  $effect(() => {
    if (!steps_element || steps.length === 0) return;
    const observer = new IntersectionObserver(entries => {
      for (const entry of entries) {
        if (entry.isIntersecting) {
          index = Number((entry.target as HTMLElement).dataset.satelliteStep);
        }
      }
    }, { rootMargin: '-40% 0px -40% 0px', threshold: 0 });
    steps_element.querySelectorAll('[data-satellite-step]')
      .forEach(element => observer.observe(element));
    return () => observer.disconnect();
  });
</script>

{#if current}
<section class="satellite_story" aria-label="Neighborhoods after reform">
  <nav class="satellite_chapters" aria-label="Jump to a reform or place">
    {#each groups as group}
      {@const first = steps.findIndex(step => step.group === group.id)}
      {#if first >= 0}
        <div class="chapter" class:active={current.group === group.id}>
          <button type="button" class="chapter_name"
            aria-current={current.group === group.id ? 'step' : undefined}
            onclick={() => jump(first)}>{group.name}</button>
          <span class="chapter_places">
            {#each sites.filter(site => site.reform_group === group.id) as site}
              <button type="button"
                class:here={current.site.site_id === site.site_id &&
                  current.kind === 'card'}
                onclick={() => jump(steps.findIndex(step =>
                  step.kind === 'card' &&
                  step.site.site_id === site.site_id))}>{site.place}</button>
            {/each}
          </span>
        </div>
      {/if}
    {/each}
  </nav>
  <div class="satellite_layout">
    <figure class="satellite_visual">
      {#if earliest && latest}
        <div class="image_comparison" role="group"
          aria-label={`Compare before and after views of ${current.site.place}`}>
          <button type="button" aria-pressed={displayed.year === earliest.year}
            onclick={() => override_year = earliest.year}>
            {+earliest.year >= +current.site.reform_year ? 'Earlier' : 'Before'}
            ({earliest.year})</button>
          <button type="button" aria-pressed={displayed.year === latest.year}
            onclick={() => override_year = latest!.year}>
            {+earliest.year >= +current.site.reform_year ? 'Later' : 'After'}
            ({latest.year})</button>
          {#if highlight}
            <button type="button" aria-pressed={show_highlights}
              onclick={() => show_highlights = !show_highlights}>
              Highlight changes
            </button>
          {/if}
        </div>
        <p class="comparison_note">Lighting can differ between photos.
          {#if +earliest.year > +current.site.reform_year}
            Both views are after the {current.site.reform_year} reform.
          {/if}
        </p>
      {/if}
      <div class="satellite_frame"
        style={`--ratio: ${+current.site.width_m / +current.site.height_m}`}>
        {#each frames as frame, position}
          <img src={`${base}/images/satellite/${frame_key(frame)}.webp`}
            alt={frame.card?.alt_text}
            class:visible={frame_key(frame) === frame_key(displayed)}
            aria-hidden={frame_key(frame) !== frame_key(displayed)}
            loading={position < 2 ? 'eager' : 'lazy'} decoding="async" />
        {/each}
        {#if highlight && show_highlights}
          <svg class="aerial_highlight" viewBox="0 0 100 100"
            preserveAspectRatio="none" aria-hidden="true">
            <polygon points={highlight.points} class="outline_back" />
            <polygon points={highlight.points} class="outline_front" />
          </svg>
        {/if}
        <div class="satellite_label" aria-live="polite">
          <span class="satellite_place">{current.site.place}</span>
          <span class="satellite_year">{displayed.year}</span>
          <span>{phase(displayed)}</span>
        </div>
        <div class="satellite_scale" aria-hidden="true"
          style={`width: ${scale_m(current.site) / +current.site.width_m * 100}%`}>
          <span></span>{scale_m(current.site)} m
        </div>
      </div>
      <figcaption>
        {#if highlight && show_highlights}
          <span class="highlight_caption">
            <span class="outline_key" aria-hidden="true"></span>
            {highlight.description} The outline marks the same area in both
            photos.
          </span>
        {/if}
        {current.site.place}: {current.site.reform_name}
        ({current.site.reform_year}). The photos illustrate neighborhood
        change. Imagery: {current.site.credit}.
      </figcaption>
    </figure>
    <div class="satellite_steps" bind:this={steps_element}>
      {#each steps as step, position}
        {#if step.kind === 'group'}
          <div class="group_card" data-satellite-step={position}>
            <p class="eyebrow">REFORM</p>
            <h3>{groups.find(group => group.id === step.group)?.name}</h3>
            <p>{sites.filter(site => site.reform_group === step.group)
              .map(site => site.place).join(', ')}</p>
          </div>
        {:else}
          {@const last = steps[position + 1]?.site.site_id !==
            step.site.site_id}
          <div class="scene_copy" data-satellite-step={position}>
            <p class="eyebrow">{step.site.place.toUpperCase()} · {step.year}</p>
            <h3>{step.card?.heading}</h3>
            <p>{step.card?.body}</p>
            {#if last}
              <p class="small"><a href={step.site.study_url} target="_blank"
                rel="noreferrer">Read {step.site.study_label} ↗</a></p>
            {/if}
          </div>
        {/if}
      {/each}
    </div>
  </div>
</section>
{/if}

<style>
  .satellite_chapters { position: sticky; top: 48px; z-index: 2;
    display: flex; gap: 6px 18px; flex-wrap: wrap; padding: 10px 0;
    margin: 14px 0 8px; background: var(--page-bg);
    border-bottom: 1px solid #ded9eb; }
  .chapter { display: flex; flex-direction: column; gap: 2px; opacity: 0.6; }
  .chapter.active { opacity: 1; }
  .chapter button { border: 0; background: none; padding: 2px 0;
    text-align: left; cursor: pointer; }
  .chapter_name { font-weight: 600; font-size: 14px; }
  .chapter.active .chapter_name { color: var(--accent-dark); }
  .chapter_places { display: flex; gap: 10px; font-size: 13px; }
  .chapter_places button { color: #535d76; text-decoration: underline;
    text-decoration-color: transparent; text-underline-offset: 3px; }
  .chapter_places button.here { color: var(--accent-dark);
    text-decoration-color: currentColor; }
  .satellite_layout { display: grid; position: relative;
    grid-template-columns: minmax(0, 1.45fr) minmax(0, 1fr);
    gap: clamp(24px, 5vw, 70px); }
  .satellite_visual { position: sticky; top: 150px; align-self: start;
    margin: 0; }
  .image_comparison { display: flex; flex-wrap: wrap; gap: 6px; }
  .image_comparison button { min-height: 44px; font-size: 14px; }
  .image_comparison [aria-pressed='true'] {
    background: var(--accent-dark); color: white;
    border-color: var(--accent-dark); }
  .comparison_note { font-size: 12px; line-height: 1.4;
    margin: 8px 0 12px; }
  /* Cap width, not height, so the image is never cropped off scale. */
  .satellite_frame { position: relative; width: 100%;
    aspect-ratio: var(--ratio); max-width: calc(62svh * var(--ratio));
    overflow: hidden; background: #d9d6cf; }
  .satellite_frame img { position: absolute; inset: 0; width: 100%;
    height: 100%; object-fit: fill; opacity: 0; }
  .satellite_frame img.visible { opacity: 1; }
  .aerial_highlight { position: absolute; inset: 0; width: 100%;
    height: 100%; pointer-events: none; }
  .aerial_highlight polygon { fill: none; stroke-linejoin: round;
    vector-effect: non-scaling-stroke; }
  .outline_back { stroke: #20262d; stroke-width: 5px; }
  .outline_front { stroke: #ffe27b; stroke-width: 2.5px; }
  .highlight_caption { display: block; margin-bottom: 4px;
    color: var(--ink, #242031); }
  .outline_key { display: inline-block; width: 10px; height: 10px;
    border: 2px solid #ffe27b; outline: 1px solid #20262d;
    background: #20262d; margin-right: 4px; }
  .satellite_label { position: absolute; top: 12px; left: 12px;
    display: flex; flex-direction: column; padding: 8px 12px;
    background: rgba(255, 255, 255, 0.9); color: #303750; font-size: 14px; }
  .satellite_place { font-size: 12px; font-weight: 600;
    letter-spacing: 0.06em; text-transform: uppercase; }
  .satellite_year { font-size: 30px; font-weight: 600;
    color: var(--accent-dark); line-height: 1.1; }
  /* The inline width is a share of the frame, so the bar is to scale. */
  .satellite_scale { position: absolute; bottom: 12px; right: 12px;
    text-align: center; color: white; font-size: 13px;
    text-shadow: 0 1px 2px black; }
  .satellite_scale span { display: block; height: 6px;
    border: 2px solid white; border-top: 0;
    box-shadow: 0 1px 2px black; margin-bottom: 3px; }
  figcaption { font-size: 12px; line-height: 1.5; color: #535d76;
    margin-top: 12px; }
  .satellite_steps > div { min-height: 75svh; display: flex;
    flex-direction: column; justify-content: center; }
  .satellite_steps h3 { font-size: 26px; margin: 4px 0 8px; }
  .group_card h3 { font-size: 34px; color: var(--accent-dark); }
  .group_card p:last-child { font-size: 18px; color: #535d76; }
  @media (max-width: 700px) {
    .satellite_chapters { flex-wrap: nowrap; overflow-x: auto; }
    .chapter { flex: 0 0 auto; }
    .satellite_layout { display: block; }
    .satellite_visual { top: 108px; z-index: 1; padding: 8px 0;
      background: var(--page-bg); }
    .satellite_frame { max-width: calc(28svh * var(--ratio));
      margin: 0 auto; }
    .satellite_steps > div { min-height: 70svh; justify-content: flex-end;
      padding-bottom: 35px; }
  }
  @media print {
    .satellite_chapters, .satellite_visual { position: static; }
    .satellite_steps > div { min-height: auto; }
  }
</style>
