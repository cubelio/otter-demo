-module(otter_demo__nif_test).
-include_lib("eunit/include/eunit.hrl").

%%% 1. Native Rust type decode/encode.

add_test() ->
    ?assertEqual(7, otter_demo__nif:add(3, 4)),
    ?assertEqual(-1, otter_demo__nif:add(2, -3)).

sum_test() ->
    ?assertEqual(15, otter_demo__nif:sum([1, 2, 3, 4, 5])),
    ?assertEqual(0, otter_demo__nif:sum([])).

sum_badarg_test() ->
    %% A non-integer element fails the Vec<i64> decode -> badarg.
    ?assertError(badarg, otter_demo__nif:sum([1, foo, 3])).

shout_test() ->
    ?assertEqual(<<"HELLO">>, otter_demo__nif:shout(<<"hello">>)),
    ?assertEqual(<<"HELLO">>, otter_demo__nif:shout("hello")).

%%% 2. Resource: an atomic counter.

counter_test() ->
    C = otter_demo__nif:counter_new(),
    ?assertEqual(0, otter_demo__nif:counter_get(C)),
    ok = otter_demo__nif:counter_inc(C),
    ok = otter_demo__nif:counter_inc(C),
    ok = otter_demo__nif:counter_inc(C),
    ?assertEqual(3, otter_demo__nif:counter_get(C)).

counter_independent_test() ->
    A = otter_demo__nif:counter_new(),
    B = otter_demo__nif:counter_new(),
    ok = otter_demo__nif:counter_inc(A),
    ?assertEqual(1, otter_demo__nif:counter_get(A)),
    ?assertEqual(0, otter_demo__nif:counter_get(B)).

%%% 3. Init-time interned atoms.

parity_test() ->
    ?assertEqual(even, otter_demo__nif:parity(0)),
    ?assertEqual(even, otter_demo__nif:parity(10)),
    ?assertEqual(odd, otter_demo__nif:parity(7)),
    ?assertEqual(odd, otter_demo__nif:parity(-3)).
