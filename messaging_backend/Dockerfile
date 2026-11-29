FROM erlang:27-alpine AS build
RUN apk add --no-cache git rebar3
WORKDIR /app
COPY rebar.config ./
COPY src ./src
COPY test ./test
RUN rebar3 compile && rebar3 eunit && rebar3 release

FROM erlang:27-alpine
WORKDIR /app
COPY --from=build /app/_build/default/rel/my_pluits_messaging ./release
ENV PORT=8080
EXPOSE 8080
CMD ["./release/bin/my_pluits_messaging", "foreground"]
