import { validate_shortages } from './validate-shortages.mjs';
import { validate_reference } from './validate-reference.mjs';
import { validate_peers } from './validate-peers.mjs';
import { validate_exploratory } from './validate-exploratory.mjs';
import { validate_satellite } from './validate-satellite.mjs';
import { readFileSync, readdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { resolve } from 'node:path';
import { csvParse } from 'd3-dsv';

export function validate_tables(tables, release = false) {
  const errors = [];
  const required = {
    history: ['state_fips', 'period', 'value', 'outcome', 'source',
      'quality_flag'],
    projections: ['state_fips', 'scenario', 'implementation_year',
      'period', 'estimate', 'lower', 'upper', 'model_version', 'status'],
    summaries: ['state_fips', 'scenario', 'implementation_year', 'horizon',
      'additional_stock', 'percent_difference', 'lower', 'upper'],
    release: ['model_version', 'generated_date', 'data_cutoff', 'coverage',
      'validation_status', 'outcome']
  };
  for (const [name, columns] of Object.entries(required)) {
    if (!tables[name]) { errors.push(`Missing ${name}`); continue; }
    for (const column of columns) {
      if (!tables[name].columns?.includes(column)) {
        errors.push(`${name}: missing ${column}`);
      }
    }
  }
  if (errors.length) return errors;
  for (const name of ['history', 'projections', 'summaries']) {
    const keys = new Set();
    for (const row of tables[name]) {
      if (!/^\d{2}$/.test(row.state_fips)) errors.push('Invalid state FIPS');
      const key = [row.state_fips, row.scenario, row.implementation_year,
        row.period ?? row.horizon].join('|');
      if (keys.has(key)) errors.push(`${name}: duplicate key ${key}`);
      keys.add(key);
      for (const field of ['value', 'estimate', 'lower', 'upper',
        'additional_stock', 'percent_difference', 'period', 'horizon',
        'implementation_year']) {
        if (field in row && (row[field] === '' ||
          !Number.isFinite(Number(row[field])))) {
          errors.push(`${name}: invalid ${field}`);
        }
      }
      if (name === 'history' && +row.value < 0) errors.push('Negative stock');
      if (name === 'projections') {
        if (!['baseline', 'missing_middle', 'transit_density', 'parking']
          .includes(row.scenario)) errors.push('Unknown/combined scenario');
        if (+row.lower < 0 || +row.lower > +row.estimate ||
          +row.estimate > +row.upper) errors.push('Invalid projection bounds');
        if (row.model_version !== tables.release[0]?.model_version) {
          errors.push('Stale model version');
        }
        if (/fixture|synthetic|demo/i.test(row.status)) {
          errors.push('Fixture cannot enter publication data');
        }
      }
    }
  }
  for (const row of tables.summaries) {
    const period = +row.implementation_year + +row.horizon - 1;
    const matches = tables.projections.filter(point =>
      point.state_fips === row.state_fips && +point.period === period);
    const baseline = matches.find(point => point.scenario === 'baseline' &&
      point.implementation_year === row.implementation_year);
    const scenario = matches.find(point => point.scenario === row.scenario &&
      point.implementation_year === row.implementation_year);
    if (!baseline || !scenario ||
      Math.abs(+scenario.estimate - +baseline.estimate -
        +row.additional_stock) > 0.01) errors.push('Summary does not reconcile');
    if (baseline && scenario) {
      const expected = (+scenario.estimate - +baseline.estimate) /
        +baseline.estimate * 100;
      if (!Number.isFinite(expected) ||
        Math.abs(expected - +row.percent_difference) > 0.001) {
        errors.push('Summary percentage does not reconcile');
      }
    }
    if (+row.lower > +row.additional_stock ||
      +row.additional_stock > +row.upper) errors.push('Invalid summary bounds');
  }
  if (tables.release.length !== 1) errors.push('Expected one release row');
  if (release) {
    errors.push('Empirical release blocked: independent evidence signoff pending');
    if (tables.release[0]?.validation_status !== 'validated') {
      errors.push('Empirical release requires validated status');
    }
    for (const scenario of ['missing_middle', 'transit_density', 'parking']) {
      for (const horizon of ['3', '5']) {
        if (!tables.summaries.some(row => row.state_fips === '42' &&
          row.scenario === scenario && row.horizon === horizon)) {
          errors.push(`Missing Pennsylvania ${scenario}, year ${horizon}`);
        }
      }
    }
  }
  return errors;
}

if (process.argv[1] && resolve(process.argv[1]) ===
  fileURLToPath(import.meta.url)) {
  const directory = new URL('../static/data/', import.meta.url);
  const tables = Object.fromEntries(['history', 'projections', 'summaries',
    'release'].map(name => [name, csvParse(readFileSync(
      new URL(`${name}.csv`, directory), 'utf8'))]));
  const errors = validate_tables(tables, process.argv.includes('--release'));
  errors.push(...validate_exploratory(...['sandbox_baseline',
    'sandbox_responses', 'housing_pressure'].map(name => csvParse(readFileSync(
      new URL(`${name}.csv`, directory), 'utf8'))), tables.history));
  errors.push(...validate_peers(csvParse(readFileSync(
    new URL('peer_states.csv', directory), 'utf8')), tables.history));
  errors.push(...validate_reference(csvParse(readFileSync(
    new URL('population_reference.csv', directory), 'utf8')), tables.history));
  errors.push(...validate_shortages(csvParse(readFileSync(
    new URL('state_shortages.csv', directory), 'utf8'))));
  errors.push(...validate_satellite(...['satellite_sites', 'satellite_story']
    .map(name => csvParse(readFileSync(new URL(`${name}.csv`, directory),
      'utf8'))), readdirSync(new URL('../static/images/satellite/',
    import.meta.url))));
  for (const file of readdirSync(directory)) {
    if (/fixture|secret|restricted|\.env/i.test(file)) {
      errors.push(`Disallowed publication file: ${file}`);
    }
    const content = readFileSync(new URL(file, directory), 'utf8');
    if (/key=[a-z0-9]{20,}|CENSUS_API_KEY\s*=/i.test(content)) {
      errors.push(`Possible credential in ${file}`);
    }
  }
  if (errors.length) {
    console.error(errors.join('\n')); process.exitCode = 1;
  } else console.log('Publication data validation passed.');
}
