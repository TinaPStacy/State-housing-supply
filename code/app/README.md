# State Housing Supply website

Run from this directory:

```sh
npm ci
npm run dev
```

The homepage is a six-chapter introduction (about four minutes). A state
selection and question-based links lead into a four-step dashboard.
The dashboard starts with history, adds the baseline, then reveals policy
controls and comparisons. Advanced readers can skip directly to step four.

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
