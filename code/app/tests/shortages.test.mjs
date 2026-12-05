import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { csvParse } from 'd3-dsv';
import { validate_shortages } from '../scripts/validate-shortages.mjs';
import { interpolate_shortfall } from '../src/lib/interpolate_shortfall.ts';
const rows = csvParse(readFileSync(new URL(
  '../static/data/state_shortages.csv', import.meta.url), 'utf8'));
test('annual shortage panel and accounting', () => {
  assert.deepEqual(validate_shortages(rows), []);
  assert.ok(validate_shortages(rows.slice(1)).length);
  const changed = rows.map(row => ({ ...row }));
  changed[0].shortage = '999999999';
  assert.ok(validate_shortages(changed).length);
  changed[0].shortage = '';
  assert.ok(validate_shortages(changed).length);
});

test('2020 display interpolation uses adjacent years without changing data', () => {
  const original = JSON.stringify(rows);
  for (const state of new Set(rows.map(row => row.state_fips))) {
    const source = rows.filter(row => row.state_fips === state);
    const display = interpolate_shortfall(source);
    const before = source.find(row => row.period === '2019');
    const after = source.find(row => row.period === '2021');
    const midpoint = display.find(row => row.period === '2020');
    assert.equal(midpoint.interpolated, 'true');
    for (const field of ['shortage', 'lower', 'upper']) {
      assert.equal(+midpoint[field], (+before[field] + +after[field]) / 2);
    }
    assert.deepEqual(interpolate_shortfall(display), display);
    assert.deepEqual(interpolate_shortfall(source.filter(row =>
      row.period !== '2019')), source.filter(row => row.period !== '2019'));
  }
  assert.equal(JSON.stringify(rows), original);
});
