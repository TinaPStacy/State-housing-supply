import { test, expect } from '@playwright/test';
test('annual shortfall changes with state and provides data', async ({ page }) => {
  await page.goto('/dashboard/?state=42');
  await expect(page.locator('#stock_chart')).toContainText('Pennsylvania');
  await expect(page.locator('#stock_chart circle[data-year="2020"]'))
    .toHaveAttribute('data-interpolated', 'true');
  await expect(page.locator('#stock_chart')).toContainText('2020 interpolated');
  await expect(page.locator('#question-0')).toContainText('49,000 homes');
  await page.getByLabel('State', { exact: true }).selectOption('06');
  await expect(page.locator('#stock_chart')).toContainText('California');
  await page.locator('#question-0 summary').click();
  await expect(page.locator('#question-0')).toContainText('2010');
  await expect(page.getByText('Download annual state shortfalls CSV'))
    .toHaveAttribute('href', /state_shortages.csv$/);
  await page.setViewportSize({ width: 390, height: 844 });
  await expect(page.locator('#stock_chart')).toBeVisible();
});
