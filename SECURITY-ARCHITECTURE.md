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


## WhatsApp reference architecture — public technical findings (reviewed 2026-11-29)

This section separates publicly documented facts from the proposed PLUITS implementation. It is an architectural reference, not a claim that My PLUITS already has these protections.

### What is publicly known about WhatsApp

- **End-to-end encryption:** WhatsApp states that personal messages and calls use the Signal Protocol. Its public security material describes the Signal Protocol as the basis for E2EE. The Signal Double Ratchet derives fresh message keys and combines symmetric and Diffie-Hellman ratchets.
- **Multi-device:** Meta describes separate identity keys per device, pairwise encrypted sessions for each sender/recipient device, client-side fan-out, and Signal Sender Keys for group messages. Device linking, device lists and verification are part of the security boundary.
- **Key verification:** Meta has published its use of key transparency and the Auditable Key Directory to make public-key directory integrity auditable.
- **Transport:** Meta's interoperability engineering description says WhatsApp uses the Noise Protocol Framework for client-to-server transport protection, with a handshake before its optimized chat protocol.
- **Server language:** Public testimony included in a 2024 US court filing says WhatsApp's server-side messaging systems were written in Erlang and that Erlang continued to be used for messaging. This does not disclose every current internal service or prove that every WhatsApp backend component uses Erlang.
- **Client and media languages:** Public engineering materials show long-standing C++ media components and a large Rust media-consistency library rollout announced by Meta on 2026-01-27. Meta reports replacing about 160,000 lines of C++ with about 90,000 lines of Rust for that library and rolling it out across Android, iOS, Mac, Web, wearables and more. Android roles also publicly list Java/Kotlin. A complete authoritative inventory of all WhatsApp client languages is not public.

### Public references

- WhatsApp Security Advisories: https://www.whatsapp.com/security/advisories
- Meta, WhatsApp multi-device and encryption: https://engineering.fb.com/2021/07/14/security/whatsapp-multi-device/
- Meta, key transparency: https://engineering.fb.com/2023/04/13/security/whatsapp-key-transparency/
- Meta, Rust media safety rollout (2026-01-27): https://engineering.fb.com/2026/01/27/security/rust-at-scale-security-whatsapp/
- Meta, messaging interoperability and Noise transport: https://engineering.fb.com/2024/03/06/security/whatsapp-messenger-messaging-interoperability-eu/
- US FTC court filing, 2024-09-20, paragraphs 2464–2466 and cited testimony on Erlang: https://search.ftc.gov/system/files/ftc_gov/pdf/FTCReplytoMetaResponse-CounterstatementofMaterialFacts.pdf
- Signal Double Ratchet specification: https://signal.org/docs/specifications/doubleratchet/

### PLUITS implementation decision

- Retain **Go** for the backend as previously selected. Erlang is not a requirement for reproducing WhatsApp's security properties; it is one implementation choice for WhatsApp's server architecture.
- Keep E2EE on client devices. Go services should route and queue encrypted envelopes, manage device/pre-key directories and store only the metadata needed for delivery. The server must not possess personal-chat private keys.
- Evaluate a maintained, reviewed Signal-Protocol-compatible client library, including its license, platform coverage, release cadence, API stability and external-use support. Do not create a home-grown cryptographic protocol or assume a supported Go binding exists.
- Give every linked device its own identity/key lifecycle. Encrypt separately for recipient devices and design group-key distribution explicitly.
- Use TLS for all API/WebSocket connections. Noise can be evaluated as a transport layer later; it is separate from E2EE and not required to begin with secure HTTPS/WSS.
- Encrypt media on the sending device, upload ciphertext to object storage, and send the decryption material only inside the E2EE message. Validate file signatures, MIME, dimensions and size; isolate parsers and reject executable formats by default.
- Use Rust selectively for security-sensitive media parsing/validation where a maintained library and integration tests justify it. Do not rewrite the Go backend in Rust.
- For Business Message, explicitly define who is an endpoint and what service automation may read. If a PLUITS service needs plaintext for orders, search or automated replies, do not label that entire workflow E2EE without a design that keeps the service operator as an authorized endpoint.

### Security boundary — current prototype

The GitHub Pages frontend still has no Go backend, server-side account authentication, server authorization, durable message service or active E2EE. The local PIN screen is only a browser-side privacy deterrent. Do not use the prototype for sensitive conversations.
