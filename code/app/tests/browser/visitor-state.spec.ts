import { test, expect } from '@playwright/test';

const endpoint = 'https://get.geojs.io/v1/ip/geo.json';

test('opening story uses the shared footer', async ({ page }) => {
  await page.goto('/');
  await expect(page.locator('main')).not.toContainText('Developed by');
  await expect(page.locator('footer')).toBeVisible();
  await expect(page.locator('footer')).toContainText('Brian Stacy, PhD');
});

test('local state is suggested and explicit state links win', async ({ page }) => {
  await page.route(endpoint, route => route.fulfill({ json: {
    country_code: 'US', region: 'Virginia'
  }}));
  await page.goto('/story/states/');
  await expect(page.locator('#intro_state')).toHaveValue('51');
  await page.goto('/dashboard/?slide=1');
  await expect(page.locator('#state')).toHaveValue('51');
  await expect(page).toHaveURL(/state=51/);
  await page.goto('/dashboard/?state=06&slide=1');
  await expect(page.locator('#state')).toHaveValue('06');
  await page.locator('#state').selectOption('48');
  await expect(page).toHaveURL(/state=48/);
  await page.goto('/language/es/');
  await expect(page.locator('#translated_state_select')).toHaveValue('51');
});

test('non-US lookup falls back to Pennsylvania', async ({ page }) => {
  await page.route(endpoint, route => route.fulfill({ json: {
    country_code: 'CA', region: 'Ontario'
  }}));
  const response = page.waitForResponse(endpoint);
  await page.goto('/story/states/');
  await response;
  await expect(page.locator('#intro_state')).toHaveValue('42');
});
