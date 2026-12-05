export function validate_peers(peers, history) {
  const errors = [];
  const states = new Set(history.map(row => row.state_fips));
  if (peers.length !== states.size * 4) errors.push('Incomplete peer table');
  for (const state of states) {
    const matches = peers.filter(row => row.state_fips === state);
    if (matches.length !== 4 ||
        new Set(matches.map(row => row.peer_fips)).size !== 4) {
      errors.push(`Expected four distinct peers for ${state}`);
    }
    for (const [index, row] of matches.entries()) {
      if (!states.has(row.peer_fips) || row.peer_fips === state ||
          +row.rank !== index + 1 || !row.peer_name ||
          !['1', '2', '3', '4'].includes(row.region)) {
        errors.push(`Invalid peer for ${state}`);
      }
      for (const field of ['distance', 'population_2020',
        'income_per_capita_2019']) {
        if (!row[field] || !Number.isFinite(+row[field]) || +row[field] < 0) {
          errors.push(`Invalid peer ${field}`);
        }
      }
      if (index && +row.distance < +matches[index - 1].distance) {
        errors.push('Unsorted peer distance');
      }
    }
  }
  return errors;
}
