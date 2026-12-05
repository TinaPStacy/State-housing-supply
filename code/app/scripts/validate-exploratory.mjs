export function validate_exploratory(baselines, responses, pressure, history) {
  const errors = [];
  const states = new Set(history.map(row => row.state_fips));
  if (baselines.length !== 714 || responses.length !== 99 ||
    pressure.length !== 52) errors.push('Incomplete exploratory tables');
  for (const state of states) {
    const rows = baselines.filter(row => row.state_fips === state);
    const observed = year => +history.find(row =>
      row.state_fips === state && +row.period === year)?.value;
    const annual = (observed(2025) - observed(2020)) / 5;
    if (rows.length !== 14 || new Set(rows.map(r => r.period)).size !== 14) {
      errors.push('Missing/duplicate baseline');
    }
    for (const row of rows) {
      const expected = Math.max(0, observed(2025) + (+row.period - 2025) * annual);
      if (!Number.isFinite(+row.baseline) || +row.period < 2025 ||
        +row.period > 2038 || Math.abs(+row.baseline - expected) > 0.001 ||
        row.status !== 'exploratory_trend_not_validated_counterfactual' ||
        row.model_version !== 'sandbox_0.1') errors.push('Invalid baseline');
    }
  }
  const keys = new Set();
  for (const row of responses) {
    const key = `${row.scenario}|${row.delay_years}|${row.years_since_start}`;
    const year = +row.years_since_start, delay = +row.delay_years;
    const rates = { missing_middle: 0.0411, transit_density: 0.016,
      parking: 1 / 0.988 - 1 };
    const duration = row.scenario === 'missing_middle' ? 5 : 10;
    const expected = rates[row.scenario] *
      Math.min(duration, Math.max(0, year - delay)) / duration;
    if (keys.has(key) || ![1, 2, 3].includes(delay) ||
      !Number.isInteger(year) || year < 0 || year > 10 ||
      !Number.isFinite(expected) ||
      !Number.isFinite(+row.reference_addition_per_home) ||
      Math.abs(+row.reference_addition_per_home - expected) > 1e-10 ||
      row.status !== 'assumption_driven_not_state_effect' ||
      !row.source_url.startsWith('https://doi.org/')) {
      errors.push('Invalid exploratory response');
    }
    keys.add(key);
  }
  const pressure_keys = new Set();
  for (const row of pressure) {
    const numerator = +row.renters_30_percent_or_more;
    const denominator = +row.renters_with_ratio;
    if (pressure_keys.has(row.state_fips) ||
      !(states.has(row.state_fips) || row.state_fips === '00') ||
      denominator <= 0 || numerator < 0 || numerator > denominator ||
      !Number.isFinite(+row.rent_burden_percent) ||
      Math.abs(+row.rent_burden_percent - 100 * numerator / denominator) >
        1e-8) errors.push('Invalid pressure measure');
    pressure_keys.add(row.state_fips);
  }
  return errors;
}
