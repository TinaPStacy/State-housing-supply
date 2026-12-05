export function validate_shortages(rows) {
  const errors = [];
  const years = Array.from({ length: 15 }, (_, i) => 2010 + i)
    .filter(year => year !== 2020);
  const keys = new Set();
  const states = new Set();
  const fields = ['observed_stock', 'occupied_households', 'seasonal_homes',
    'potential_households', 'target_nonseasonal_vacancy', 'required_stock',
    'signed_gap', 'shortage', 'lower', 'upper'];
  for (const row of rows) {
    const key = `${row.state_fips}:${row.period}`;
    if (keys.has(key)) errors.push('Duplicate shortage observation');
    keys.add(key); states.add(row.state_fips);
    if (fields.some(field => row[field] === '' ||
      !Number.isFinite(Number(row[field])))) errors.push('Invalid shortage value');
    const target = +row.potential_households /
      (1 - +row.target_nonseasonal_vacancy) + +row.seasonal_homes;
    if (Math.abs(target - +row.required_stock) > 0.01 ||
      Math.abs(+row.shortage - Math.max(0, target - +row.observed_stock)) > 0.01 ||
      +row.lower < 0 || +row.lower > +row.shortage ||
      +row.upper < +row.shortage || row.model_version !== 'shortage_0.1' ||
      row.status !== 'provisional_historical_benchmark_not_cost_adjusted') {
      errors.push('Shortage accounting or status invalid');
    }
  }
  if (rows.length !== 714 || states.size !== 51) errors.push('Incomplete panel');
  for (const state of states) for (const year of years) {
    if (!keys.has(`${state}:${year}`)) errors.push('Missing state year');
  }
  return errors;
}
