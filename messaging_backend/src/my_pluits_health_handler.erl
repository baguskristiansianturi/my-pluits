-module(my_pluits_health_handler).
-behaviour(cowboy_handler).
-export([init/2]).

init(Req0, State) ->
    IdentityConfigured = configured("PLUITS_CORE_API_URL"),
    Body = jsx:encode(#{
        <<"status">> => <<"ok">>,
        <<"service">> => <<"my-pluits-messaging">>,
        <<"version">> => <<"0.1.0">>,
        <<"identity_api_configured">> => IdentityConfigured,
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
