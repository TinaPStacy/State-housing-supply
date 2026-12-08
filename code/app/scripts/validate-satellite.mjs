// Checks that every aerial story card has its image frame and that each
// site belongs to a reform group and shows change after its reform. Some
// reforms (Houston 1998, Seattle 1994) predate the imagery, so a frame
// from before the reform is not required.
export function validate_satellite(sites, story, frame_files) {
  const errors = [];
  const site_ids = new Set(sites.map(row => row.site_id));
  for (const column of ['site_id', 'reform_group', 'place', 'reform_year',
    'width_m', 'height_m', 'credit', 'study_url']) {
    if (!sites.columns?.includes(column)) {
      errors.push(`satellite_sites: missing ${column}`);
    }
  }
  for (const column of ['site_id', 'step', 'year', 'heading', 'body',
    'alt_text']) {
    if (!story.columns?.includes(column)) {
      errors.push(`satellite_story: missing ${column}`);
    }
  }
  if (errors.length) return errors;
  for (const row of story) {
    if (!site_ids.has(row.site_id)) {
      errors.push(`satellite_story: unknown site ${row.site_id}`);
    }
    const frame = `${row.site_id}_${row.year}.webp`;
    if (!frame_files.includes(frame)) {
      errors.push(`satellite_story: missing image ${frame}`);
    }
    if (!row.alt_text) errors.push(`satellite_story: no alt text, ${frame}`);
  }
  for (const site of sites) {
    const years = story.filter(row => row.site_id === site.site_id)
      .map(row => +row.year);
    if (new Set(years).size < 2 ||
      !years.some(year => year > +site.reform_year)) {
      errors.push(`satellite_story: ${site.site_id} needs two years, ` +
        'at least one after the reform');
    }
    if (!['missing_middle', 'transit_density', 'parking', 'code_rewrite',
      'adu', 'development_fees']
      .includes(site.reform_group)) {
      errors.push(`satellite_sites: ${site.site_id} has no reform group`);
    }
    if (!/^https:\/\//.test(site.study_url)) {
      errors.push(`satellite_sites: ${site.site_id} study_url not https`);
    }
  }
  return errors;
}
