"use strict";
const test = require("node:test");
const assert = require("node:assert/strict");
const { safeMediaURL } = require("../modules/security/safe-media.js");

test("allows HTTPS and same-origin secure blob media", () => {
  assert.equal(safeMediaURL("https://images.unsplash.com/a.jpg", "image"), "https://images.unsplash.com/a.jpg");
  assert.equal(safeMediaURL("https://attacker.example/a.jpg", "image"), "");
  assert.equal(safeMediaURL("https://user@images.unsplash.com/a.jpg", "image"), "");
  assert.equal(safeMediaURL("blob:https://app.example.test/abc", "video"), "blob:https://app.example.test/abc");
});

test("allows only supported raster image data URLs", () => {
  const valid = "data:image/png;base64,AAAA";
  assert.equal(safeMediaURL(valid, "image"), valid);
  assert.equal(safeMediaURL("data:image/svg+xml;base64,PHN2Zy8+", "image"), "");
});

test("rejects script schemes, protocol-relative and attribute injection", () => {
  for (const value of ["javascript:alert(1)", "//evil.test/a", "https://x.test/\" onerror=alert(1)", "data:text/html;base64,AAAA"]) {
    assert.equal(safeMediaURL(value, "image"), "");
  }
});

test("file data URLs are restricted to inert document formats", () => {
  assert.equal(safeMediaURL("data:application/pdf;base64,AAAA", "file"), "data:application/pdf;base64,AAAA");
  assert.equal(safeMediaURL("data:text/html;base64,AAAA", "file"), "");
});

test("rejects unknown media kinds and oversized URLs", () => {
  assert.equal(safeMediaURL("https://cdn.example.test/a.jpg", "unknown"), "");
  assert.equal(safeMediaURL("https://cdn.example.test/" + "a".repeat(36_000_001), "image"), "");
});
