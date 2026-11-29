const test = require("node:test");
const assert = require("node:assert/strict");

global.window = {};
require("../modules/legal/legal-center.js");

function createTarget() {
  let html = "";
  return {
    get html() { return html; },
    set innerHTML(value) { html = value; },
    querySelector() { return { addEventListener() {} }; },
    querySelectorAll() { return []; }
  };
}

test("legal center exposes all standard user-facing documents", () => {
  const target = createTarget();
  const back = () => {};
  for (const page of ["privacy", "terms", "community", "deletion", "help", "about"]) {
    window.MyPluitsLegal.render(target, page, back);
    assert.match(target.html, /PUSAT BANTUAN & INFORMASI/);
    assert.match(target.html, /Dokumen persiapan/);
    assert.match(target.html, /Belum berlaku sebagai dokumen final/);
  }
});

test("privacy, deletion, and help pages disclose prototype limitations", () => {
  const target = createTarget();
  window.MyPluitsLegal.render(target, "privacy", () => {});
  assert.match(target.html, /Pengendali Data Pribadi/);
  assert.match(target.html, /retensi/);
  window.MyPluitsLegal.render(target, "deletion", () => {});
  assert.match(target.html, /belum dapat dikirim dari prototipe/);
  assert.doesNotMatch(target.html, /Permintaan berhasil dikirim/);
  window.MyPluitsLegal.render(target, "help", () => {});
  assert.match(target.html, /bukan autentikasi server/);
});
