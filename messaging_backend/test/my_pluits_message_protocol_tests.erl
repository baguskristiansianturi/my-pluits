-module(my_pluits_message_protocol_tests).
-include_lib("eunit/include/eunit.hrl").

valid_send_envelope_test() ->
    Frame = #{
        <<"type">> => <<"send_message">>,
        <<"conversation_id">> => <<"123e4567-e89b-42d3-a456-426614174000">>,
        <<"client_message_id">> => <<"123e4567-e89b-42d3-a456-426614174001">>,
        <<"payload">> => <<"SGVsbG8td29ybGQ">>
    },
    ?assertMatch({ok, _}, my_pluits_message_protocol:validate_send(Frame)).

rejects_missing_fields_test() ->
    ?assertEqual({error, invalid_message_envelope},
        my_pluits_message_protocol:validate_send(#{<<"type">> => <<"send_message">>})).

rejects_unknown_fields_test() ->
    Frame = valid_frame(),
    ?assertEqual({error, invalid_message_envelope},
        my_pluits_message_protocol:validate_send(Frame#{<<"sender_id">> => <<"spoofed">>})).

rejects_invalid_conversation_id_test() ->
    Frame = (valid_frame())#{<<"conversation_id">> => <<"not-a-uuid">>},
    ?assertEqual({error, invalid_conversation_id},
        my_pluits_message_protocol:validate_send(Frame)).

rejects_invalid_client_message_id_test() ->
    Frame = (valid_frame())#{<<"client_message_id">> => <<"bad-id">>},
    ?assertEqual({error, invalid_client_message_id},
        my_pluits_message_protocol:validate_send(Frame)).

rejects_non_base64url_payload_test() ->
    Frame = (valid_frame())#{<<"payload">> => <<"hello world!">>},
    ?assertEqual({error, invalid_payload},
        my_pluits_message_protocol:validate_send(Frame)).

rejects_empty_payload_test() ->
    Frame = (valid_frame())#{<<"payload">> => <<>>},
    ?assertEqual({error, invalid_payload},
        my_pluits_message_protocol:validate_send(Frame)).

rejects_oversized_payload_test() ->
    Frame = (valid_frame())#{<<"payload">> => binary:copy(<<"A">>, 12289)},
    ?assertEqual({error, invalid_payload},
        my_pluits_message_protocol:validate_send(Frame)).

valid_frame() ->
    #{
        <<"type">> => <<"send_message">>,
        <<"conversation_id">> => <<"123e4567-e89b-42d3-a456-426614174000">>,
        <<"client_message_id">> => <<"123e4567-e89b-42d3-a456-426614174001">>,
        <<"payload">> => <<"SGVsbG8">>
    }.
