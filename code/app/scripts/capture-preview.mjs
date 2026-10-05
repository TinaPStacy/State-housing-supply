import { chromium, expect } from '@playwright/test';
import { mkdir } from 'node:fs/promises';
const directory = new URL('../../../output/previews/', import.meta.url);
await mkdir(directory, { recursive: true });
const browser = await chromium.launch();
const page = await browser.newPage({ viewport: { width: 1440, height: 1000 } });
await page.goto('http://127.0.0.1:5173/');
await expect(page.getByRole('button', { name: 'Continue' })).toBeEnabled();
await page.screenshot({ path: new URL('homepage.png', directory).pathname
  .replace(/^\/(\w:)/, '$1'), fullPage: true });
await page.goto('http://127.0.0.1:5173/?slide=1');
await page.locator('#housing_chart').waitFor();
await page.screenshot({ path: new URL('baseline-introduction.png', directory)
  .pathname.replace(/^\/(\w:)/, '$1'), fullPage: true });
await page.goto('http://127.0.0.1:5173/dashboard/?step=1');
await page.locator('#housing_chart').waitFor();
await page.screenshot({ path: new URL('dashboard.png', directory).pathname
  .replace(/^\/(\w:)/, '$1'), fullPage: true });
await browser.close();

