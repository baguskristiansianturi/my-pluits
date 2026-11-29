# My PLUITS — Architecture & Responsibility Map

Status: staged modularization and backend foundation. This document describes implemented boundaries versus planned production services.

## Technology ownership

- **PLUITS Core (Go):** account identity, authentication, device/session registry, global API, Wallet, Social and Marketplace domain services.
- **My PLUITS Messaging (Erlang/OTP):** realtime connection lifecycle, messaging orchestration, delivery receipts, presence and group fan-out.
- **Media Security (Rust):** untrusted image/video/document parsing, validation and safe thumbnail pipeline.
- **PostgreSQL:** durable account and business records; messaging data ownership and database boundaries are defined by service contracts.
- **Signal Protocol:** client-side end-to-end encryption for eligible personal conversations after supported library selection and independent review.
- **Frontend:** current lightweight HTML/CSS/JavaScript prototype; TypeScript may be adopted incrementally, not as a prerequisite.

## Current baseline and safety boundary

- Production branch: `main`.
- Frontend is a GitHub Pages prototype; no production account backend, durable messaging store, media storage, push service or E2EE is active yet.
- The device PIN is a local privacy screen only. It is not account authentication and does not protect messages on another device.
- Free hosting can be used for build and integration tests. A free instance that sleeps is not an always-on production messaging service.

## Architecture rule

Every module declares what it owns, may read/change, the services it calls, the events it publishes/subscribes to, and the visual tokens it inherits. Cross-module work passes through explicit interfaces, never private DOM or state.

## Shared frontend foundation

- One canonical source for brand, typography, color, spacing, radius, elevation and focus tokens.
- Shared buttons, icons, avatars, badges, inputs, menus, dialogs, toasts and responsive shell.
- Shared identity, contact relationship, device/session and message-envelope contracts.
- Local prototype adapter and future API/realtime adapters.
- UI modules never implement cryptography.

## Feature ownership

| Module | Owns | Must not own |
|---|---|---|
| Personal Messaging | Personal one-to-one/group rules and inbox lifecycle | Global identity, business order state |
| Business Messaging | PLUITS-registered service conversations, staff permissions, order context | Personal contact policy, global design tokens |
| Conversation UI | Message list, composer, reply/forward presentation | Personal/business authorization |
| Media & Attachments | File selection, validation contract, preview and upload adapter | Chat ownership or service permissions |
| Contacts | Requests, categories, block/disconnect workflows | Conversation rendering and persistence |
| Story | Creation, audience, viewer and expiry | Chat history |
| Calls | Call entry points, call state, history and device permissions | Chat list state |
| Profile & Settings | Profile, privacy, local lock and device controls | Business order rules |
| Integrations | Connecting eligible PLUITS services | Personal contact ownership |

## Backend service boundaries

```text
PLUITS Core (Go)
  ├── Identity / Authentication / Device sessions
  ├── Wallet and ledger (separate financial service boundary)
  ├── Social
  └── Marketplace
          │ Go opaque access-token introspection + versioned API/events
          ▼
My PLUITS Messaging (Erlang/OTP)
  ├── WebSocket gateway
  ├── Presence and connection registry
  ├── Personal messaging domain
  ├── Business messaging domain (separate policy)
  └── Delivery / receipt orchestration

Rust Media Security ── scoped media pipeline ── encrypted object storage
PostgreSQL ── service-owned schemas, migrations and backup policies
Signal Protocol ── client devices only; server relays ciphertext
```

The Erlang service must introspect short-lived opaque Go access tokens over verified HTTPS and must not invent identity or wallet balances. Personal and Business authorization policies remain separate. No service may update Wallet balances directly except the Wallet service.

## Current code boundaries

The existing app was originally concentrated in `app.js` and `styles.css`. The device-lock logic is now extracted to `modules/security/device-lock.js`; the app shell still coordinates rendering. Do not mass-move selectors or functions without tracing their dependencies.

## CSS no-regression rules

1. `styles.css` remains the canonical visual baseline.
2. `responsive.css` owns viewport behavior only.
3. Feature CSS must be namespaced beneath module roots.
4. Shared component appearance has one canonical owner.
5. Custom chat backgrounds may change the conversation canvas only; they must not change bubble geometry, attachment dimensions, composer placement or contrast.

## Target frontend structure

```text
modules/
  security/device-lock.js
  personal-messaging/
  business-messaging/
  contacts/
  story/
  calls/
  profile-settings/
  integrations/
shared/
  design-system/
  identity/
  messaging-contracts/
  media/
adapters/
  local-prototype/
  api/
  realtime/
styles/
  tokens.css
  shared-components.css
  app-shell.css
  responsive.css
  modules/
    personal-messaging.css
    business-messaging.css
    story.css
    calls.css
    profile-settings.css
messaging_backend/
  src/
  test/
  Dockerfile
```

## Migration sequence

1. Freeze baseline and preserve rollback point.
2. Extract security/device-lock code with no visual redesign.
3. Trace state and DOM dependencies before each feature extraction.
4. Establish shared design tokens and component contracts.
5. Extract one low-coupling feature at a time and verify mobile/desktop.
6. Build Erlang service independently; keep unauthenticated messaging disabled.
7. Connect Go identity-token introspection and contact/conversation authorization before enabling message routing.
8. Add persistence, media storage, client E2EE and production operations only after security review.

## Responsive verification matrix

320×568, 360×640, 390×844, 430×932, 768×1024, 900×1200, 1024×768 and 1280×800. Verify inbox, chat, composer, attachments, contacts, settings, profile, story viewer, calls, dialogs, keyboard and safe areas.
