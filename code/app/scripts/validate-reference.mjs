export function validate_reference(rows, history) {
  const errors = [];
  const keys = new Set();
  if (rows.length !== 306) errors.push('Reference needs 51 states x 6 years');
  for (const row of rows) {
    const key = `${row.state_fips}|${row.period}`;
    if (keys.has(key)) errors.push('Duplicate reference key');
    keys.add(key);
    const numeric = ['housing_units', 'population', 'national_housing_units',
      'national_population', 'reference_stock', 'gap_units', 'gap_percent',
      'percentile_90_rate', 'percentile_90_stock'];
    if (numeric.some(field => row[field] === '' ||
      !Number.isFinite(Number(row[field])))) errors.push('Nonfinite reference');
    if (+row.population <= 0 || +row.reference_stock <= 0 ||
      +row.national_population <= 0) errors.push('Invalid population/reference');
    const actual = history.find(item => item.state_fips === row.state_fips &&
      item.period === row.period);
    if (!actual || +actual.value !== +row.housing_units ||
      row.vintage !== '2025' || +row.period < 2020 || +row.period > 2025 ||
      row.reference_date !== `${row.period}-07-01`) {
      errors.push('Unmatched reference history/date/vintage');
    }
    const expected = +row.population * +row.national_housing_units /
      +row.national_population;
    if (Math.abs(expected - +row.reference_stock) > 0.001 ||
      Math.abs(+row.housing_units - expected - +row.gap_units) > 0.001 ||
      Math.abs(+row.gap_percent - 100 * +row.gap_units / expected) > 0.0001) {
      errors.push('Reference arithmetic mismatch');
    }
  }
  for (let year = 2020; year <= 2025; year++) {
    const annual = rows.filter(row => +row.period === year);
    const rates = annual.filter(row => row.state_fips !== '11').map(row =>
      +row.housing_units / +row.population).sort((a, b) => a - b);
    const position = (rates.length - 1) * 0.9;
    const lower = Math.floor(position);
    const percentile = rates[lower] + (position - lower) *
      (rates[Math.ceil(position)] - rates[lower]);
    if (rates.length !== 50 || annual.some(row =>
      Math.abs(+row.percentile_90_rate - percentile) > 1e-10 ||
      Math.abs(+row.percentile_90_stock - percentile * +row.population) >
        0.001)) errors.push('Percentile comparison mismatch');
    const population = annual.reduce((sum, row) => sum + +row.population, 0);
    const stock = annual.reduce((sum, row) => sum + +row.housing_units, 0);
    if (annual.length !== 51 || annual.some(row =>
      +row.national_population !== population ||
      +row.national_housing_units !== stock)) errors.push('National mismatch');
  }
  return errors;
}
