# My PLUITS — Security and Mobile Preparation

Updated: 29 November 2026

## Current status

My PLUITS remains a browser prototype for UX validation. It is not yet a signed Android/iOS application and must not be presented as store-ready.

### Security controls now in the frontend

- Content Security Policy meta policy and no-referrer policy in `index.html`.
- Strict media URL allowlist in `modules/security/safe-media.js`; remote sources are limited to the current trusted asset hosts, and script schemes / arbitrary remote hosts / unsafe data URLs are rejected.
- Chat attachment and avatar URL attributes are escaped before HTML insertion.
- Local media previews use object URLs instead of base64 data strings; previews are bounded to 25 MiB in the prototype and revoked on page exit.
- JPEG, PNG, WebP, GIF, MP4 and WebM are the only inline preview formats. Unsupported files remain non-inline file attachments in the local prototype.
- Regression tests in `tests/safe-media.test.cjs` run in the security workflow.

### CI evidence

- Full-history Gitleaks scan: passed.
- Trivy filesystem / configuration scan: passed.
- JavaScript CodeQL: passed.
- Media URL regression tests: passed.
- Playwright responsive smoke test: passed at 11 viewport sizes from 320 px to 1280 px.
- Erlang integration compile/EUnit, Docker image build and HTTP/WebSocket smoke tests: passed.
- Latest UI runtime commit `9b639ead89414eace05bbe0f3309f87ed4bf4f32` was deployed successfully to GitHub Pages. The subsequent `48a97de2602bda71536431fe92dbdb2145b9e907` commit adds test/CI coverage, not a UI runtime change.

Live prototype: https://baguskristiansianturi.github.io/my-pluits/

## Important production blockers

- Local PIN `1234` and its reset path are demo-only. They are not account authentication and must be excluded from production.
- Demo conversations, sample contacts, and simulated call/story records remain in the prototype.
- The Go Core has not been deployed to a production host; no real account or message persistence is available to this client.
- No Android Gradle project, iOS Xcode project, application IDs, signing assets, native secure-storage integration, push registration, verified App Links / Universal Links, or store listing exists yet.
- Media upload remains local-only in this prototype. The 25 MiB cap is a safety/performance ceiling, not WhatsApp-equivalent server support.

## Store readiness source of truth

See the PLUITS Core repository document:
`PLUITS-MASTER-MODEL-APP/04-SHARED-PLATFORM-SERVICES/MOBILE-APP-READINESS-2026-11-29.md`

Do not create a thin WebView wrapper and submit it. Build native lifecycle, secure storage, media pickers, push, deep links, account deletion, UGC reporting/blocking, and app-specific functionality before submission.
