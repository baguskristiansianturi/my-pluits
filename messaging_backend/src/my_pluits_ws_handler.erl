-module(my_pluits_ws_handler).
-behaviour(cowboy_websocket).
-export([init/2, websocket_init/1, websocket_handle/2, websocket_info/2, terminate/3]).

init(Req, State) ->
    case origin_allowed(cowboy_req:header(<<"origin">>, Req)) of
        true -> {cowboy_websocket, Req, State#{authenticated => false, user_id => undefined}, #{idle_timeout => 60000}};
        false -> {stop, cowboy_req:reply(403, #{<<"content-type">> => <<"text/plain">>}, <<"origin_not_allowed">>, Req), State}
    end.

websocket_init(State) ->
    {reply, {text, jsx:encode(#{<<"type">> => <<"auth_required">>})}, State}.

websocket_handle({text, Payload}, State = #{authenticated := false}) ->
    case decode_json(Payload) of
        {ok, #{<<"type">> := <<"auth">>, <<"token">> := Token}} ->
            case verify_token(Token) of
                {ok, UserId} ->
                    Reply = jsx:encode(#{<<"type">> => <<"ready">>, <<"user_id">> => UserId}),
                    {reply, {text, Reply}, State#{authenticated => true, user_id => UserId}};
                {error, _} ->
                    {reply, {close, 4001, <<"unauthorized">>}, State}
            end;
        _ ->
            {reply, {close, 4001, <<"authentication_required">>}, State}
    end;
websocket_handle({text, Payload}, State = #{authenticated := true}) ->
    case decode_json(Payload) of
        {ok, #{<<"type">> := <<"ping">>}} ->
            {reply, {text, jsx:encode(#{<<"type">> => <<"pong">>})}, State};
        {ok, _} ->
            {reply, {text, jsx:encode(#{
                <<"type">> => <<"not_ready">>,
                <<"reason">> => <<"conversation_authorization_and_delivery_adapter_not_connected">>
            })}, State};
        _ ->
            {reply, {text, jsx:encode(#{<<"type">> => <<"invalid_json">>})}, State}
    end;
websocket_handle(_Frame, State) ->
    {ok, State}.

websocket_info(_Info, State) ->
    {ok, State}.

terminate(_Reason, _PartialReq, _State) ->
    ok.

decode_json(Payload) ->
    try {ok, jsx:decode(Payload, [return_maps])}
    catch _:_ -> {error, invalid_json}
    end.

verify_token(Token) when is_binary(Token) ->
    case {os:getenv("PLUITS_JWT_HS256_SECRET"),
          os:getenv("PLUITS_JWT_ISSUER"),
          os:getenv("PLUITS_JWT_AUDIENCE")} of
        {Secret, Issuer, Audience} when is_list(Secret), Secret =/= [],
                                        is_list(Issuer), Issuer =/= [],
                                        is_list(Audience), Audience =/= [] ->
            verify_jwt(Token, list_to_binary(Secret), list_to_binary(Issuer), list_to_binary(Audience));
        _ ->
            {error, auth_not_configured}
    end;
verify_token(_) ->
    {error, invalid_token}.

verify_jwt(Token, Secret, Issuer, Audience) ->
    case binary:split(Token, <<".">>, [global]) of
        [Header64, Payload64, Signature64] ->
            SigningInput = <<Header64/binary, ".", Payload64/binary>>,
            try
                Header = jsx:decode(base64url_decode(Header64), [return_maps]),
                Claims = jsx:decode(base64url_decode(Payload64), [return_maps]),
                SuppliedSignature = base64url_decode(Signature64),
                ExpectedSignature = crypto:mac(hmac, sha256, Secret, SigningInput),
                case crypto:hash_equals(ExpectedSignature, SuppliedSignature)
                     andalso maps:get(<<"alg">>, Header, undefined) =:= <<"HS256">>
                     andalso valid_claims(Claims, Issuer, Audience) of
                    true -> {ok, maps:get(<<"sub">>, Claims)};
                    false -> {error, invalid_claims_or_signature}
                end
            catch _:_ -> {error, malformed_token}
            end;
        _ ->
            {error, malformed_token}
    end.

valid_claims(Claims, Issuer, Audience) ->
    Subject = maps:get(<<"sub">>, Claims, undefined),
    TokenIssuer = maps:get(<<"iss">>, Claims, undefined),
    TokenAudience = maps:get(<<"aud">>, Claims, undefined),
    Expiry = maps:get(<<"exp">>, Claims, 0),
    Scope = maps:get(<<"scope">>, Claims, <<>>),
    AudienceOk = case TokenAudience of
        Audience -> true;
        AudValues when is_list(AudValues) -> lists:member(Audience, AudValues);
        _ -> false
    end,
    ScopeOk = case Scope of
        Value when is_binary(Value) -> lists:member(<<"messaging:connect">>, binary:split(Value, <<" ">>, [global]));
        ScopeValues when is_list(ScopeValues) -> lists:member(<<"messaging:connect">>, ScopeValues);
        _ -> false
    end,
    is_binary(Subject) andalso byte_size(Subject) > 0
      andalso TokenIssuer =:= Issuer
      andalso AudienceOk
      andalso is_integer(Expiry) andalso Expiry > erlang:system_time(second)
      andalso ScopeOk.

base64url_decode(Value) ->
    Padded = binary:replace(binary:replace(Value, <<"-">>, <<"+">>, [global]), <<"_">>, <<"/">>, [global]),
    Padding = case byte_size(Padded) rem 4 of
        0 -> <<>>;
        2 -> <<"==">>;
        3 -> <<"=">>;
        _ -> erlang:error(invalid_base64url)
    end,
    base64:decode(<<Padded/binary, Padding/binary>>).

origin_allowed(undefined) ->
    false;
origin_allowed(Origin) ->
    Allowed = case os:getenv("PLUITS_ALLOWED_ORIGINS") of
        false -> ["https://baguskristiansianturi.github.io"];
        Value -> string:tokens(Value, ",")
    end,
    lists:member(binary_to_list(Origin), [string:trim(Item) || Item <- Allowed]).
