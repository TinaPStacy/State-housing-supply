import { test, expect } from '@playwright/test';
test('aerial frames follow the scroll and the reform chapters',
  async ({ page }) => {
    await page.goto('/');
    const story = page.locator('.satellite_story');
    const place = story.locator('.satellite_place');
    const year = story.locator('.satellite_year');
    const cards = story.locator('.scene_copy[data-satellite-step]');
    await cards.first().scrollIntoViewIfNeeded();
    const first_year = await year.textContent();
    await cards.nth(1).scrollIntoViewIfNeeded();
    await expect(year).not.toHaveText(first_year!);
    await expect(story.locator('img.visible')).toHaveCount(1);
    await story.getByRole('button', { name: 'Parking reform' }).click();
    await expect(place).toHaveText('Buffalo');
    await expect(story.getByRole('button', { name: 'Parking reform' }))
      .toHaveAttribute('aria-current', 'step');
    await expect(story.locator('.street_photos').filter({
      hasText: 'Apartments along Main Street'
    }).locator('xpath=..')).toContainText('Buffalo');
    await story.getByRole('button', { name: 'Philadelphia' }).click();
    await expect(place).toHaveText('Philadelphia');
    await page.setViewportSize({ width: 390, height: 844 });
    await expect(story.locator('.satellite_frame')).toBeVisible();
    expect(await page.evaluate(() => document.documentElement.scrollWidth))
      .toBeLessThanOrEqual(390);
  });
