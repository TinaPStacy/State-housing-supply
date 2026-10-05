import { load_tables } from '$lib/load_data';
export async function load({ fetch }) { return load_tables(fetch); }
