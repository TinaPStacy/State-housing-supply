import { test, expect } from '@playwright/test';

test('translated guides use the current state estimates on mobile',
  async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    for (const locale of ['es', 'am']) {
      await page.goto(`/language/${locale}/`);
      await expect(page.locator('main')).toHaveAttribute('lang', locale);
      const value = page.locator('.reform_bars .bar_value').first();
      await expect(value).toHaveText('23,405');
      await page.locator('#translated_state_select').selectOption('06');
      await expect(value).not.toHaveText('23,405');
      await expect(page.locator('main a.primary'))
        .toHaveAttribute('href', /state=06&slide=1$/);
      expect(await page.evaluate(() => document.documentElement.scrollWidth))
        .toBeLessThanOrEqual(390);
    }
  });
