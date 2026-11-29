-module(my_pluits_ws_handler).
-behaviour(cowboy_websocket).
-export([init/2, websocket_init/1, websocket_handle/2, websocket_info/2, terminate/3]).

init(Req, State) ->
    case origin_allowed(cowboy_req:header(<<"origin">>, Req)) of
        true ->
            {cowboy_websocket, Req, State#{authenticated => false, user_id => undefined},
             #{idle_timeout => 60000, max_frame_size => 16384}};
        false ->
            {stop, cowboy_req:reply(403,
                #{<<"content-type">> => <<"text/plain">>},
                <<"origin_not_allowed">>, Req), State}
    end.

websocket_init(State) ->
    {reply, {text, jsx:encode(#{<<"type">> => <<"auth_required">>})}, State}.

websocket_handle({text, Payload}, State = #{authenticated := false}) ->
    case decode_json(Payload) of
        {ok, #{<<"type">> := <<"auth">>, <<"token">> := Token}} ->
            case verify_token(Token) of
                {ok, AccountId} ->
                    Reply = jsx:encode(#{<<"type">> => <<"ready">>, <<"account_id">> => AccountId}),
                    CheckRef = erlang:send_after(30000, self(), revalidate_session),
                    {reply, {text, Reply}, State#{
                        authenticated => true,
                        user_id => AccountId,
                        access_token => Token,
                        session_check_ref => CheckRef
                    }};
                {error, invalid_session} ->
                    {reply, {close, 4001, <<"invalid_session">>}, State};
                {error, _Reason} ->
                    {reply, {close, 1013, <<"identity_service_unavailable">>}, State}
            end;
        _ ->
            {reply, {close, 4001, <<"authentication_required">>}, State}
    end;
websocket_handle({text, Payload}, State = #{authenticated := true}) ->
    case decode_json(Payload) of
        {ok, #{<<"type">> := <<"ping">>}} ->
            {reply, {text, jsx:encode(#{<<"type">> => <<"pong">>})}, State};
        {ok, #{<<"type">> := <<"send_message">>} = Frame} ->
            case my_pluits_message_protocol:validate_send(Frame) of
                {ok, Validated} ->
                    case my_pluits_message_protocol:submit(Validated, maps:get(access_token, State)) of
                        {ok, MessageId} ->
                            {reply, {text, jsx:encode(#{
                                <<"type">> => <<"message_queued">>,
                                <<"message_id">> => MessageId,
                                <<"conversation_id">> => maps:get(conversation_id, Validated),
                                <<"client_message_id">> => maps:get(client_message_id, Validated)
                            })}, State};
                        {error, invalid_session} ->
                            {reply, {close, 4001, <<"invalid_session">>}, State};
                        {error, conversation_access_denied} ->
                            {reply, {text, jsx:encode(#{
                                <<"type">> => <<"message_rejected">>,
                                <<"code">> => <<"conversation_access_denied">>,
                                <<"retryable">> => false
                            })}, State};
                        {error, rate_limited} ->
                            {reply, {text, jsx:encode(#{
                                <<"type">> => <<"message_rejected">>,
                                <<"code">> => <<"rate_limit_exceeded">>,
                                <<"retryable">> => true
                            })}, State};
                        {error, _Reason} ->
                            {reply, {text, jsx:encode(#{
                                <<"type">> => <<"message_rejected">>,
                                <<"code">> => <<"core_unavailable">>,
                                <<"retryable">> => true
                            })}, State}
                    end;
                {error, Code} ->
                    {reply, {text, jsx:encode(#{
                        <<"type">> => <<"message_rejected">>,
                        <<"code">> => atom_to_binary(Code, utf8),
                        <<"retryable">> => false
                    })}, State}
            end;
        {ok, _} ->
            {reply, {text, jsx:encode(#{
                <<"type">> => <<"not_ready">>,
                <<"reason">> => <<"unsupported_message_type">>
            })}, State};
        _ ->
            {reply, {text, jsx:encode(#{<<"type">> => <<"invalid_json">>})}, State}
    end;
websocket_handle(_Frame, State) ->
    {ok, State}.

%% Revalidate the authoritative Go session while a WebSocket stays open.
%% This bounds the time a revoked/expired token can keep an established socket.
websocket_info(revalidate_session,
               State = #{authenticated := true, access_token := Token, user_id := CurrentId}) ->
    case verify_token(Token) of
        {ok, CurrentId} ->
            CheckRef = erlang:send_after(30000, self(), revalidate_session),
            {ok, State#{session_check_ref => CheckRef}};
        {ok, _DifferentAccount} ->
            {reply, {close, 4001, <<"identity_changed">>}, State};
        {error, invalid_session} ->
            {reply, {close, 4001, <<"invalid_session">>}, State};
        {error, _Reason} ->
            %% Fail closed: do not keep a socket alive when identity cannot be verified.
            {reply, {close, 1013, <<"identity_service_unavailable">>}, State}
    end;
websocket_info(_Info, State) ->
    {ok, State}.

terminate(_Reason, _PartialReq, State) ->
    case maps:get(session_check_ref, State, undefined) of
        undefined -> ok;
        TimerRef -> erlang:cancel_timer(TimerRef), ok
    end.

decode_json(Payload) ->
    try {ok, jsx:decode(Payload, [return_maps])}
    catch _:_ -> {error, invalid_json}
    end.

verify_token(Token) when is_binary(Token), byte_size(Token) > 0, byte_size(Token) =< 256 ->
    case os:getenv("PLUITS_CORE_API_URL") of
        BaseUrl when is_list(BaseUrl), BaseUrl =/= [] ->
            case lists:prefix("https://", string:lowercase(BaseUrl)) of
                true -> introspect_go_session(BaseUrl, Token);
                false -> {error, identity_api_requires_https}
            end;
        _ ->
            {error, identity_api_not_configured}
    end;
verify_token(_) ->
    {error, invalid_token}.

introspect_go_session(BaseUrl, Token) ->
    case application:ensure_all_started(inets) of
        {ok, _Started} -> do_introspection(BaseUrl, Token);
        {error, _Reason} -> {error, identity_transport_unavailable}
    end.

do_introspection(BaseUrl, Token) ->
    CleanBaseUrl = string:trim(BaseUrl, trailing, "/"),
    Url = CleanBaseUrl ++ "/v1/identity/me",
    Headers = [{"authorization", "Bearer " ++ binary_to_list(Token)},
               {"accept", "application/json"}],
    HttpOptions = [
        {timeout, 5000},
        {connect_timeout, 3000},
        {ssl, [{verify, verify_peer}, {cacerts, public_key:cacerts_get()}]}
    ],
    RequestOptions = [{body_format, binary}],
    case httpc:request(get, {Url, Headers}, HttpOptions, RequestOptions) of
        {ok, {{_Version, 200, _ReasonPhrase}, _ResponseHeaders, Body}} ->
            case decode_json(Body) of
                {ok, #{<<"account_id">> := AccountId}}
                    when is_binary(AccountId), byte_size(AccountId) > 0 ->
                    {ok, AccountId};
                _ ->
                    {error, invalid_identity_response}
            end;
        {ok, {{_Version, 401, _ReasonPhrase}, _Headers, _Body}} ->
            {error, invalid_session};
        {ok, {{_Version, 403, _ReasonPhrase}, _Headers, _Body}} ->
            {error, invalid_session};
        {ok, {{_Version, Status, _ReasonPhrase}, _Headers, _Body}} when Status >= 500 ->
            {error, identity_service_unavailable};
        {ok, {_StatusLine, _Headers, _Body}} ->
            {error, identity_request_rejected};
        {error, _Reason} ->
            {error, identity_transport_unavailable}
    end.

origin_allowed(undefined) ->
    false;
origin_allowed(Origin) ->
    Allowed = case os:getenv("PLUITS_ALLOWED_ORIGINS") of
        false -> ["https://baguskristiansianturi.github.io"];
        Value -> string:tokens(Value, ",")
    end,
    lists:member(binary_to_list(Origin), [string:trim(Item) || Item <- Allowed]).
