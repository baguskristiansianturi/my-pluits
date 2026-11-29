"use strict";
const assert = require("node:assert/strict");
const { chromium } = require("playwright");

(async () => {
  const browser = await chromium.launch({ headless: true });
  const viewports = [
    [320, 568], [360, 640], [375, 667], [390, 844], [412, 915],
    [430, 932], [600, 900], [768, 1024], [840, 900], [1024, 768], [1280, 900]
  ];
  const failures = [];
  try {
    for (const [width, height] of viewports) {
      const page = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: 1 });
      page.on("pageerror", error => failures.push(`${width}x${height}: ${error.message}`));
      await page.goto("http://127.0.0.1:4173/", { waitUntil: "networkidle" });
      await page.waitForTimeout(150);
      const metrics = await page.evaluate(() => {
        const shell = document.querySelector(".app-shell");
        const rect = shell ? shell.getBoundingClientRect() : null;
        return {
          viewport: window.innerWidth,
          documentWidth: document.documentElement.scrollWidth,
          bodyWidth: document.body.scrollWidth,
          shellWidth: rect ? rect.width : null,
          shellRight: rect ? rect.right : null
        };
      });
      if (metrics.documentWidth > width + 1 || metrics.bodyWidth > width + 1 ||
          (metrics.shellRight !== null && metrics.shellRight > width + 1)) {
        failures.push(`${width}x${height}: horizontal overflow ${JSON.stringify(metrics)}`);
      }
      if (metrics.shellWidth === null) failures.push(`${width}x${height}: .app-shell missing`);
      await page.close();
    }
  } finally {
    await browser.close();
  }
  assert.deepEqual(failures, [], failures.join("\n"));
  process.stdout.write(`Responsive smoke passed at ${viewports.length} viewport sizes.\n`);
})().catch(error => {
  process.stderr.write(String(error.stack || error) + "\n");
  process.exit(1);
});
