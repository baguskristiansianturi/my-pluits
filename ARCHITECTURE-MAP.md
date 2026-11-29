# My PLUITS — Architecture & Responsibility Map

Status: phase 1 audit and boundary definition. This document records the current dependency map before any physical module extraction. It is not a claim that the modules are already isolated.

## Current baseline

- Repository: `baguskristiansianturi/my-pluits`
- Production branch: `main`
- Frontend: static HTML, CSS and browser JavaScript.
- Main files at the audit baseline: `index.html` (~13 KB), `app.js` (~79 KB), `styles.css` (~86 KB).
- The current JavaScript has one shared state object with 18 top-level keys and about 58 named functions.
- The stylesheet has about 1,022 rule blocks, 29 media-query blocks and many repeated selectors. Several later overrides restyle the same chat/list/workspace components.
- The GitHub Pages prototype is not a production messaging backend. The separate security architecture document describes the intended Go/PostgreSQL and encryption direction.

## Architecture rule

Separate responsibilities before separating files. Every module must declare:
1. What it owns.
2. What it may read.
3. What it may change.
4. Which shared components and domain services it may call.
5. Which events it publishes and subscribes to.
6. Which visual tokens it inherits and which module-specific styles it owns.

A module must not reach into another module's private DOM, state or CSS. Cross-module work must pass through an explicit interface or shared service.

## Shared foundation — one canonical source

### Shared visual system
- Brand mark, typography, color tokens, spacing, radius, elevation and focus states.
- Responsive viewport shell, safe-area handling, mobile navigation and desktop navigation.
- Shared buttons, icon buttons, avatars, badges, chips, cards, inputs, menus, dialogs and toasts.
- Shared light/dark or custom conversation background tokens; background choices must not change message geometry or contrast rules.

### Shared identity and domain primitives
- PLUITS account identity and username.
- Contact relationship, contact request, block/disconnect state and shared privacy rules.
- Device/session identity and authorization boundary.
- Message envelope, timestamp, delivery/read state, attachment metadata and notification event contracts.
- Shared media safety/preview contract.

### Shared technical services
- App shell/router and view lifecycle.
- Typed state/store boundaries and event dispatcher.
- Local prototype adapter (temporary) and future API/realtime adapters.
- Security/crypto adapter boundary. UI modules must never implement cryptography.
- Responsive tokens and accessibility utilities.

Shared foundation components are owned once. Personal and Business may configure them, but must not fork their visual implementation.

## Feature ownership map

| Module | Owns | Must not own |
|---|---|---|
| Personal Messaging | Personal one-to-one and group conversation rules, personal inbox filters, personal chat lifecycle | Global identity, shared avatar/button styles, business order state |
| Business Messaging | PLUITS-registered service conversations, staff/service permissions, product/order context, business notification/call policy | Personal contact identity, shared composer primitives, global design tokens |
| Conversation UI | Message list rendering, composer layout, message action rail, reply/forward/selection presentation | Personal/business authorization rules |
| Media & Attachments | Photo/video/file/voice-note selection, validation contract, preview and upload adapter | Chat ownership, business service permissions |
| Contacts | Contact list, requests, categories, block and disconnect workflows | Conversation rendering and message persistence |
| Story | Story creation, audience, viewer, expiry and story-specific interactions | Chat message history and chat composer |
| Calls | Call entry points, call state, call history, device/call permissions | Chat list state and story state |
| Profile & Settings | Profile, privacy, security, device controls, notification and appearance preferences | Business order rules and message transport |
| Integrations | Connecting eligible PLUITS services and managing their permissions | Personal chat/contact ownership |

## Current JavaScript dependency observations

The current `state` object mixes:
- navigation: `space`, `view`, `active`;
- inbox interaction: `filter`, `search`, `selectedMessages`, `replyingTo`;
- identity/contact data: `contacts`, `requests`;
- conversation data: `chats`;
- business/service data: `businesses`, `business`, `serviceSettings`, `products`;
- profile/preferences: `settings`;
- presentation/temporary state: `preview`, `autoReply`, `video`.

Functions are currently interleaved in one file. The next audit pass must trace each function's state reads/writes and DOM selectors before extraction. In particular, `render()`, `renderChat()`, `setSpace()`, `goView()`, `openChat()` and `saveLocalState()` are coordination points and must remain explicit orchestration boundaries rather than being copied into each module.

## CSS ownership and no-regression rules

1. `styles.css` remains the visual baseline during the audit. Do not mass-move or rename selectors yet.
2. `responsive.css` owns viewport behavior only: breakpoints, safe areas, overflow, flex/grid sizing and mobile/desktop shell transitions.
3. Shared component appearance stays canonical. Feature modules may add only namespaced rules (for example `.personal-...`, `.business-...`, `.story-...`) and must not redefine global tokens.
4. No broad selectors such as `button`, `.panel-card` or `.message-bubble` inside a feature module unless the selector is scoped under that module's root.
5. A custom chat background may change the conversation canvas only; it must not change bubble sizing, attachment dimensions, composer placement or text contrast.

## Physical target structure — after dependency tracing

```text
src/
  app/
    app-shell
    router
    shared-store
    event-bus
  shared/
    design-tokens
    components/
    identity/
    contacts/
    messaging-core/
    media/
    security/
    responsive/
  modules/
    personal-messaging/
    business-messaging/
    story/
    calls/
    profile-settings/
    integrations/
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
```

This is the target responsibility layout, not an instruction to perform a risky one-shot migration. Keep the existing static build deployable while each boundary is moved and verified.

## Migration sequence

1. Freeze the current working baseline and record the live build.
2. Complete a selector/function dependency inventory and map every state read/write.
3. Establish shared design tokens and shared component contracts without changing their appearance.
4. Stabilize responsive shell and mobile viewport behavior.
5. Extract one low-coupling feature at a time behind a stable interface.
6. Compare desktop, tablet and mobile screens before and after each extraction.
7. Remove legacy rules only after confirming there are no remaining consumers.
8. Keep each stage independently deployable and reversible.

## Responsive verification matrix

- 320 × 568: narrow Android phone.
- 360 × 640: compact Android phone.
- 390 × 844: common modern phone.
- 430 × 932: large phone.
- 768 × 1024: small tablet portrait.
- 900 × 1200: tablet boundary.
- 1024 × 768 and 1280 × 800: desktop.

Verify inbox, open conversation, composer/attachment menu, contacts, settings, profile, story viewer, calls, dialogs, keyboard visibility and safe-area spacing. Confirm no horizontal page scroll, clipped controls, hidden composer or navigation overlap.
