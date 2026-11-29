-module(my_pluits_message_protocol).
-export([validate_send/1]).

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
