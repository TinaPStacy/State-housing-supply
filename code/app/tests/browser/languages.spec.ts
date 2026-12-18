import { test, expect } from '@playwright/test';

test('Spanish is the sole translated guide and shows current state estimates',
  async ({ page }) => {
    await page.route('https://get.geojs.io/**', route => route.abort());
    await page.setViewportSize({ width: 390, height: 844 });
    await page.goto('/');
    await expect(page.getByRole('link', { name: 'Español' })).toBeVisible();
    await expect(page.getByRole('navigation', { name: 'Main navigation' })
      .getByRole('link', { name: 'Español' })).toHaveCount(0);
    await expect(page.locator('a[href*="/language/am/"]')).toHaveCount(0);
    await page.getByRole('link', { name: 'Español' }).click();
    await expect(page.locator('main')).toHaveAttribute('lang', 'es');
    const value = page.locator('.reform_bars .bar_value').first();
    await expect(value).toHaveText('23,405');
    await page.locator('#translated_state_select').selectOption('06');
    await expect(value).not.toHaveText('23,405');
    await expect(page.locator('main a.primary'))
      .toHaveAttribute('href', /state=06&slide=1$/);
    expect(await page.evaluate(() => document.documentElement.scrollWidth))
      .toBeLessThanOrEqual(390);
    const removed = await page.request.get('/language/am/');
    expect(removed.status()).toBe(404);
  });
