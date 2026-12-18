import { csvParse } from 'd3-dsv';
import { base } from '$app/paths';
export async function load_tables(fetcher: typeof fetch) {
  const filenames = ['history', 'projections', 'summaries', 'release',
    'population_reference', 'peer_states', 'housing_pressure',
    'sandbox_baseline', 'sandbox_responses', 'simulation_references',
    'satellite_sites', 'satellite_story', 'neighborhood_photos',
    'pa_benchmark_comparison', 'pa_benchmark_paths', 'national_shortfalls',
    'national_peer_shortfalls', 'national_benchmark_paths',
    'parking_recent_housing_mix', 'parking_benchmark_parameters',
    'existing_state_reforms'];
  const tables = await Promise.all(filenames.map(async filename => {
    const response = await fetcher(`${base}/data/${filename}.csv`);
    if (!response.ok) throw new Error(`Cannot load ${filename}`);
    return csvParse(await response.text()).map(row => ({ ...row }));
  }));
  return Object.fromEntries(filenames.map((name, index) => [name, tables[index]]));
}
