-module(my_pluits_message_protocol).
-export([validate_send/1, submit/2]).

-define(MAX_PAYLOAD_BYTES, 12288).
-define(UUID_PATTERN, <<"^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89aAbB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$">>).
-define(BASE64URL_PATTERN, <<"^[A-Za-z0-9_-]+$">>).

%% Validate the stable client-to-gateway envelope only. Authorization,
%% persistence and delivery must happen in their own trusted adapters.
validate_send(#{<<"type">> := <<"send_message">>,
                <<"conversation_id">> := ConversationId,
                <<"client_message_id">> := ClientMessageId,
                <<"payload">> := Payload} = Frame)
  when map_size(Frame) =:= 4,
       is_binary(ConversationId),
       is_binary(ClientMessageId),
       is_binary(Payload) ->
    case {valid_uuid(ConversationId), valid_uuid(ClientMessageId),
          valid_payload(Payload)} of
        {true, true, true} -> {ok, #{
            conversation_id => ConversationId,
            client_message_id => ClientMessageId,
            payload => Payload
        }};
        {false, _, _} -> {error, invalid_conversation_id};
        {_, false, _} -> {error, invalid_client_message_id};
        {_, _, false} -> {error, invalid_payload}
    end;
validate_send(_) ->
    {error, invalid_message_envelope}.

valid_uuid(Value) ->
    re:run(Value, ?UUID_PATTERN, [{capture, none}]) =:= match.

valid_payload(Value) when byte_size(Value) > 0,
                          byte_size(Value) =< ?MAX_PAYLOAD_BYTES ->
    re:run(Value, ?BASE64URL_PATTERN, [{capture, none}]) =:= match;
valid_payload(_) ->
    false.

%% Submit validated ciphertext to the Go Core. The Go API performs membership
%% authorization, idempotent persistence and durable outbox insertion.
submit(Validated, Token) when is_map(Validated), is_binary(Token) ->
    case os:getenv("PLUITS_CORE_API_URL") of
        BaseUrl when is_list(BaseUrl), BaseUrl =/= [] ->
            ConversationId = maps:get(conversation_id, Validated),
            ClientMessageId = maps:get(client_message_id, Validated),
            Payload = maps:get(payload, Validated),
            Url = string:trim(BaseUrl, trailing, "/") ++
                  "/v1/messaging/conversations/" ++ binary_to_list(ConversationId) ++ "/messages",
            Body = jsx:encode(#{
                <<"client_message_id">> => ClientMessageId,
                <<"payload">> => Payload,
                <<"payload_version">> => 1
            }),
            Headers = [{"authorization", "Bearer " ++ binary_to_list(Token)},
                       {"content-type", "application/json"},
                       {"accept", "application/json"}],
            HttpOptions = [
                {timeout, 10000},
                {connect_timeout, 3000},
                {ssl, [{verify, verify_peer}, {cacerts, public_key:cacerts_get()}]}
            ],
            case httpc:request(post, {Url, Headers, "application/json", Body},
                               HttpOptions, [{body_format, binary}]) of
                {ok, {{_Version, 202, _Reason}, _ResponseHeaders, ResponseBody}} ->
                    case jsx:decode(ResponseBody, [return_maps]) of
                        #{<<"message_id">> := MessageId} when is_binary(MessageId) ->
                            {ok, MessageId};
                        _ -> {error, invalid_core_response}
                    end;
                {ok, {{_Version, 200, _Reason}, _ResponseHeaders, ResponseBody}} ->
                    case jsx:decode(ResponseBody, [return_maps]) of
                        #{<<"message_id">> := MessageId} when is_binary(MessageId) ->
                            {ok, MessageId};
                        _ -> {error, invalid_core_response}
                    end;
                {ok, {{_Version, 401, _Reason}, _Headers, _Body}} ->
                    {error, invalid_session};
                {ok, {{_Version, 403, _Reason}, _Headers, _Body}} ->
                    {error, conversation_access_denied};
                {ok, {{_Version, 429, _Reason}, _Headers, _Body}} ->
                    {error, rate_limited};
                {ok, {{_Version, Status, _Reason}, _Headers, _Body}} when Status >= 500 ->
                    {error, core_unavailable};
                {ok, {_StatusLine, _Headers, _Body}} ->
                    {error, message_rejected};
                {error, _Reason} ->
                    {error, core_unavailable}
            end;
        _ ->
            {error, identity_api_not_configured}
    end.
