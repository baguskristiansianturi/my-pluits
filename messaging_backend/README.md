# My PLUITS Messaging Backend (Erlang/OTP)

This is the first independently buildable Erlang/OTP service boundary for My PLUITS.

## Current capabilities

- OTP application and supervised Cowboy HTTP listener.
- `GET /health` readiness response.
- `/ws` WebSocket handshake with origin allowlist.
- First WebSocket frame carries the existing PLUITS Go opaque access token. Erlang validates it by calling `GET /v1/identity/me` over verified HTTPS; Go remains the source of truth for session expiry and revocation.
- Authenticated `ping` / `pong` for connection testing.
- Strict, version-stable `send_message` envelope validation (UUID conversation/client IDs, Base64URL payload and bounded payload size); sender identity is never accepted from the client.
- Invalid envelopes are rejected with explicit protocol error codes. Structurally valid messages are still rejected as `delivery_not_configured` until trusted conversation authorization and durable storage are connected.

## Deliberate limitations

- Chat message routing is disabled. The Go Core identity/contact/conversation authorization adapter is not connected yet.
- Message ciphertext persistence and durable recipient outbox insertion are implemented in Go. No media storage or end-to-end cryptographic key exchange (E2EE) is implemented; clients must not claim E2EE until a reviewed protocol is integrated.
- Never expose this as a production chat service until authorization, persistence, rate limits, monitoring, TLS, backups and security review are complete.
- The Go API URL must use HTTPS. The opaque bearer token is sent only in the Authorization header to Go; never log it or put it in a URL.
- Configure `PLUITS_CORE_API_URL` (HTTPS URL of the deployed Go Core API) and comma-separated `PLUITS_ALLOWED_ORIGINS`. The Go API must be deployed and `/v1/identity/me` must be reachable from the Erlang host.

## Local build

Requires Erlang/OTP 27+ and rebar3:

```sh
rebar3 compile
rebar3 eunit
rebar3 release
```

Run the release:

```sh
_build/default/rel/my_pluits_messaging/bin/my_pluits_messaging foreground
```

The service listens on `0.0.0.0:PORT` (uses the host-provided `PORT`, default 8080).

## Docker

Build from the repository root:

```sh
docker build -f messaging_backend/Dockerfile -t my-pluits-messaging messaging_backend
docker run --rm -p 8080:8080 my-pluits-messaging
```

Without `PLUITS_CORE_API_URL`, health reports the identity adapter as unconfigured and WebSocket authentication fails closed. Access tokens are never logged or stored by Erlang.


## Hosting and costs

See [BACKEND-COST-PLAN.md](../BACKEND-COST-PLAN.md) for the no-budget development path, free-host limitations and future operating-cost estimates.
