import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { csvParse } from 'd3-dsv';
import { validate_reference } from '../scripts/validate-reference.mjs';
const read = name => csvParse(readFileSync(new URL(
  `../static/data/${name}.csv`, import.meta.url), 'utf8'));
test('national-rate references reconcile and reject corrupt comparisons', () => {
  const rows = read('population_reference');
  const history = read('history');
  assert.deepEqual(validate_reference(rows, history), []);
  rows[0].reference_stock = '1';
  assert.ok(validate_reference(rows, history).length);
});
test('missing population and duplicate geography cannot pass', () => {
  const rows = read('population_reference');
  rows[0].population = '';
  rows[1] = rows[0];
  assert.ok(validate_reference(rows, read('history')).length);
});
test('a corrupted 90th-percentile line is rejected', () => {
  const rows = read('population_reference');
  rows[0].percentile_90_stock = '1';
  assert.ok(validate_reference(rows, read('history')).length);
});
