import { test, expect } from '@playwright/test';

test('state gap estimates use the cost-adjusted model',
  async ({ page }) => {
    await page.goto('/dashboard/?state=42');
    const question = page.locator('#question-0');
    const table = question.getByRole('table').first();
    await expect(question).toContainText('93,052 homes');
    await expect(table).toBeHidden();
    await question.getByText('Details, context and data', { exact: true })
      .click();
    await expect(table.getByRole('row', { name: /2000/ })).toBeVisible();
    await expect(table.getByRole('row', { name: /2024/ }))
      .toContainText('93,052');
    await expect(question.getByText('Download estimates'))
      .toHaveAttribute('href', /national_shortfalls.csv$/);
    await expect(question.getByText('Historical comparison'))
      .toHaveCount(0);

    await page.getByLabel('State', { exact: true }).selectOption('02');
    await expect(question).toContainText('0 homes');
    await expect(table.getByRole('row', { name: /2024/ }))
      .toContainText('1,916');
    await expect(page.locator('#question-1')).toContainText(
      'By 2031, the gap will likely change');
    await expect(page.locator('#pa_benchmark_chart')).toContainText(
      'Estimated 2024 housing gap: 0 homes');
    await page.setViewportSize({ width: 390, height: 844 });
    await expect(table).toBeVisible();
  });
