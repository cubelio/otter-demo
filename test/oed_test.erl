-module(oed_test).
-include_lib("eunit/include/eunit.hrl").

%%% 1. Native Rust type decode/encode.

add_test() ->
    ?assertEqual(7, oed:add(3, 4)),
    ?assertEqual(-1, oed:add(2, -3)).

sum_test() ->
    ?assertEqual(15, oed:sum([1, 2, 3, 4, 5])),
    ?assertEqual(0, oed:sum([])).

sum_badarg_test() ->
    %% A non-integer element fails the Vec<i64> decode -> badarg.
    ?assertError(badarg, oed:sum([1, foo, 3])).

shout_test() ->
    ?assertEqual(<<"HELLO">>, oed:shout(<<"hello">>)),
    ?assertEqual(<<"HELLO">>, oed:shout("hello")).

%%% 2. Resource: an atomic counter.

counter_test() ->
    C = oed:counter_new(),
    ?assertEqual(0, oed:counter_get(C)),
    ok = oed:counter_inc(C),
    ok = oed:counter_inc(C),
    ok = oed:counter_inc(C),
    ?assertEqual(3, oed:counter_get(C)).

counter_independent_test() ->
    A = oed:counter_new(),
    B = oed:counter_new(),
    ok = oed:counter_inc(A),
    ?assertEqual(1, oed:counter_get(A)),
    ?assertEqual(0, oed:counter_get(B)).

%%% 3. Init-time interned atoms.

parity_test() ->
    ?assertEqual(even, oed:parity(0)),
    ?assertEqual(even, oed:parity(10)),
    ?assertEqual(odd, oed:parity(7)),
    ?assertEqual(odd, oed:parity(-3)).
