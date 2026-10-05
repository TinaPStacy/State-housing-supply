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

test('scenario summaries require matching baseline and percent arithmetic', () => {
  const tables = read_tables();
  const version = tables.release[0].model_version;
  const common = { state_fips: '42', implementation_year: '2027',
    period: '2031', lower: '900', upper: '1200',
    model_version: version, status: 'research' };
  tables.projections.push({ ...common, scenario: 'baseline', estimate: '1000' },
    { ...common, scenario: 'missing_middle', estimate: '1100' });
  tables.summaries.push({ state_fips: '42', scenario: 'missing_middle',
    implementation_year: '2027', horizon: '5', additional_stock: '100',
    percent_difference: '10', lower: '50', upper: '150' });
  assert.deepEqual(validate_tables(tables), []);
  tables.summaries[0].percent_difference = '20';
  assert.ok(validate_tables(tables).some(item => item.includes('percentage')));
  tables.summaries[0].percent_difference = '10';
  tables.projections[0].implementation_year = '2028';
  assert.ok(validate_tables(tables).some(item => item.includes('reconcile')));
});
