import { states } from './model';

const cache_key = 'navigator_visitor_state';
let lookup: Promise<string | null> | undefined;

// Use only the state name; discard the IP and other returned fields.
export function detect_visitor_state(): Promise<string | null> {
  return lookup ??= (async () => {
    try {
      const cached = sessionStorage.getItem(cache_key);
      if (cached && states.some(state => state.fips === cached)) {
        return cached;
      }
    } catch { /* Storage can be disabled. */ }
    try {
      const response = await fetch('https://get.geojs.io/v1/ip/geo.json', {
        signal: AbortSignal.timeout(2500), credentials: 'omit',
        referrerPolicy: 'no-referrer'
      });
      if (!response.ok) return null;
      const location = await response.json();
      if (location.country_code !== 'US') return null;
      const region = typeof location.region === 'string'
        ? location.region.trim() : '';
      const match = states.find(state => state.name === region ||
        state.abbreviation === region);
      if (!match) return null;
      try { sessionStorage.setItem(cache_key, match.fips); }
      catch { /* The selection still works without storage. */ }
      return match.fips;
    } catch { return null; }
  })();
}
