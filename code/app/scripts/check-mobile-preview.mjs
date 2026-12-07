import assert from 'node:assert/strict';
import { chromium } from '@playwright/test';
import { mkdir, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';

const preview_url = process.argv[2];
if (!preview_url) throw new Error('Pass the full site URL ending in /.');
const output_dir = new URL('../../../output/previews/', import.meta.url);
await mkdir(output_dir, { recursive: true });
const browser = await chromium.launch({
  channel: process.env.BROWSER_CHANNEL || 'chromium'
});
const results = [];
try {
  for (const width of [360, 390]) {
    const context = await browser.newContext({
      viewport: { width, height: 844 }, isMobile: true, hasTouch: true,
      reducedMotion: 'reduce'
    });
    const page = await context.newPage();
    for (const path of ['', 'dashboard/?state=42', 'methods/', 'evidence/',
        'affordability/']) {
      await page.goto(new URL(path, preview_url).href);
      await page.locator('.palette_preview summary').click();
      await page.getByRole('group', { name: 'Preview fonts' })
        .getByRole('button', { name: 'Georgia', exact: true }).click();
      let page_width = await page.evaluate(() =>
        document.documentElement.scrollWidth);
      assert.ok(page_width <= width, `${width}px overflow on ${path}`);
      await page.locator('.palette_preview summary').click();
      if (!path) {
        await page.screenshot({ path: fileURLToPath(new URL(
          `mobile-home-${width}.png`, output_dir)) });
        await page.locator('.neighborhood_visual').scrollIntoViewIfNeeded();
        await page.locator('.neighborhood_visual').screenshot({
          path: fileURLToPath(new URL(`mobile-neighborhood-${width}.png`,
            output_dir))
        });
        await page.locator('.satellite_chapters')
          .getByRole('button', { name: 'Houston', exact: true }).click();
        const comparison = page.getByRole('group', {
          name: 'Compare before and after views of Houston' });
        await comparison.getByRole('button', { name: 'After (2022)' }).click();
        await page.waitForFunction(() => document.querySelector(
          '.satellite_year').textContent === '2022');
        await comparison.getByRole('button', { name: 'Before (2012)' }).click();
        await page.waitForFunction(() => document.querySelector(
          '.satellite_year').textContent === '2012');
        await page.screenshot({ path: fileURLToPath(new URL(
          `mobile-aerial-${width}.png`, output_dir)) });
        const photos = page.locator('.street_photos img');
        assert.equal(await photos.count(), 3);
        for (const photo of await photos.all()) {
          await photo.scrollIntoViewIfNeeded();
        }
        await page.waitForFunction(() => [...document.querySelectorAll(
          '.street_photos img')].every(image => image.complete &&
            image.naturalWidth > 0));
        await photos.evaluateAll(images => Promise.all(
          images.map(image => image.decode())));
        await photos.first().scrollIntoViewIfNeeded();
        await page.locator('.street_photos').screenshot({
          path: fileURLToPath(new URL(`mobile-photos-${width}.png`, output_dir))
        });
      }
      if (path.startsWith('dashboard')) {
        const state_map = page.getByRole('group', {
          name: 'Choose a state on the map' });
        assert.equal(await state_map.getByRole('button').count(), 51);
        await state_map.getByRole('button', { name: 'California',
          exact: true }).click();
        assert.equal(await page.locator('#state').inputValue(), '06');
        await state_map.getByRole('button', { name: 'California',
          exact: true }).press('Enter');
        await state_map.getByRole('button', { name: 'Pennsylvania',
          exact: true }).click();
        assert.equal(await page.locator('#state').inputValue(), '42');
        await state_map.screenshot({ path: fileURLToPath(new URL(
          `mobile-state-map-${width}.png`, output_dir)) });
        await page.getByRole('button', { name: 'Question 2:' }).click();
        assert.equal(await page.locator('.comparison_grid article').count(),
          3);
        await page.screenshot({ path: fileURLToPath(new URL(
          `mobile-dashboard-${width}.png`, output_dir)) });
        page_width = await page.evaluate(() =>
          document.documentElement.scrollWidth);
        assert.ok(page_width <= width, 'Dashboard page overflow');
      }
      if (path === 'affordability/') {
        await page.screenshot({ path: fileURLToPath(new URL(
          `mobile-affordability-${width}.png`, output_dir)) });
      }
      if (path === 'evidence/') {
        assert.match(await page.locator('h1').textContent(),
          /Why would new housing make housing more affordable/);
        await page.screenshot({ path: fileURLToPath(new URL(
          `mobile-research-${width}.png`, output_dir)) });
      }
      results.push({ width, path: path || '/', page_width, status: 'passed' });
    }
    await context.close();
  }
  await writeFile(new URL('mobile-check.csv', output_dir),
    'width,path,page_width,status\n' + results.map(row =>
      [row.width, row.path, row.page_width, row.status].join(',')).join('\n'));
  console.log('Phone checks passed at 360px and 390px on all five pages.');
} finally {
  await browser.close();
}
