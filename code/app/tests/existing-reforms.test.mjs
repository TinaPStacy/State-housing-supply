import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { csvParse } from 'd3-dsv';

const table = name => csvParse(readFileSync(new URL(
  `../static/data/${name}.csv`, import.meta.url), 'utf8'));

test('existing reform adjustments propagate through all scenario paths', () => {
  const rules = table('existing_state_reforms');
  const paths = table('national_benchmark_paths');
  for (const rule of rules) {
    const rows = paths.filter(row => row.state_fips === rule.state_fips &&
      row.scenario === rule.scenario);
    assert.equal(rows.length, 18);
    assert.ok(rows.every(row => row.status === rule.policy_status));
    if (rule.policy_status === 'benchmark_in_baseline') {
      assert.ok(rows.every(row => +row.additional_net_homes === 0));
    }
  }
  const nc = rules.find(row => row.state_fips === '37' &&
    row.scenario === 'parking');
  assert.ok(+nc.remaining_scope > 0 && +nc.remaining_scope < 1);
  assert.ok(paths.some(row => row.state_fips === '37' &&
    row.scenario === 'parking' && row.setting === 'central' &&
    +row.policy_year === 5 && +row.additional_net_homes > 0));
});

test('national summary uses adjusted state paths', () => {
  const paths = [...table('national_benchmark_paths'),
    ...table('pa_benchmark_comparison')];
  const total = paths.filter(row => row.setting === 'high' &&
    +row.policy_year === 5).reduce((sum, row) =>
    sum + +row.additional_net_homes, 0);
  assert.ok(Math.abs(total - +table('national_reform_summary')[0]
    .high_reform_sum) < 1e-5);
});
