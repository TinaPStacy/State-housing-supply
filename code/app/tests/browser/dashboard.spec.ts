import { test, expect } from '@playwright/test';

test('palette updates reform fills and survives reload', async ({ page }) => {
  await page.goto('/dashboard/?state=42&slide=1');
  const swatch = page.locator('.policy_picker .swatch').first();
  const color = () => swatch.evaluate(el => getComputedStyle(el).backgroundColor);
  await page.locator('.palette_preview summary').click();
  await page.getByRole('button', { name: 'Navy + teal', exact: true }).click();
  await expect(page.getByRole('button', { name: 'Navy + teal', exact: true }))
    .toHaveAttribute('aria-pressed', 'true');
  await expect.poll(color).toBe('rgb(39, 76, 119)');
  await expect(page.locator('.palette_status').first())
    .toContainText('Navy + teal');
  await expect(page.locator('.brand_icon'))
    .toHaveCSS('color', 'rgb(23, 56, 88)');
  await expect(page.locator('#reference_chart path[stroke="var(--reform-transit)"]')
    .last()).toHaveCSS('stroke', 'rgb(145, 199, 189)');
  await page.reload();
  await expect.poll(color).toBe('rgb(39, 76, 119)');
  await page.locator('.palette_preview summary').click();
  await page.getByRole('button', { name: 'Plum + sage', exact: true }).click();
  await expect.poll(color).toBe('rgb(140, 79, 117)');
  await expect(page.locator('.brand_icon'))
    .toHaveCSS('color', 'rgb(105, 53, 83)');
  await page.getByRole('button', { name: 'Purple + pink + baby blue' }).click();
  await expect.poll(color).toBe('rgb(148, 112, 196)');
  const fills = await page.locator('#simulation_chart > rect').evaluateAll(
    elements => elements.slice(1, 4).map(el => getComputedStyle(el).fill));
  expect(fills).toEqual([
    'rgb(148, 112, 196)', 'rgb(244, 184, 208)', 'rgb(166, 213, 245)'
  ]);
});

test('reform coverage keeps the state shortfall scale fixed',
  async ({ page }) => {
  await page.goto('/dashboard/?state=42&slide=1&share=10');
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
  await page.goto('/dashboard/?state=42');
  await expect(page.getByRole('group', {
    name: 'Choose a state on the map' })).toBeVisible();
  await page.getByRole('button', { name: 'New York', exact: true }).click();
  await expect(page.getByLabel('State', { exact: true })).toHaveValue('36');
  await page.getByLabel('State', { exact: true }).selectOption('42');
  await page.locator('#question-0 summary').click();
  await expect(page.locator('#growth_chart rect')).toHaveCount(7);
  for (const name of ['Illinois', 'New York', 'Ohio', 'Michigan']) {
    await expect(page.locator('#growth_chart text').filter({
      hasText: new RegExp(`^${name}$`) })).toBeVisible();
  }
  await page.getByRole('button', { name: 'Question 2:' }).click();
  await expect(page.locator('#heading-1'))
    .toHaveText('What could reforms add?');
  await page.getByRole('button', { name: 'Question 1:' }).click();
  await page.goBack();
  await expect(page.getByRole('button', { name: 'Question 2:' }))
    .toHaveAttribute('aria-current', 'step');
});

test('nine lots show three separate policy mechanisms', async ({ page }) => {
  await page.goto('/');
  await expect(page.locator('.lot_visual [data-lot]')).toHaveCount(9);
  const captions = [
    'Nine lots: eight homes and one parking site.',
    'Selected site: 1 before → 4 after · +3 net homes',
    'Selected site: 1 before → 8 after · +7 net homes',
    'Selected site: 0 before → 4 after · +4 net homes'
  ];
  for (const stage of [0, 1, 2, 3, 0]) {
    await page.locator(`[data-stage="${stage}"]`).evaluate(el =>
      el.scrollIntoView({ block: 'center' }));
    await expect(page.locator('.lot_visual figcaption'))
      .toHaveText(captions[stage]);
  }
  await page.getByLabel('Choose a state').selectOption('36');
  await page.getByRole('link', { name: 'Explore your state' }).click();
  await expect(page.getByLabel('State', { exact: true })).toHaveValue('36');
});

test('mobile and reduced motion remain readable', async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.emulateMedia({ reducedMotion: 'reduce' });
  await page.goto('/');
  await page.locator('[data-stage="2"]').evaluate(el =>
    el.scrollIntoView({ block: 'center' }));
  await expect(page.locator('.lot_visual figcaption'))
    .toHaveText('Selected site: 1 before → 8 after · +7 net homes');
  expect(await page.evaluate(() => document.documentElement.scrollWidth))
    .toBeLessThanOrEqual(390);
  await page.getByRole('link', { name: 'Skip to your state' }).click();
  for (let slide = 1; slide <= 2; slide += 1) {
    await page.getByRole('button', { name: `Question ${slide}:` }).click();
    expect(await page.evaluate(() => document.documentElement.scrollWidth))
      .toBeLessThanOrEqual(390);
  }
  await page.getByRole('button', { name: 'Question 1:' }).focus();
  await page.keyboard.press('Enter');
  await expect(page.locator('#heading-0')).toBeFocused();
});

test('legacy reform links open the simulator with that reform',
  async ({ page }) => {
    await page.goto('/dashboard/?slide=3&state=42&reform=parking');
    await expect(page.getByRole('checkbox', { name: /Parking reform/ }))
      .toBeChecked();
    await expect(page.getByRole('checkbox', { name: /Missing middle/ })).not.toBeChecked();
    await page.getByRole('link', { name: 'The research' }).click();
    await expect(page.getByRole('heading', { name: 'Auckland' })).toBeVisible();
  });

test('combined reforms, takeaway, table and URL stay consistent',
  async ({ page }) => {
    await page.goto('/dashboard/?state=42&slide=1');
    await expect(page.locator('#simulation_chart')).toBeVisible();
    const total = async () => Number((await page
      .locator('.simulation_counter strong').innerText())
      .replace(/[+,]/g, ''));
    const all = await total();
    expect(all).toBeGreaterThan(0);
    await expect(page.locator('.takeaway_text')).toContainText('Pennsylvania');
    await page.getByRole('checkbox', { name: /Parking reform/ }).uncheck();
    expect(await total()).toBeLessThan(all);
    await page.locator('#simulation_year').fill('3');
    await expect(page.locator('.simulation_counter span').first())
      .toContainText('2029');
    await page.reload();
    await expect(page.locator('#simulation_year')).toHaveValue('3');
    await expect(page.getByRole('checkbox', { name: /Parking reform/ })).not.toBeChecked();
    await page.getByText('Adjust the assumptions', { exact: true }).click();
    await page.getByLabel('Response relative to research case').selectOption('0');
    await expect(page.locator('.simulation_counter strong')).toHaveText('+0');
    const download = page.waitForEvent('download');
    await page.getByRole('button', { name: 'Download this simulation CSV' }).click();
    expect((await download).suggestedFilename()).toContain('exploratory-42');
  });
