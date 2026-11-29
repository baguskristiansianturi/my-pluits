-module(my_pluits_health_handler).
-behaviour(cowboy_handler).
-export([init/2]).

init(Req0, State) ->
    AuthConfigured = configured("PLUITS_JWT_HS256_SECRET")
        andalso configured("PLUITS_JWT_ISSUER")
        andalso configured("PLUITS_JWT_AUDIENCE"),
    Body = jsx:encode(#{
        <<"status">> => <<"ok">>,
        <<"service">> => <<"my-pluits-messaging">>,
        <<"version">> => <<"0.1.0">>,
        <<"websocket_auth_configured">> => AuthConfigured,
        <<"messaging_routes_enabled">> => false
    }),
    Req = cowboy_req:reply(200, #{
        <<"content-type">> => <<"application/json; charset=utf-8">>,
        <<"cache-control">> => <<"no-store">>
    }, Body, Req0),
    {ok, Req, State}.

configured(Name) ->
    case os:getenv(Name) of
        Value when is_list(Value), Value =/= [] -> true;
        _ -> false
    end.
