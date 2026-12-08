// Hand-traced comparison areas in percentages of the published frame.
// Both photos use the same crop. These are approximate areas, not parcels.
export const aerial_highlights: Record<string, {
  points: string;
  description: string;
}> = {
  houston_shady_acres: {
    points: '31,16 48,16 48,29 31,29',
    description: 'Rows of homes north of the baseball fields.'
  },
  seattle_ballard: {
    points: '39,44 49,44 49,50 39,50',
    description: 'New roofs along a residential block in Ballard.'
  },
  auckland_mt_roskill: {
    points: '36,24 48,19 57,28 58,46 53,62 40,60 34,43',
    description: 'Part of the Roskill South housing redevelopment.'
  },
  new_york_far_rockaway: {
    points: '42,23 47,20 55,28 50,36 43,40 40,35',
    description: 'Redevelopment near the Far Rockaway transit stations.'
  },
  buffalo_larkinville: {
    points: '38,32 45,30 51,33 51,39 45,40 38,38',
    description: 'New construction next to the angled rail corridor. ' +
      'The outline marks visible building changes.'
  },
  philadelphia_northern_liberties: {
    points: '50,46 57,41 62,51 59,57 53,58',
    description: 'Redevelopment on a formerly industrial block.'
  }
};
