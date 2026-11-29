# My PLUITS Messaging Backend (Erlang/OTP)

This is the first independently buildable Erlang/OTP service boundary for My PLUITS.

## Current capabilities

- OTP application and supervised Cowboy HTTP listener.
- `GET /health` readiness response.
- `/ws` WebSocket handshake with origin allowlist.
- First WebSocket frame must carry a short-lived HS256 JWT with `sub`, `iss`, `aud`, `exp` and `messaging:connect` scope.
- Authenticated `ping` / `pong` for connection testing.

## Deliberate limitations

- Chat message routing is disabled. The Go Core identity/contact/conversation authorization adapter is not connected yet.
- No message persistence, offline queue, group fan-out, push notification, media storage or E2EE is implemented.
- Never expose this as a production chat service until authorization, persistence, rate limits, monitoring, TLS, backups and security review are complete.
- The JWT secret must be a strong secret supplied by the deployment environment. Never commit it to Git.
- Configure `PLUITS_JWT_ISSUER`, `PLUITS_JWT_AUDIENCE`, `PLUITS_JWT_HS256_SECRET`, and comma-separated `PLUITS_ALLOWED_ORIGINS`.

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

The service listens on `0.0.0.0:PORT` (default 8080).

## Docker

Build from the repository root:

```sh
docker build -f messaging_backend/Dockerfile -t my-pluits-messaging messaging_backend
docker run --rm -p 8080:8080 my-pluits-messaging
```

Without JWT environment variables, health reports WebSocket authentication as unconfigured and WebSocket authentication fails closed.


## Hosting and costs

See [BACKEND-COST-PLAN.md](../BACKEND-COST-PLAN.md) for the no-budget development path, free-host limitations and future operating-cost estimates.
