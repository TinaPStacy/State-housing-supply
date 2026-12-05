export type TableRow = Record<string, string>;
export type Settings = {
  share: string; multiplier: number; delay: number; start: number;
  completion: number; demolition: number; displacement: number;
};
export function simulation_paths(baselines: TableRow[], responses: TableRow[],
  state_fips: string, scenario: string, settings: Settings) {
  if (settings.share === '') return [];
  const { multiplier, delay, start, completion, demolition, displacement } =
    settings;
  const share = Number(settings.share);
  if (![share, multiplier, delay, start, completion, demolition,
    displacement].every(Number.isFinite) || share < 0 || share > 100 ||
    multiplier < 0 || multiplier > 1.5 ||
    ![1, 2, 3].includes(delay) || ![2026, 2027, 2028].includes(start) ||
    [completion, demolition, displacement].some(v => v < 0 || v > 100)) {
    throw new Error('Invalid simulation assumptions');
  }
  const baseline = baselines.filter(row => row.state_fips === state_fips);
  const response = responses.filter(row => row.scenario === scenario &&
    +row.delay_years === delay);
  if (response.length !== 11 || baseline.length !== 14) {
    throw new Error('Incomplete exploratory data');
  }
  const origin = Number(baseline[0].origin_stock);
  return response.map(row => {
    const year = start + +row.years_since_start;
    const base = Number(baseline.find(item => +item.period === year)?.baseline);
    if (!Number.isFinite(base)) throw new Error('Missing comparator year');
    const conversion = scenario === 'missing_middle'
      ? completion / 100 * (1 - demolition / 100) : 1;
    const additional = origin * share / 100 *
      +row.reference_addition_per_home * multiplier * conversion *
      (1 - displacement / 100);
    return { year, horizon: +row.years_since_start, baseline: base,
      scenario: base + additional, additional,
      percent: base === 0 ? 0 : additional / base * 100 };
  });
}

export type CombinedRow = {
  year: number; horizon: number; baseline: number; additional: number;
  percent: number; parts: Record<string, number>;
};
// Adds reforms together. Reforms that apply in the same places compete for
// the same sites, builders and demand, so every reform after the largest is
// scaled down by the overlap share (0 = fully additive, 1 = largest only).
export function combined_paths(baselines: TableRow[], responses: TableRow[],
  state_fips: string, scenarios: string[], settings: Settings,
  overlap: number): CombinedRow[] {
  if (!(overlap >= 0 && overlap <= 1)) throw new Error('Invalid overlap');
  const paths = scenarios.map(scenario => ({ scenario,
    rows: simulation_paths(baselines, responses, state_fips, scenario,
      settings) }));
  if (paths.length === 0 || paths[0].rows.length === 0) return [];
  return paths[0].rows.map((first, index) => {
    const ranked = paths.map(path => ({ scenario: path.scenario,
      value: path.rows[index].additional }))
      .sort((a, b) => b.value - a.value);
    const parts = Object.fromEntries(ranked.map((part, rank) =>
      [part.scenario, rank === 0 ? part.value : part.value * (1 - overlap)]));
    const additional = Object.values(parts).reduce((sum, value) =>
      sum + value, 0);
    return { year: first.year, horizon: first.horizon,
      baseline: first.baseline, additional, parts,
      percent: first.baseline === 0 ? 0 : additional / first.baseline * 100 };
  });
}
