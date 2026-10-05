import { csvParse } from 'd3-dsv';
export async function load({ fetch }) {
  const filenames = ['history', 'projections', 'summaries', 'release'];
  const tables = await Promise.all(filenames.map(async filename => {
    const response = await fetch(`/data/${filename}.csv`);
    if (!response.ok) throw new Error(`Cannot load ${filename}`);
    return csvParse(await response.text());
  }));
  return Object.fromEntries(filenames.map((name, index) =>
    [name, tables[index].map(row => ({ ...row }))]));
}
