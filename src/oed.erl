-module(oed).
-moduledoc """
Erlang side of the otter_extern_demo NIF.

The shared library is built manually (see ../build.sh) — this app does NOT use
the rebar3_otter plugin. `-on_load` loads the cdylib that build.sh copies into
priv/. Each stub exits with `nif_not_loaded` until the load replaces it.
""".

-on_load(on_load/0).

-export([add/2, sum/1, shout/1, parity/1,
         counter_new/0, counter_inc/1, counter_get/1]).

-spec on_load() -> ok | {error, term()}.
on_load() ->
    Dir = code:priv_dir(otter_extern_demo),
    erlang:load_nif(filename:join(Dir, "otter_extern_demo"), 0).

%%% NIF stubs — replaced at load time by the otter-generated wrappers.

-spec add(integer(), integer()) -> integer().
add(_A, _B) -> erlang:nif_error(nif_not_loaded).

-spec sum([integer()]) -> integer().
sum(_Xs) -> erlang:nif_error(nif_not_loaded).

-spec shout(binary() | string()) -> binary().
shout(_S) -> erlang:nif_error(nif_not_loaded).

-spec parity(integer()) -> even | odd.
parity(_N) -> erlang:nif_error(nif_not_loaded).

-spec counter_new() -> reference().
counter_new() -> erlang:nif_error(nif_not_loaded).

-spec counter_inc(reference()) -> ok.
counter_inc(_C) -> erlang:nif_error(nif_not_loaded).

-spec counter_get(reference()) -> integer().
counter_get(_C) -> erlang:nif_error(nif_not_loaded).
