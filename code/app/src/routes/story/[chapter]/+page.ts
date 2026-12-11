import { error } from '@sveltejs/kit';
import { load_tables } from '$lib/load_data';
const chapters = ['why-supply', 'reforms', 'aerials', 'homes', 'states'];
export function entries() {
  return chapters.map(chapter => ({ chapter }));
}
export async function load({ fetch, params }) {
  const chapter = chapters.indexOf(params.chapter) + 1;
  if (chapter === 0) error(404, 'Story page not found');
  return { chapter, tables: await load_tables(fetch) };
}
