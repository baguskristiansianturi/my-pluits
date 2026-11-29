# My PLUITS — Security & Messaging Architecture

Status: architecture direction and initial Erlang service scaffold. This is not a claim that production authentication, message persistence or end-to-end encryption is active.

## Product and service boundaries

- **PLUITS Core (Go):** canonical account identity, authentication, device/session registry, global API, Wallet, Social and Marketplace.
- **My PLUITS Messaging (Erlang/OTP):** realtime connection lifecycle, presence, message routing, group fan-out and delivery receipts.
- **Media Security (Rust):** validation and parsing of untrusted image/video/document formats.
- **PostgreSQL:** durable data with service-owned schemas and migrations. Wallet ledger ownership remains exclusively in the Wallet service.
- **Personal and Business messaging:** separate authorization, retention, visibility and policy boundaries. Business workflows must not be represented as personal E2EE if service-side processing requires plaintext.

## Current prototype security status

- GitHub Pages frontend has no production account authentication, backend authorization, persistent message store, media storage, push service or E2EE.
- The local PIN is only a same-browser privacy screen. It is not account authentication, device identity or encryption.
- PIN is stored as a salted PBKDF2-SHA256 verifier (310,000 iterations) after this frontend update; legacy plaintext PIN is migrated and removed. This reduces plaintext exposure but cannot make browser local storage tamper-proof.
- PIN recovery via SMS/email remains disabled until a real authenticated account and verification service exist. The interface explicitly says so.
- Do not use the prototype for sensitive conversations or real financial activity.

## Go and Erlang integration

- Go owns account identity and issues short-lived opaque access tokens for authenticated users/devices.
- Erlang forwards the opaque Go access token to `GET /v1/identity/me` over verified HTTPS before accepting a WebSocket session. Go remains authoritative for token hashing, expiry and immediate revocation; Erlang does not create a second account/session system.
- Use TLS for HTTP/WebSocket transport. Enforce origin allowlists for browser clients, rate limits, token rotation/revocation strategy and per-conversation authorization.
- Service-to-service events use versioned contracts and authenticated transport. Never trust a client-supplied user ID.
- Erlang must not own Wallet balances or perform ledger mutations. Wallet operations go through the Go Wallet service with idempotency keys and double-entry ledger semantics.
- The initial Erlang scaffold exposes health and a WebSocket handshake/ping authenticated by Go session introspection. It deliberately does not route chat messages until Go contact and conversation authorization are integrated.

## Personal-message cryptography

- Select a maintained, independently reviewed Signal-Protocol-compatible client implementation; do not invent cryptography. Evaluate licensing, support status, API stability, platform compatibility and independent review before adoption.
- Private keys stay on user devices in OS-protected storage. Server relays ciphertext and public pre-key material only.
- Each device needs its own identity and session lifecycle; group encryption, multi-device sync, key verification and encrypted backup require explicit design and testing.
- Business Messaging has a separately documented data visibility model.

## Device and account security

- Local app lock is separate from account authentication.
- Production account auth belongs in Go: salted Argon2id password verifier or passkeys, rate limiting, secure session cookies/tokens, CSRF protections where applicable, device revocation and recovery safeguards.
- Never store plaintext passwords, private encryption keys, session tokens or recovery secrets in localStorage.
- Browser local PIN storage is a deterrent, not a secure vault. Web Crypto requires a secure context (HTTPS).

## Media and abuse protection

- Validate actual file signatures, MIME type, size and dimensions; isolate parsers, generate safe thumbnails and reject executable formats by default.
- Use scoped short-lived upload/download URLs, encrypted media blobs, rate limits, block/report enforcement and spam/account-takeover detection.
- Do not expose phone numbers by default; username remains the public messaging address.

## Deployment and cost boundary

- Erlang/OTP and Rust are open-source; there is no per-seat or per-message language license fee.
- Compute, storage, database, backups, bandwidth, monitoring, domain and operational support may cost money.
- Free Render web services sleep after 15 minutes without inbound HTTP/WebSocket traffic and can take about one minute to wake; free Postgres expires after 30 days. Suitable for experiments, not production.
- Fly.io's November 2026 Free plan includes $5 monthly usage credit, up to three Machines and three Sprites, but requires a credit card. Usage beyond the credit continues on Pay As You Go; set a spend limit and monitor usage.
- A small always-on test machine can be budgeted from roughly $2.19/month for shared-cpu-1x 256 MB, plus storage and Asia-Pacific egress. That is a price floor, not a production sizing recommendation. A separate durable managed database and backups add cost.

## Phased delivery

1. Device-local lock and honest prototype boundary.
2. Go identity/session introspection and PostgreSQL-backed account/device authorization.
3. Erlang WebSocket gateway with authenticated sessions, connection supervision and presence.
4. Message authorization, persistence, receipts and offline encrypted-envelope queue.
5. Client-side Signal Protocol integration and multi-device/group lifecycle.
6. Rust media pipeline, encrypted object storage, push notifications, backup, observability, load testing and external security review.

