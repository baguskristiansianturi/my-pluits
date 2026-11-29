-module(my_pluits_messaging_app).
-behaviour(application).
-export([start/2, stop/1]).

start(_StartType, _StartArgs) ->
    my_pluits_messaging_sup:start_link().

stop(_State) ->
    ok.
