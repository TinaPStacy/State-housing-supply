import { error } from '@sveltejs/kit';
import { load_tables } from '$lib/load_data';
export function entries() {
  return [{ locale: 'es' }, { locale: 'am' }];
}
export async function load({ params, fetch }) {
  if (!['es', 'am'].includes(params.locale)) error(404, 'Language unavailable');
  return { locale: params.locale, tables: await load_tables(fetch) };
}
