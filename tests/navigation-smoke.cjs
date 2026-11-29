"use strict";
const assert = require("node:assert/strict");
const { chromium } = require("playwright");

(async () => {
  const browser = await chromium.launch({ headless: true });
  const failures = [];
  try {
    for (const viewport of [{ width: 390, height: 844 }, { width: 1280, height: 900 }]) {
      const page = await browser.newPage({ viewport });
      page.on("pageerror", error => failures.push(`${viewport.width}px JavaScript: ${error.message}`));
      await page.goto("http://127.0.0.1:4173/", { waitUntil: "networkidle" });

      // Fresh browser: provision the documented local test PIN, then confirm it.
      const pin = page.locator("#app-lock-password");
      await pin.fill("1234");
      await page.waitForFunction(() => document.querySelector("#app-lock-error")?.textContent.includes("Ulangi PIN"));
      await pin.fill("1234");
      await page.waitForFunction(() => !document.querySelector("#app-lock-screen"), { timeout: 8000 });

      const listSelector = viewport.width <= 760 ? "#home-conversation-list .conversation-item" : "#conversation-list .conversation-item";
      const chats = page.locator(listSelector);
      await page.waitForFunction((selector) => document.querySelectorAll(selector).length >= 10, listSelector);
      assert.equal(await chats.count(), 10, "Demo personal/group conversations must be present");
      await chats.first().click();
      await page.waitForFunction(() => document.querySelector("#chat-view") && !document.querySelector("#chat-view").classList.contains("hidden"));
      assert.match(await page.locator("#message-stream").innerText(), /Hai! Kamu ada waktu besok pagi/);

      const openWorkspace = async (selector, expectedHeading) => {
        await page.locator(selector).click();
        await page.waitForFunction((heading) => {
          const root = document.querySelector("#workspace-view");
          return root && !root.classList.contains("hidden") && root.querySelector("h1")?.textContent.trim() === heading;
        }, expectedHeading, { timeout: 5000 });
        const visible = await page.locator("#workspace-view").innerText();
        assert.ok(visible.trim().length > 30, `${expectedHeading} panel must not be blank`);
      };

      if (viewport.width <= 760) {
        await openWorkspace('[data-mobile="story"]', "Story");
        await openWorkspace('[data-mobile="calls"]', "Panggilan");
        await openWorkspace('[data-mobile="profile"]', "Profil & pengaturan");
      } else {
        await openWorkspace('[data-view="contacts"]', "Kontak");
        await openWorkspace('[data-view="settings"]', "Profil & pengaturan");
      }

      if (failures.length) throw new Error(failures.join("\n"));
      await page.close();
    }
  } finally {
    await browser.close();
  }
  process.stdout.write("Navigation smoke passed: demo inbox, chat, contacts, Story, calls and profile panels.\n");
})().catch(error => {
  process.stderr.write(String(error.stack || error) + "\n");
  process.exit(1);
});
