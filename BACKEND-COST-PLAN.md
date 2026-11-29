# My PLUITS Messaging — Hosting & Operating Cost Plan

Reviewed: 2026-11-29. Prices are public list prices and can change. USD estimates exclude tax, currency conversion, payment-card fees and any negotiated discounts.

## 1. What costs money?

Erlang/OTP, Cowboy, rebar3, Rust and PostgreSQL are open-source software. There is no language license fee per user or per message.

The recurring costs come from:
- compute for the Erlang service and Go Core;
- persistent database, storage and backups;
- encrypted media object storage and bandwidth;
- monitoring/log retention;
- domain and TLS (TLS certificates may be included by the host);
- SMS/email verification and push delivery where applicable;
- engineering, security review and incident response.

## 2. Zero-cost development

| Item | Expected monthly cost | Limit |
|---|---:|---|
| Local source/build work | $0 | Uses development tools |
| GitHub Actions for this public repository | $0 for standard public-repo runners | CI minutes and platform limits still apply |
| GitHub Pages frontend | $0 | Static frontend only; no backend process |
| Erlang source and dependencies | $0 license fee | Compute still required to run it |

This is the correct starting point while there is no budget. CI can compile, test and package the Erlang release without renting a server.

## 3. Free hosting for integration experiments

### Render Free Web Service

- $0/month.
- 750 free instance-hours per workspace each calendar month.
- Free web service sleeps after 15 minutes without inbound HTTP traffic or inbound WebSocket messages.
- It takes about one minute to wake on a new request/connection.
- A live WebSocket receiving periodic inbound messages can keep the service awake, but idle periods can still cause a cold start.
- Free web services have no persistent disk; free Postgres expires after 30 days and has no backups.

Use this only for temporary integration tests, not production messaging or durable user data.

Official references:
- https://render.com/docs/free
- https://render.com/changelog/free-web-services-now-remain-active-while-receiving-websocket-messages

### Fly.io Free plan (announced 2026-11-23)

- $0 plan includes $5 of usage credit each month.
- Up to 3 Machines and 3 Sprites.
- Requires a credit card.
- At $5 usage, the service moves to Pay As You Go and keeps running; this means usage beyond the credit can be billed. It is not a hard stop.
- A small shared-cpu-1x 256 MB Machine is listed at about $2.19/month when running continuously; 512 MB is about $4.39/month.
- Volume storage is listed at $0.15/GB-month; Asia-Pacific egress is listed at $0.04/GB.

Illustrative one-Machine examples (not production capacity promises):
- 256 MB + 1 GB volume + 10 GB APAC egress: about $2.74/month before other charges.
- 512 MB + 1 GB volume + 10 GB APAC egress: about $4.94/month before other charges.

The second example nearly uses the entire $5 credit. Any extra traffic, storage, snapshots or other services can exceed it. Set spending alerts/limits and review the billing behavior before enabling a payment method.

Official references:
- https://fly.io/changelog/introducing-the-free-plan/
- https://fly.io/pricing/

## 4. What should we budget later?

These are planning envelopes, not provider quotes or capacity guarantees.

| Stage | Planning envelope | What it can cover |
|---|---:|---|
| Code and CI only | $0/month | Build, unit tests, release artifact |
| Temporary backend demo | $0–$5/month | One small Erlang process, limited test traffic; may sleep or exceed credit |
| Early real-user pilot | roughly $15–$50+/month | Always-on compute plus a durable database, backups and modest storage/traffic |
| Growing service | $50–$200+/month | More memory/compute, database capacity, monitoring and media traffic |
| Larger production | Quote after load tests | Redundancy, multiple nodes, HA database, backups, object storage, egress and on-call operations |

The early-pilot envelope must be recalculated after choosing the Go Core host and durable PostgreSQL provider. Do not assume the smallest 256 MB Machine can safely handle many concurrent connections, media processing or a production database.

## 5. Non-negotiable cost controls

1. Do not create a paid resource without explicit approval.
2. Prefer free CI and local integration tests first.
3. Do not use an expiring/no-backup free database for real user messages.
4. Keep media out of the Erlang node's local filesystem; use object storage later.
5. Set spend alerts and hard limits where the provider supports them.
6. Track compute, database, storage, bandwidth and SMS separately.
7. Run load tests before promising a concurrent-user capacity.

## 6. Current My PLUITS status

- Erlang/OTP application compiles and its release builds in CI.
- Health endpoint and an authenticated WebSocket handshake/ping scaffold exist.
- Conversation authorization and message routing are intentionally disabled until the Go identity/contact/conversation adapter exists.
- No hosting service or paid resource has been created by this work.
- No user message is being stored by this Erlang service yet.

The next deployable milestone is a free/low-cost integration environment with Go-issued short-lived tokens, a durable data plan and end-to-end WebSocket authorization. Only then should we enable message routing.

## Integration note — existing PLUITS Go Core

The main repository `baguskristiansianturi/pluits` already contains a Go identity API with opaque access tokens (random bearer tokens; only SHA-256 hashes are persisted) and `GET /v1/identity/me`. The Erlang gateway is designed to introspect those existing tokens over HTTPS rather than introduce a second JWT/session authority. The Go backend README currently says no production host/domain has been provisioned, so the Erlang identity adapter cannot be enabled until that Go API is deployed and reachable.
