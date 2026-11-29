# My PLUITS

A standalone PLUITS messaging application with two communication spaces:

- **Personal Message** for user-to-user conversations, contacts, contact requests, and personal calls.
- **Business Message** for customer conversations originating from PLUITS-registered stores and services.

## Product boundaries

- One PLUITS identity across the main PLUITS app and My PLUITS.
- Business Message is available only to accounts with eligible PLUITS services.
- Business chat and optional business calls do not use personal communication tariffs or Koin charges.
- Business conversations retain store, product, order, and service context.
- Service integration, staff permissions, and automated replies are presented in the frontend; server authorization and live data connections are not yet active.
- Personal and business conversations have separate permissions and contexts.

## Deployment

GitHub Actions publishes the static frontend to GitHub Pages on pushes to `main`.

## Account settings and legal readiness

The profile settings now include an in-app Help and Information center with draft versions of the Privacy Policy, Terms of Service, Community Guidelines, account deletion guidance, and app information. These are preparation drafts, not final legal notices. They must be completed against the actual data flows and verified operator identity before public release.

- Standard settings inventory: `docs/settings-inventory.md`
- Legal documents and release checklist: `docs/legal/`

The prototype still uses local-only settings and device lock behavior in several places. Account-wide security, privacy enforcement, data export/deletion, and support workflows require the authenticated backend before they can be represented as live features.
