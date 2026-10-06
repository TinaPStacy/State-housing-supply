import { test, expect } from '@playwright/test';

test('map, growth comparison, policy and browser history', async ({ page }) => {
  await page.goto('/dashboard/?state=42');
  await page.getByText('Explore the state map', { exact: true }).click();
  await page.getByRole('button', { name: 'New York', exact: true }).click();
  await expect(page.getByLabel('State', { exact: true })).toHaveValue('36');
  await page.getByRole('button', { name: 'Slide 3:' }).click();
  await expect(page.getByRole('heading', { level: 1 }))
    .toHaveText('How does growth compare?');
  await expect(page.locator('#housing_chart')).toBeVisible();
  await page.getByRole('button', { name: 'Next' }).click();
  await page.getByLabel('Explore a policy').selectOption('parking');
  await expect(page.getByText('Buffalo research', { exact: false })).toBeVisible();
  await page.reload();
  await expect(page.getByLabel('Explore a policy')).toHaveValue('parking');
  await page.getByRole('button', { name: 'Back', exact: false }).click();
  await page.goBack();
  await expect(page.getByRole('heading', { level: 1 }))
    .toHaveText('How many additional homes?');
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
  await page.getByLabel('Where would you like to explore?').selectOption('36');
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
  await page.getByRole('link', { name: 'Skip to dashboard' }).click();
  for (let slide = 1; slide <= 4; slide += 1) {
    await page.getByRole('button', { name: `Slide ${slide}:` }).click();
    expect(await page.evaluate(() => document.documentElement.scrollWidth))
      .toBeLessThanOrEqual(390);
  }
  await page.getByRole('button', { name: 'Back' }).focus();
  await page.keyboard.press('Enter');
  await expect(page.getByRole('heading', { level: 1 })).toBeFocused();
});

test('legacy reform links and research pages', async ({ page }) => {
  await page.goto('/dashboard/?slide=3&state=42');
  await expect(page.getByLabel('Explore a policy')).toBeVisible();
  await page.getByRole('link', { name: 'Read the policy evidence' }).click();
  await expect(page.getByRole('heading', { name: 'Auckland' })).toBeVisible();
});
test('closing page invites another state exploration', async ({ page }) => {
  await page.goto('/dashboard/?state=12&slide=3');
  await page.getByRole('link', { name: 'Looking ahead' }).click();
  await expect(page.getByRole('heading', { level: 1 }))
    .toHaveText('More places to call home.');
  await page.getByLabel('Choose a state', { exact: true }).selectOption('36');
  await page.getByRole('link', { name: 'Explore this state' }).click();
  await expect(page.getByLabel('State', { exact: true })).toHaveValue('36');
});
