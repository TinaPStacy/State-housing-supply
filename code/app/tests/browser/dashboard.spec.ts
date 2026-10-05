import { test, expect } from '@playwright/test';

test('real history, unavailable policies, state changes and URL', async ({ page }) => {
  const errors: string[] = [];
  page.on('pageerror', error => errors.push(error.message));
  await page.goto('/dashboard/?step=3');
  await expect(page.locator('#housing_chart')).toBeVisible();
  await expect(page.getByRole('checkbox')).toHaveCount(3);
  for (const checkbox of await page.getByRole('checkbox').all()) {
    await expect(checkbox).toBeDisabled();
  }
  await page.getByLabel('State', { exact: true }).selectOption('36');
  await expect(page.locator('#housing_chart')).toBeVisible();
  await expect(page).toHaveURL(/state=36/);
  await page.reload();
  await expect(page.getByLabel('State', { exact: true })).toHaveValue('36');
  await page.getByLabel('State', { exact: true }).selectOption('42');
  await expect(page.locator('#housing_chart')).toBeVisible();
  expect(errors).toEqual([]);
});
test('mobile layout and research pages', async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto('/dashboard/?step=3');
  expect(await page.evaluate(() => document.documentElement.scrollWidth))
    .toBeLessThanOrEqual(390);
  await page.getByRole('link', { name: 'Methods', exact: true }).click();
  await expect(page.getByRole('heading', { level: 1 })).toContainText('evidence');
  await page.getByRole('link', { name: 'Evidence & data', exact: true }).click();
  await expect(page.getByRole('heading', { name: 'Auckland' })).toBeVisible();
});

test('introduction guides, branches and carries the selected state', async ({ page }) => {
  await page.goto('/');
  await expect(page.getByRole('heading', { level: 1 }))
    .toHaveText('A home that fits your life.');
  await page.getByLabel('Where would you like to explore?').selectOption('36');
  await page.getByRole('button', { name: 'Elena: near family' }).click();
  await expect(page.getByText('Elena wants to stay near family.')).toBeVisible();
  await page.getByRole('button', { name: 'Continue' }).click();
  await expect(page.locator('#housing_chart')).toBeVisible();
  await page.getByRole('button', { name: 'Chapter 4:', exact: false }).click();
  await page.getByRole('link', { name: 'What do we know about reforms?' }).click();
  await expect(page).toHaveURL(/state=36/);
  await expect(page).toHaveURL(/step=2/);
  await expect(page.getByLabel('State', { exact: true })).toHaveValue('36');
  await expect(page.getByRole('heading', { name: 'Explore a reform' }))
    .toBeVisible();
});

test('introduction mobile has no overflow and skip link works', async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto('/');
  for (let chapter = 1; chapter <= 4; chapter += 1) {
    await page.getByRole('button', { name: `Chapter ${chapter}:` }).click();
    expect(await page.evaluate(() => document.documentElement.scrollWidth))
      .toBeLessThanOrEqual(390);
  }
  await page.getByRole('link', { name: 'Skip to dashboard' }).click();
  await expect(page).toHaveURL(/dashboard/);
});

