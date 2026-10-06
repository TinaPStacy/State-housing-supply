# State Housing Supply website

Run from this directory:

```sh
npm ci
npm run dev
```

The homepage is a scrolling introduction (about two minutes), including a
3-by-3 neighborhood illustrating three separate reform mechanisms. A state selection leads
into four dashboard slides: stock, annual change, reform projections, and
additional homes. The policy slide connects illustrations to research; state impacts
remain "Not yet estimated" until validated results are available. Advanced readers can skip the introduction.

Publication data come from the R pipeline at the repository root. Do not
edit generated CSVs to invent policy results. Empty policy tables mean
estimation is pending. The build validates data contracts; the separate
empirical release check deliberately fails until all three scenarios pass.

```sh
npm run check
npm test
npx playwright install chromium
npm run test:e2e
npm run build
npm run release:check
```

The app is static, local-first, and contains no API key or browser data
acquisition. `npm run preview` serves the built site locally.
