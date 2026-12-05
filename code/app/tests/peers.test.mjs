import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { csvParse } from 'd3-dsv';
import { validate_peers } from '../scripts/validate-peers.mjs';
const read = name => csvParse(readFileSync(new URL(
  `../static/data/${name}.csv`, import.meta.url), 'utf8'));
test('all states have four valid peers; missing and self matches fail', () => {
  const peers = read('peer_states');
  const history = read('history');
  assert.deepEqual(validate_peers(peers, history), []);
  assert.ok(validate_peers(peers.slice(1), history).length);
  peers[0].peer_fips = peers[0].state_fips;
  assert.ok(validate_peers(peers, history).length);
});
