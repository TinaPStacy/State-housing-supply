// Interpolate the missing survey year for display, preserving source rows.
export function interpolate_shortfall(rows: Record<string, string>[]) {
  if (rows.some(row => +row.period === 2020)) return rows;
  const before = rows.find(row => +row.period === 2019);
  const after = rows.find(row => +row.period === 2021);
  const fields = ['shortage', 'lower', 'upper'];
  if (!before || !after || fields.some(field =>
    !before[field] || !after[field] ||
    !Number.isFinite(+before[field]) || !Number.isFinite(+after[field]))) {
    return rows;
  }
  const interpolated: Record<string, string> = {
    state_fips: before.state_fips, period: '2020', interpolated: 'true'
  };
  for (const field of fields) {
    interpolated[field] = String((+before[field] + +after[field]) / 2);
  }
  return [...rows, interpolated].sort((a, b) => +a.period - +b.period);
}
