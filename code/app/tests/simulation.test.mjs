import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { csvParse } from 'd3-dsv';
import { simulation_paths } from '../src/lib/simulation.ts';
import { validate_exploratory } from '../scripts/validate-exploratory.mjs';
const read = name => csvParse(readFileSync(new URL(
  `../static/data/${name}.csv`, import.meta.url), 'utf8'));
const baselines = read('sandbox_baseline');
const responses = read('sandbox_responses');
const settings = { share: '25', multiplier: 1, delay: 2, start: 2026,
  completion: 95, demolition: 25, displacement: 0 };
test('exploratory paths are complete and use documented arithmetic', () => {
  assert.deepEqual(validate_exploratory(baselines, responses,
    read('housing_pressure'), read('history')), []);
  for (const scenario of ['missing_middle', 'transit_density', 'parking']) {
    const rows = simulation_paths(baselines, responses, '42', scenario, settings);
    assert.equal(rows.length, 11);
    assert.equal(rows[0].additional, 0);
    assert.equal(rows[2].additional, 0);
    assert.ok(rows[5].additional > 0);
    for (const row of rows) {
      assert.ok(Math.abs(row.scenario - row.baseline - row.additional) < 1e-8);
    }
    const zero = simulation_paths(baselines, responses, '42', scenario,
      { ...settings, share: '0' });
    assert.ok(zero.every(row => row.additional === 0));
    const displaced = simulation_paths(baselines, responses, '42', scenario,
      { ...settings, displacement: 100 });
    assert.ok(displaced.every(row => row.additional === 0));
  }
});
test('missing input stays unavailable, corrupt input cannot yield a forecast', () => {
  assert.deepEqual(simulation_paths(baselines, responses, '42',
    'missing_middle', { ...settings, share: '' }), []);
  assert.throws(() => simulation_paths(baselines, [], '42',
    'missing_middle', settings));
  assert.throws(() => simulation_paths(baselines, responses, '42',
    'missing_middle', { ...settings, share: 'not a number' }));
});
test('combined reforms add, with an overlap discount after the largest', async () => {
  const { combined_paths } = await import('../src/lib/simulation.ts');
  const all = ['missing_middle', 'transit_density', 'parking'];
  const single = all.map(scenario =>
    simulation_paths(baselines, responses, '42', scenario, settings)[5]
      .additional);
  const additive = combined_paths(baselines, responses, '42', all,
    settings, 0)[5];
  assert.ok(Math.abs(additive.additional -
    single.reduce((a, b) => a + b, 0)) < 1e-6);
  const largest_only = combined_paths(baselines, responses, '42', all,
    settings, 1)[5];
  assert.ok(Math.abs(largest_only.additional - Math.max(...single)) < 1e-6);
  const half = combined_paths(baselines, responses, '42', all,
    settings, 0.5)[5];
  assert.ok(half.additional < additive.additional &&
    half.additional > largest_only.additional);
  assert.deepEqual(combined_paths(baselines, responses, '42', [],
    settings, 0.5), []);
  assert.throws(() => combined_paths(baselines, responses, '42', all,
    settings, 2));
});
