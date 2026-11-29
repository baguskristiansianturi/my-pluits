const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const app = fs.readFileSync("app.js", "utf8");
const styles = fs.readFileSync("styles.css", "utf8");

test("contact profile uses a prominent full-size photo and structured details", () => {
  assert.match(app, /contact-profile-avatar/);
  assert.match(app, /Informasi profil/);
  assert.match(app, /Media, tautan, dan dokumen/);
  assert.match(app, /Terakhir online/);
});

test("own profile can edit display name and photo but not username in profile settings", () => {
  assert.match(app, /profile-photo-input/);
  assert.match(app, /profile-name-input/);
  assert.match(app, /Username hanya dapat dikelola melalui Pusat Akun PLUITS/);
  assert.match(app, /Pusat Akun PLUITS/);
});

test("contact profile and editor have mobile-responsive styling", () => {
  assert.match(styles, /\.contact-profile-avatar/);
  assert.match(styles, /@media\(max-width:640px\)/);
  assert.match(styles, /\.profile-edit-preview/);
});
