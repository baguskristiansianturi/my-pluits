-module(my_pluits_messaging_auth_tests).
-include_lib("eunit/include/eunit.hrl").

base64url_roundtrip_test() ->
    Original = <<"pluits-messaging-test">>,
    Encoded0 = base64:encode(Original),
    Encoded1 = binary:replace(binary:replace(Encoded0, <<"+">>, <<"-">>, [global]), <<"/">>, <<"_">>, [global]),
    Encoded = binary:replace(Encoded1, <<"=">>, <<>>, [global]),
    ?assertEqual(Original, my_pluits_messaging_test_helper:decode(Encoded)).
