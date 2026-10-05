import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { csvParse } from 'd3-dsv';
import { validate_tables } from '../scripts/validate-data.mjs';

function read_tables() {
  return Object.fromEntries(['history', 'projections', 'summaries', 'release']
    .map(name => [name, csvParse(readFileSync(
      new URL(`../static/data/${name}.csv`, import.meta.url), 'utf8'))]));
}
test('preview data pass while incomplete empirical release is blocked', () => {
  const tables = read_tables();
  assert.deepEqual(validate_tables(tables), []);
  assert.ok(validate_tables(tables, true).length > 0);
});
test('duplicate observations fail validation', () => {
  const tables = read_tables();
  tables.history.push(tables.history[0]);
  assert.ok(validate_tables(tables).some(error => error.includes('duplicate')));
});
test('fixtures and combined policies cannot enter publication', () => {
  const tables = read_tables();
  tables.projections.push({ state_fips: '42', status: 'fixture',
    scenario: 'combined', implementation_year: '2027', period: '2027',
    estimate: '100', lower: '90', upper: '110', model_version: '0.1.0' });
  const errors = validate_tables(tables);
  assert.ok(errors.some(error => error.includes('Fixture')));
  assert.ok(errors.some(error => error.includes('combined')));
});
