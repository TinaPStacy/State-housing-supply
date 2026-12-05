# Aerial case studies: methods and caveats

The homepage section "See the change from above" shows six neighborhoods,
grouped by the reforms introduced earlier on the page. Readers scroll
through one continuous sequence; a pinned bar names the current reform
and place and lets readers jump. Each place has two frames, an earlier
and a later year, and two short cards: the rule change, then the result
a study measured.

## Sites

| Reform group | Site | Reform (year) | Frames | Study |
| --- | --- | --- | --- | --- |
| More homes per lot | Houston, Shady Acres | Minimum lot size cut inside Loop 610 (1998) | 2012, 2022 | Gray and Millsap (2020), abstract only |
| More homes per lot | Seattle, Ballard | Low-rise zoning allowing townhouses (1994) | 2011, 2023 | Peter, Pinto and Tracy (2025) |
| More homes per lot | Auckland, Mt Roskill | Unitary Plan upzoning (2016) | 2015, 2024 | Greenaway-McGrevy and Phillips (2023) |
| Homes near transit | New York, Downtown Far Rockaway | Neighborhood rezoning (2017) | 2013, 2022 | Su, Curran-Groome and Freemark (2026) |
| Parking reform | Buffalo, Larkinville | Citywide parking minimum repeal (2017) | 2015, 2022 | Hess and Rehler (2021) |
| Rewriting the whole code | Philadelphia, Northern Liberties | Zoning code rewrite and remapping (2012) | 2010, 2022 | Su, Curran-Groome and Freemark (2026) |

Imagery is USDA NAIP for US sites and Toitū Te Whenua LINZ for Auckland.
Configuration: `data/satellite_sites.csv` (centers, frame size, reform
group, sources) and `data/satellite_story.csv` (text, years, alt text,
evidence links). Every frame covers 2 km by 1.5 km (3 km²), resampled to
2 m pixels on a fixed grid, so both years of a site align pixel for pixel.

## How sites were chosen

1. Start from a place where a study in `data/literature/` or
   `data/evidence_inventory.csv` measured the reform's effect.
2. Screen candidate neighborhoods inside the reformed areas: 32 in all
   (6 Philadelphia, 5 Houston, 4 Los Angeles, 5 New York, 3 Seattle,
   5 Auckland, 4 Buffalo), comparing before and after imagery in a review
   gallery.
3. Keep, for each reform group, the candidates with the clearest visible
   new housing. The project owner chose the final set.

This is deliberate selection of vivid examples. The images illustrate what
each reform allowed; they do not measure its average effect, and the
captions say so.

## Site-specific notes

- **Houston and Seattle** reformed in 1998 and 1994, before the imagery
  begins (2012 and 2011). Their frames show change under rules already in
  place, not a clean before and after; the cards and phase labels say so.
  Gray and Millsap (2020) was reviewed at abstract level only, so the
  Houston cards quote no numbers.
- **Auckland.** Much of the visible building in Mt Roskill is Kāinga Ora's
  Roskill South redevelopment (public housing agency), built at densities
  the 2016 plan allowed. The card states this.
- **New York.** The study's finding (more than 4,000 extra homes within
  four years) covers seven rezonings, not Far Rockaway alone.
- **Buffalo.** The study measures parking provided, not homes built. The
  Medical Campus showed more change but is not housing, so it was not
  used.
- **Los Angeles** was dropped: little change shows at this scale and the
  studies disagree. **Portland** was dropped for lack of pre-reform
  imagery.

## Caveats

- Differences in season, sun angle and sensor between years change colors
  and shadows. A 1st to 99th percentile stretch per band evens exposure;
  it does not change what is on the ground.
- Aerial change is not causal evidence. Other forces (demand, public
  building programs, other rule changes) also shape what is built.
- Older NAIP years have 1 m pixels and look softer than later years.

## Reproduction

```bash
Rscript code/build_satellite_frames.R
```

Optional site IDs rebuild only those sites. The script reads only the
pixels inside each frame from Cloud Optimized GeoTIFFs. It writes
`code/app/static/images/satellite/<site>_<year>.webp`, raw GeoTIFF crops to
`data/raw/satellite/<site>/` (ignored by Git), and provenance (item IDs,
acquisition dates, source URLs, checksums) to
`data/raw/satellite/frames.metadata.csv`. Allow about 10 minutes; the
Auckland frames take longest. No API keys are needed.
