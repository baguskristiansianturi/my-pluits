const test = require("node:test");
const assert = require("node:assert/strict");
const { webcrypto } = require("node:crypto");

global.crypto = webcrypto;
global.window = {};
const values = new Map();
global.localStorage = {
  getItem(key) { return values.has(key) ? values.get(key) : null; },
  setItem(key, value) { values.set(key, String(value)); },
  removeItem(key) { values.delete(key); }
};

require("../modules/security/device-lock.js");

test("device PIN is stored as a salted PBKDF2 hash, never plaintext", async () => {
  const credential = await window.MyPluitsSecurity.setDevicePin("4826");
  const stored = localStorage.getItem("my-pluits-device-lock-v2");
  assert.ok(stored);
  assert.equal(credential.algorithm, "PBKDF2-SHA256");
  assert.equal(credential.iterations, 310000);
  assert.notEqual(credential.hash, "4826");
  assert.equal(stored.includes('"4826"'), false);
  assert.equal(localStorage.getItem("my-pluits-profile-app-pin"), null);
});

test("device PIN rejects values that are not exactly four digits", async () => {
  await assert.rejects(window.MyPluitsSecurity.setDevicePin("123"));
  await assert.rejects(window.MyPluitsSecurity.setDevicePin("12a4"));
});
