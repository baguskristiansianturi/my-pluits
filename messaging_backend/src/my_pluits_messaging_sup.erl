-module(my_pluits_messaging_sup).
-behaviour(supervisor).
-export([start_link/0, init/1]).

start_link() ->
    supervisor:start_link({local, ?MODULE}, ?MODULE, []).

init([]) ->
    Port = configured_port(),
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

configured_port() ->
    DefaultPort = application:get_env(my_pluits_messaging, port, 8080),
    case os:getenv("PORT") of
        false -> DefaultPort;
        Value ->
            case string:to_integer(Value) of
                {Port, []} when Port > 0, Port < 65536 -> Port;
                _ -> DefaultPort
            end
    end.
