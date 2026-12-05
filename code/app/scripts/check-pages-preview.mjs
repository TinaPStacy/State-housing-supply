import assert from 'node:assert/strict';
import { chromium } from '@playwright/test';

// Exercise the built site at its deployed subpath, including direct links.
const preview_url = process.argv[2];
if (!preview_url) throw new Error('Pass the full preview URL, ending in /.');
const browser = await chromium.launch({
  channel: process.env.BROWSER_CHANNEL || 'chromium'
});
try {
  const page = await browser.newPage();
  const errors = [];
  page.on('pageerror', error => errors.push(error.message));
  page.on('response', response => {
    if (response.url().startsWith(preview_url) && response.status() >= 400) {
      errors.push(`${response.status()}: ${response.url()}`);
    }
  });
  for (const path of ['', 'dashboard/?state=42', 'methods/', 'evidence/',
      'affordability/']) {
    const response = await page.goto(new URL(path, preview_url).href);
    assert.equal(response.status(), 200, path);
    if (!path) {
      await page.locator('.palette_preview button').first()
        .waitFor({ state: 'attached' });
      assert.equal(await page.locator('html').getAttribute('data-palette'),
        'plum');
      assert.equal(await page.locator('html').getAttribute('data-background'),
        'stone');
      await page.getByRole('heading', {
        name: 'Why would new housing make housing more affordable?' }).waitFor();
    }
    await page.locator('.palette_preview summary').click();
    await page.getByRole('button', { name: 'Navy + teal', exact: true })
      .click();
    assert.equal(await page.locator('html').getAttribute('data-palette'),
      'teal');
    const internal_links = await page.locator('.site_header a')
      .evaluateAll(links => links.map(link => link.href));
    assert.ok(internal_links.every(link => link.startsWith(preview_url)));
  }
  await page.goto(new URL('dashboard/?state=42', preview_url).href);
  await page.locator('#simulation_chart').waitFor();
  assert.equal(await page.locator('html').getAttribute('data-palette'),
    'teal');
  assert.equal(await page.locator('#stock_chart path[stroke]').last()
    .evaluate(element => getComputedStyle(element).stroke),
  'rgb(39, 76, 119)');
  assert.deepEqual(errors, []);
  console.log('Hosted paths, data, navigation and saved palette passed.');
} finally {
  await browser.close();
}
