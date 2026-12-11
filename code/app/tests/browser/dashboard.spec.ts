import { test, expect } from '@playwright/test';

test('parking controls carry through shared links and the state brief',
  async ({ page }) => {
    await page.goto('/dashboard/?state=42&slide=1');
    await page.getByText('Advanced parking assumptions', { exact: true })
      .click();
    const response = page.getByLabel('Construction response to lower costs');
    await response.selectOption('0');
    const bar = page.locator('rect[data-year="2031"][data-scenario="parking"]');
    await expect(bar.locator('title')).toContainText('586 extra homes');
    await page.getByRole('button', { name: 'Copy scenario link' }).click();
    await expect(page).toHaveURL(/parking_response=0/);
    await page.reload();
    await expect(bar.locator('title')).toContainText('586 extra homes');
    const saved = page.waitForEvent('download');
    await page.getByRole('button', { name: 'Download policy brief' }).click();
    expect((await saved).suggestedFilename()).toBe('pennsylvania-brief.txt');
  });

test('fixed palette and branding remain in place', async ({ page }) => {
  await page.goto('/dashboard/?state=06&slide=1');
  await expect(page.locator('html')).toHaveAttribute('data-palette', 'equicity');
  await expect(page.locator('html')).toHaveAttribute('data-background', 'cream');
  await expect(page.locator('.palette_preview')).toHaveCount(0);
  await expect(page.locator('.equicity_logo'))
    .toHaveAttribute('alt', 'EquiCity Research');
  await expect(page.locator('#pa_benchmark_chart rect').first())
    .toHaveCSS('fill', 'rgb(150, 122, 171)');
});

test('reform coverage keeps the state shortfall scale fixed',
  async ({ page }) => {
  await page.goto('/dashboard/?state=06&slide=1&share=10');
  const comparison = page.locator('#pa_benchmark_chart');
  await expect(comparison.locator(':scope > title')).toHaveText(
    'California: additional net homes above baseline');
  const comparison_top = await comparison.getAttribute('data-axis-top');
  const gap = Math.round(Number(comparison_top)).toLocaleString('en-US');
  await expect(comparison.getByText(`Estimated 2024 housing gap: ${gap} homes`,
    { exact: true })).toBeVisible();
  await expect(comparison.locator('line[stroke-dasharray]')).toHaveCount(1);
  await expect(comparison.getByText(Math.round(Number(comparison_top))
    .toLocaleString('en-US'), { exact: true })).toBeVisible();
  await page.getByLabel('Detached homes covered by missing middle reform',
    { exact: false }).selectOption('10');
  await expect(comparison).toHaveAttribute('data-axis-top', comparison_top!);
  const chart = page.locator('#simulation_chart');
  await expect(chart).toBeVisible();
  await expect(page.locator('#simulation_share')).toBeEnabled();
  const axis_top = await chart.getAttribute('data-axis-top');
  const tick_labels = chart.locator('text[text-anchor="end"]');
  const labels = await tick_labels.allTextContents();
  const total = await page.locator('.simulation_counter strong').innerText();
  await page.locator('#simulation_share').selectOption('50');
  await expect(chart).toHaveAttribute('data-axis-top', axis_top!);
  expect(await tick_labels.allTextContents()).toEqual(labels);
  await expect(page.locator('.simulation_counter strong'))
    .not.toHaveText(total);
  await page.locator('#simulation_share').selectOption('0');
  await expect(chart).toHaveAttribute('data-axis-top', axis_top!);
  await expect(page.locator('.simulation_counter strong')).toHaveText('+0');
});

test('map, shortfall context and browser history', async ({ page }) => {
  await page.goto('/story/states/');
  await expect(page.getByRole('group', {
    name: 'Choose a state on the map' })).toBeVisible();
  await page.getByRole('button', { name: 'New York', exact: true }).click();
  await expect(page.getByLabel('State', { exact: true })).toHaveValue('36');
  await expect(page.locator('.state_tiles')).toHaveCount(0);
  await page.getByLabel('State', { exact: true }).selectOption('42');
  await page.locator('#question-0 summary').click();
  await expect(page.locator('#growth_chart rect')).toHaveCount(7);
  for (const name of ['Illinois', 'New York', 'Ohio', 'Michigan']) {
    await expect(page.locator('#growth_chart text').filter({
      hasText: new RegExp(`^${name}$`) })).toBeVisible();
  }
  await page.getByRole('button', { name: 'Question 2:' }).click();
  await expect(page.locator('#heading-0')).toBeFocused();
  await page.getByRole('button', { name: 'Question 1:' }).click();
  await page.goBack();
  await expect(page.getByRole('button', { name: 'Question 2:' }))
    .toHaveAttribute('aria-current', 'step');
});

test('Next navigation and five policy illustrations work together',
  async ({ page }) => {
  await page.goto('/');
  await expect(page.locator('.lot_visual')).toHaveCount(0);
  await page.getByRole('link', { name: /Next: Why would new housing/ }).click();
  await expect(page).toHaveURL(/story\/why-supply\/$/);
  await page.getByRole('link', { name: /Next: Five ways/ }).click();
  await expect(page).toHaveURL(/story\/reforms\/$/);
  await expect(page.locator('.lot_visual [data-lot]')).toHaveCount(9);
  const captions = [
    'Nine lots: eight homes and one parking site.',
    'Selected site: 1 before → 4 after · +3 net homes',
    'Selected site: 1 before → 8 after · +7 net homes',
    'Selected site: 0 before → 4 after · +4 net homes',
    'Selected site: 1 before → 2 after · +1 net homes',
    'An example project saves $25,000 per home.'
  ];
  for (const stage of [0, 1, 2, 3, 4, 5, 0]) {
    await page.locator(`[data-stage="${stage}"]`).evaluate(el =>
      el.scrollIntoView({ block: 'center' }));
    await expect(page.locator('.lot_visual figcaption'))
      .toHaveText(captions[stage]);
  }
  await page.getByRole('link', { name: /Next: See the change from above/ }).click();
  await page.getByRole('link', { name: /Next: See what the homes look like/ }).click();
  await page.getByRole('link', { name: /Next: How many homes/ }).click();
  await page.getByLabel('Choose a state', { exact: true }).selectOption('36');
  await page.getByRole('button', { name: 'Explore your state →' }).click();
  await expect(page.getByLabel('State', { exact: true })).toHaveValue('36');
});

test('mobile and reduced motion remain readable', async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.emulateMedia({ reducedMotion: 'reduce' });
  await page.goto('/');
  await expect(page.getByRole('heading', { level: 1 })).toHaveText(
    'America is short of homes. States can change that.');
  expect(await page.evaluate(() => document.documentElement.scrollWidth))
    .toBeLessThanOrEqual(390);
  await page.goto('/story/reforms/');
  await page.getByRole('button', { name: 'Homes near transit' }).click();
  await expect(page.locator('.lot_visual figcaption'))
    .toHaveText('Selected site: 1 before → 8 after · +7 net homes');
  await page.goto('/story/states/');
  await page.getByLabel('Choose a state', { exact: true }).selectOption('51');
  await page.getByRole('button', { name: 'Explore your state →' }).click();
  await expect(page).toHaveURL(/state=51/);
  for (let slide = 1; slide <= 2; slide += 1) {
    await page.getByRole('button', { name: `Question ${slide}:` }).click();
    expect(await page.evaluate(() => document.documentElement.scrollWidth))
      .toBeLessThanOrEqual(390);
  }
  await page.getByRole('button', { name: 'Question 1:' }).focus();
  await page.keyboard.press('Enter');
  await expect(page.locator('#heading-1')).toBeFocused();
});

test('legacy reform links open the simulator with that reform',
  async ({ page }) => {
    await page.goto('/dashboard/?slide=3&state=06&reform=parking');
    const legacy = page.locator('details').filter({
      has: page.locator('#simulation_chart') });
    await expect(legacy.getByRole('checkbox', { name: /Parking reform/ }))
      .toBeChecked();
    await expect(legacy.getByRole('checkbox', { name: /Missing middle/ }))
      .not.toBeChecked();
    await page.getByRole('link', { name: 'The research' }).click();
    await expect(page.getByRole('heading', { name: 'Auckland' })).toBeVisible();
  });

test('combined reforms, takeaway, table and URL stay consistent',
  async ({ page }) => {
    await page.goto('/dashboard/?state=06&slide=1');
    await page.locator('summary').filter({
      hasText: 'Earlier exploratory simulator' }).click();
    const legacy = page.locator('details').filter({
      has: page.locator('#simulation_chart') });
    await expect(page.locator('#simulation_chart')).toBeVisible();
    const total = async () => Number((await page
      .locator('.simulation_counter strong').innerText())
      .replace(/[+,]/g, ''));
    const all = await total();
    expect(all).toBeGreaterThan(0);
    await expect(page.locator('.takeaway_text')).toContainText('California');
    await legacy.getByRole('checkbox', { name: /Parking reform/ }).uncheck();
    expect(await total()).toBeLessThan(all);
    await page.locator('#simulation_year').fill('3');
    await expect(page.locator('.simulation_counter span').first())
      .toContainText('2029');
    await page.reload();
    await expect(page.locator('#simulation_year')).toHaveValue('3');
    await expect(legacy.getByRole('checkbox', { name: /Parking reform/ }))
      .not.toBeChecked();
    await page.getByText('Adjust the assumptions', { exact: true }).click();
    await page.getByLabel('Response relative to research case').selectOption('0');
    await expect(page.locator('.simulation_counter strong')).toHaveText('+0');
    const download = page.waitForEvent('download');
    await page.getByRole('button', { name: 'Download this simulation CSV' }).click();
    expect((await download).suggestedFilename()).toContain('exploratory-06');
  });

test('Pennsylvania comparisons match the published calculation',
  async ({ page }) => {
    await page.goto('/dashboard/?state=42&slide=1');
    const response = await page.request.get('/data/pa_benchmark_comparison.csv');
    const { csvParse } = await import('d3-dsv');
    const rows = csvParse(await response.text());
    const central = rows.filter(row => row.setting === 'central');
    const summary = page.locator('.central_summary');
    await expect(summary.getByRole('listitem').filter({ visible: true }))
      .toHaveCount(5);
    for (const [index, row] of central.entries()) {
      const number = Math.round(+row.additional_net_homes)
        .toLocaleString('en-US');
      await expect(summary.locator('.bar_value').nth(index))
        .toHaveText(number);
    }
    await expect(page.locator('#question-1'))
      .toContainText('confidence interval for statewide housing production');
    await expect(page.locator('#simulation_chart')).toHaveCount(0);
    const chart = page.locator('#pa_benchmark_chart');
    await expect(page.getByRole('heading', { name: 'How short is the state?' }))
      .toBeVisible();
    await expect(page.locator('#question-0 table').first()).toBeHidden();
    const chart_top = await chart.evaluate(el => el.getBoundingClientRect().top);
    const gap_top = await page.locator('#heading-0').evaluate(el =>
      el.getBoundingClientRect().top);
    expect(chart_top).toBeLessThan(gap_top);
    await expect(chart.locator('rect')).toHaveCount(25);
    for (const year of [2027, 2028, 2029, 2030, 2031]) {
      const segments = chart.locator(`rect[data-year="${year}"]`);
      await expect(segments).toHaveCount(5);
      const positions = await segments.evaluateAll(elements =>
        elements.map(element => element.getAttribute('x')));
      expect(new Set(positions).size).toBe(1);
    }
    const shortages = await page.request.get('/data/national_shortfalls.csv');
    const latest = csvParse(await shortages.text())
      .find(row => row.state_fips === '42' && row.year === '2024' &&
        row.specification === 'demographic_controls' &&
        +row.rent_percentile === 25 && +row.vacancy_target === 0.05)!;
    const axis = +latest.shortfall || Math.max(1,
      ...rows.map(row => +row.additional_net_homes));
    if (+latest.shortfall === 0) {
      await expect(chart.getByText('Estimated 2024 housing gap: 0 homes',
        { exact: true })).toBeVisible();
      await expect(page.getByText(/estimates a statewide gap of 0 homes/))
        .toBeVisible();
    }
    await expect(chart).toHaveAttribute('data-axis-top', String(axis));
    const transit_bar = chart.locator(
      'rect[data-scenario="transit_density"][data-year="2031"]');
    const medium_height = await transit_bar.getAttribute('height');
    await page.getByLabel('Allowed density near transit (central case)')
      .selectOption({ label: 'High (+2.0 FAR)' });
    await expect(transit_bar).not.toHaveAttribute('height', medium_height!);
    await expect(chart).toHaveAttribute('data-axis-top', String(axis));
    await expect(chart.locator('rect').first())
      .toHaveCSS('fill', 'rgb(150, 122, 171)');
  });
