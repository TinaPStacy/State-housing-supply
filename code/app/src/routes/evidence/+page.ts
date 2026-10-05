import { csvParse } from 'd3-dsv';
import { base } from '$app/paths';
export async function load({ fetch }) {
  const names = ['evidence', 'effects'];
  const results = await Promise.all(names.map(async name => {
    const response = await fetch(`${base}/data/${name}.csv`);
    if (!response.ok) throw new Error(`Cannot load ${name}`);
    return csvParse(await response.text()).map(row => ({ ...row }));
  }));
  return { evidence: results[0], effects: results[1] };
}
