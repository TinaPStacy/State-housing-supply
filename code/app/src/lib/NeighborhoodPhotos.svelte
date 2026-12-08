<script lang="ts">
  import { base } from '$app/paths';
  let { photos }: { photos: Record<string, string>[] } = $props();
</script>

<div class="street_photos">
  <p class="eyebrow">AT STREET LEVEL</p>
  <div class="photo_grid">
    {#each photos as photo}
      <figure>
        <a href={photo.source_url} target="_blank" rel="noreferrer"
          aria-label={`View source photo: ${photo.location}, ${photo.place}`}>
          <img src={`${base}/images/neighborhoods/${photo.photo_id}.jpg`}
            alt={photo.alt_text} loading="lazy" decoding="async" />
        </a>
        <figcaption>
          <p class="eyebrow">{photo.place} · {photo.location}</p>
          <h4>{photo.heading}</h4>
          <p>{photo.caption}</p>
          <p class="photo_credit">{photo.date_label}. {photo.credit}.
            <a href={photo.license_url} target="_blank" rel="noreferrer">
              {photo.license}</a> ·
            <a href={photo.source_url} target="_blank" rel="noreferrer">
              Source photo ↗</a>
          </p>
        </figcaption>
      </figure>
    {/each}
  </div>
</div>

<style>
  .street_photos { margin: 28px 0; }
  .photo_grid { display: grid; gap: 26px; margin-top: 12px;
    grid-template-columns: repeat(2, minmax(0, 1fr)); }
  figure { margin: 0; min-width: 0; }
  img { width: 100%; aspect-ratio: 3 / 2; object-fit: contain;
    background: white; display: block; border-radius: 8px; }
  figcaption { margin-top: 16px; }
  h4 { font-size: 23px; margin: 8px 0; }
  figcaption p { font-size: 15px; line-height: 1.6; }
  .photo_credit { font-size: 12px; }
  @media (max-width: 850px) {
    .photo_grid { grid-template-columns: 1fr; }
    img { max-height: 400px; }
  }
</style>
