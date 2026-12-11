import { test, expect } from '@playwright/test';
test('aerial frames follow the scroll and the reform chapters',
  async ({ page }) => {
    await page.goto('/story/aerials/');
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
    const highlight_toggle = story.getByRole('button', {
      name: 'Highlight changes'
    });
    const outline = story.locator('.aerial_highlight');
    await expect(outline).toBeVisible();
    const points = await outline.locator('.outline_front')
      .getAttribute('points');
    await story.getByRole('button', { name: 'Before (2015)' }).click();
    await expect(year).toHaveText('2015');
    await story.getByRole('button', { name: 'After (2022)' }).click();
    await expect(year).toHaveText('2022');
    await expect(outline.locator('.outline_front'))
      .toHaveAttribute('points', points!);
    await highlight_toggle.click();
    await expect(highlight_toggle).toHaveAttribute('aria-pressed', 'false');
    await expect(outline).toHaveCount(0);
    await highlight_toggle.click();
    await expect(outline).toBeVisible();
    await story.getByRole('button', { name: 'Accessory dwelling units' })
      .click();
    await expect(place).toHaveText('North Hollywood');
    await expect(highlight_toggle).toHaveCount(0);
    await story.getByRole('button', { name: 'Lower development fees' }).click();
    await expect(place).toHaveText('Portland');
    await story.getByRole('button', { name: 'Philadelphia' }).click();
    await expect(place).toHaveText('Philadelphia');
    await page.setViewportSize({ width: 390, height: 844 });
    await expect(story.locator('.satellite_frame')).toBeVisible();
    expect(await page.evaluate(() => document.documentElement.scrollWidth))
      .toBeLessThanOrEqual(390);
    await page.getByRole('link', { name: /Next: See what the homes look like/ })
      .click();
    await expect(page.locator('#street_views .street_photos figure'))
      .toHaveCount(4);
  });
