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
                    PollRef = erlang:send_after(1500, self(), poll_deliveries),
                    {reply, {text, Reply}, State#{
                        authenticated => true,
                        user_id => AccountId,
                        access_token => Token,
                        session_check_ref => CheckRef,
                        delivery_poll_ref => PollRef,
                        delivery_inflight => #{}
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
        {ok, #{<<"type">> := <<"delivery_ack">>, <<"delivery_id">> := DeliveryId} = Frame}
          when map_size(Frame) =:= 2 ->
            case valid_delivery_id(DeliveryId) of
                true ->
                    case acknowledge_delivery(maps:get(access_token, State), DeliveryId) of
                        ok ->
                            Inflight = maps:remove(DeliveryId, maps:get(delivery_inflight, State, #{})),
                            self() ! poll_deliveries,
                            {reply, {text, jsx:encode(#{
                                <<"type">> => <<"delivery_acknowledged">>,
                                <<"delivery_id">> => DeliveryId
                            })}, State#{delivery_inflight => Inflight}};
                        {error, _} ->
                            {reply, {text, jsx:encode(#{
                                <<"type">> => <<"delivery_ack_failed">>,
                                <<"delivery_id">> => DeliveryId,
                                <<"retryable">> => true
                            })}, State}
                    end;
                false ->
                    {reply, {text, jsx:encode(#{<<"type">> => <<"invalid_delivery_ack">>})}, State}
            end;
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
websocket_info(poll_deliveries,
               State = #{authenticated := true, access_token := Token, delivery_inflight := Inflight})
  when map_size(Inflight) =:= 0 ->
    case fetch_pending_deliveries(Token) of
        {ok, Deliveries} when Deliveries =/= [] ->
            [First | Rest] = Deliveries,
            DeliveryId = maps:get(<<"delivery_id">>, First),
            Frame = jsx:encode(First#{<<"type">> => <<"message">>}),
            PollRef = erlang:send_after(1500, self(), poll_deliveries),
            self() ! poll_deliveries,
            {reply, {text, Frame}, State#{
                delivery_inflight => #{DeliveryId => true},
                delivery_poll_ref => PollRef
            }};
        {ok, []} ->
            PollRef = erlang:send_after(2000, self(), poll_deliveries),
            {ok, State#{delivery_poll_ref => PollRef}};
        {error, _Reason} ->
            PollRef = erlang:send_after(5000, self(), poll_deliveries),
            {ok, State#{delivery_poll_ref => PollRef}}
    end;
websocket_info(poll_deliveries, State = #{authenticated := true}) ->
    PollRef = erlang:send_after(2000, self(), poll_deliveries),
    {ok, State#{delivery_poll_ref => PollRef}};
websocket_info(_Info, State) ->
    {ok, State}.

terminate(_Reason, _PartialReq, State) ->
    lists:foreach(fun(Key) ->
        case maps:get(Key, State, undefined) of
            undefined -> ok;
            TimerRef -> erlang:cancel_timer(TimerRef), ok
        end
    end, [session_check_ref, delivery_poll_ref]),
    ok.

decode_json(Payload) ->
    try {ok, jsx:decode(Payload, [return_maps])}
    catch _:_ -> {error, invalid_json}
    end.
valid_delivery_id(Value) when is_binary(Value), byte_size(Value) > 0, byte_size(Value) =< 19 ->
    re:run(Value, <<"^[0-9]+$">>, [{capture, none}]) =:= match;
valid_delivery_id(_) ->
    false.

fetch_pending_deliveries(Token) ->
    case core_api_request(get, "/v1/messaging/delivery", Token, undefined) of
        {ok, 200, Body} ->
            case decode_json(Body) of
                {ok, #{<<"deliveries">> := Deliveries}} when is_list(Deliveries) ->
                    {ok, [Item || Item <- Deliveries, is_map(Item)]};
                _ -> {error, invalid_core_response}
            end;
        {ok, 401, _} -> {error, invalid_session};
        _ -> {error, delivery_sync_unavailable}
    end.

acknowledge_delivery(Token, DeliveryId) ->
    case core_api_request(post, "/v1/messaging/delivery/" ++ binary_to_list(DeliveryId) ++ "/ack", Token, <<"{}">>) of
        {ok, 200, _} -> ok;
        {ok, 401, _} -> {error, invalid_session};
        _ -> {error, acknowledgement_unavailable}
    end.

core_api_request(Method, Path, Token, Body) ->
    case os:getenv("PLUITS_CORE_API_URL") of
        BaseUrl when is_list(BaseUrl), BaseUrl =/= [] ->
            case lists:prefix("https://", string:lowercase(BaseUrl)) of
                false -> {error, identity_api_requires_https};
                true ->
                    Url = string:trim(BaseUrl, trailing, "/") ++ Path,
                    Headers = [{"authorization", "Bearer " ++ binary_to_list(Token)},
                               {"accept", "application/json"}],
                    HttpOptions = [
                        {timeout, 5000},
                        {connect_timeout, 3000},
                        {ssl, [{verify, verify_peer}, {cacerts, public_key:cacerts_get()}]}
                    ],
                    Request = case Method of
                        get -> {get, {Url, Headers}};
                        post -> {post, {Url, Headers ++ [{"content-type", "application/json"}], "application/json", binary_to_list(Body)}}
                    end,
                    case httpc:request(Method, Request, HttpOptions, [{body_format, binary}]) of
                        {ok, {{_Version, Status, _Reason}, _ResponseHeaders, ResponseBody}} ->
                            {ok, Status, ResponseBody};
                        {error, Reason} -> {error, Reason}
                    end
            end;
        _ -> {error, identity_api_not_configured}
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
