-module(my_pluits_messaging_test_helper).
-export([decode/1]).

decode(Value) ->
    Padded = binary:replace(binary:replace(Value, <<"-">>, <<"+">>, [global]), <<"_">>, <<"/">>, [global]),
    Padding = case byte_size(Padded) rem 4 of 0 -> <<>>; 2 -> <<"==">>; 3 -> <<"=">> end,
    base64:decode(<<Padded/binary, Padding/binary>>).
