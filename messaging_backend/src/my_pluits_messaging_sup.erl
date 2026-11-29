-module(my_pluits_messaging_sup).
-behaviour(supervisor).
-export([start_link/0, init/1]).

start_link() ->
    supervisor:start_link({local, ?MODULE}, ?MODULE, []).

init([]) ->
    Port = application:get_env(my_pluits_messaging, port, 8080),
    Dispatch = cowboy_router:compile([
        {'_', [
            {"/health", my_pluits_health_handler, #{}},
            {"/ws", my_pluits_ws_handler, #{}}
        ]}
    ]),
    Listener = #{
        id => my_pluits_http_listener,
        start => {cowboy, start_clear, [
            my_pluits_http_listener,
            [{port, Port}],
            #{env => #{dispatch => Dispatch}}
        ]},
        restart => permanent,
        shutdown => 5000,
        type => worker,
        modules => [cowboy]
    },
    {ok, {{one_for_one, 5, 10}, [Listener]}}.
