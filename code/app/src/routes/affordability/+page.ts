import { csvParse } from 'd3-dsv';
import { base } from '$app/paths';
import type { PageLoad } from './$types';

export const load: PageLoad = async ({ fetch }) => {
  const response = await fetch(`${base}/data/national_reform_summary.csv`);
  if (!response.ok) throw new Error('Cannot load national reform summary');
  const [summary] = csvParse(await response.text());
  return { summary };
};
