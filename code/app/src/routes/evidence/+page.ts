import { csvParse } from 'd3-dsv';
export async function load({ fetch }) {
  const response = await fetch('/data/evidence.csv');
  return { evidence: csvParse(await response.text()).map(row => ({ ...row })) };
}
