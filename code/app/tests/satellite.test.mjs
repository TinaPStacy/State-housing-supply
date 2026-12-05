import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync } from 'node:fs';
import { csvParse } from 'd3-dsv';
import { validate_satellite } from '../scripts/validate-satellite.mjs';
const read = name => csvParse(readFileSync(new URL(
  `../static/data/${name}.csv`, import.meta.url), 'utf8'));
const sites = read('satellite_sites');
const story = read('satellite_story');
const frames = readdirSync(new URL('../static/images/satellite/',
  import.meta.url));
test('aerial story frames, alt text and before/after coverage', () => {
  assert.deepEqual(validate_satellite(sites, story, frames), []);
  assert.ok(validate_satellite(sites, story, frames.slice(1)).length);
  const one_year = story.filter((row, index) =>
    row.site_id !== sites[0].site_id || index === 0);
  one_year.columns = story.columns;
  assert.ok(validate_satellite(sites, one_year, frames).length);
  const ungrouped = sites.map(row => ({ ...row, reform_group: '' }));
  ungrouped.columns = sites.columns;
  assert.ok(validate_satellite(ungrouped, story, frames).length);
});
