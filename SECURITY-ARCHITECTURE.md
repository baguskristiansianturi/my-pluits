# My PLUITS — Security & Messaging Architecture

Status: architecture direction for the Go + PostgreSQL backend. This document is a plan, not a claim that server-side security or end-to-end encryption is already active.

## Product boundary
- Personal conversations: end-to-end encrypted by default once the cryptographic client implementation is integrated and independently reviewed.
- PLUITS Business conversations: separate service identity, access policy, retention and disclosure rules. Do not silently promise personal-chat E2EE for business workflows that require service-side order processing. Define the exact data visible to the service before launch.
- Profile identity, messaging, and wallet ledgers remain separate modules with narrow APIs.

## Client and frontend
- Current My PLUITS prototype: HTML, CSS and browser JavaScript. Keep it lightweight while validating mobile UX; avoid a framework migration that adds weight without a measured benefit.
- Production web client direction: TypeScript with a small, componentized UI layer; keep the transport and cryptography adapters isolated from presentation.
- Native clients, if/when built: Kotlin on Android and Swift on iOS, using the same protocol and wire-format test vectors.
- Use HTTPS, a strict Content Security Policy, dependency pinning, output encoding, safe attachment previews, and no secrets embedded in frontend code.

## Backend foundation
- Go for API, authentication, realtime gateway and messaging services.
- PostgreSQL for accounts, device registry, contacts, groups, service permissions, message envelopes/receipts and audit metadata. Store ciphertext, not personal-chat plaintext.
- WebSocket over TLS for realtime delivery; push notifications should contain no message plaintext.
- Redis/Valkey may later be used for ephemeral presence, rate-limit counters and connection routing, not as the source of truth.
- Object storage for encrypted media blobs; short-lived, scoped upload/download URLs and strict size/type limits.
- Offline delivery queue stores encrypted envelopes only and expires/deletes them after acknowledged delivery according to a documented retention policy.

## Personal-message cryptography
- Use a maintained, independently reviewed Signal-Protocol-compatible implementation on clients; do not invent a home-grown encryption algorithm. The upstream Signal `libsignal` repository currently exposes Java, Swift and TypeScript APIs over Rust, but explicitly says use outside Signal is unsupported; evaluate licensing, maintenance, API stability and an independent security review before any PLUITS adoption. Do not assume there is an official Go binding.
- Signal's published specifications describe asynchronous session setup and the Double Ratchet. Use the current supported protocol suite and its post-quantum transition only after checking the maintained implementation's compatibility and migration guidance.
- Each device has its own identity and signed/pre-keys. Encrypt separately for each recipient device; group encryption needs a reviewed group-key design.
- Private keys remain on devices in OS-protected storage where available. The server distributes public pre-key material and relays ciphertext; it must not receive private keys.
- Add safety-number/QR verification and key-change notifications. Plan key transparency only after the basic device/key lifecycle is correct.
- Encrypted backups require a separate user-controlled recovery key; never silently upload plaintext chat history.

## Account and device access
- Production account password: minimum policy should be materially stronger than four characters; store only a salted Argon2id verifier on the server, with per-account and per-IP throttling, breached-password checks, recovery protections and session revocation.
- Support a second factor / passkey and trusted-device management. Use short-lived access tokens, rotating refresh tokens, secure HttpOnly cookies for web sessions, CSRF protection where cookie auth is used, and device/session revocation.
- A local app lock is an extra privacy screen, not account authentication and not a replacement for server authorization.
- Never store plaintext passwords, encryption private keys, session tokens or recovery secrets in localStorage.

## Media and abuse protection
- Validate actual file signatures, MIME type, size and dimensions; generate safe thumbnails; isolate parsers and reject executable packages by default.
- Apply rate limits, contact-request controls, block/report enforcement, spam and account-takeover detection.
- Do not expose phone numbers by default. Username is the public messaging address.

## Delivery phases
1. Device-local lock and honest prototype boundary.
2. Go authentication + device/session registry + PostgreSQL schema and migrations.
3. WebSocket delivery, acknowledgements, offline ciphertext queue and push integration.
4. Client-side Signal Protocol integration, key lifecycle, multi-device and group sessions.
5. Encrypted media and backup, key verification/transparency, external security review and penetration testing.

## Important current limitation
The current GitHub Pages prototype has no Go backend, account authentication, server authorization, persistent server message store, or end-to-end encryption. Its local app lock only discourages casual access on the same browser profile. Do not use real sensitive conversations until the production security layers are implemented and reviewed.
