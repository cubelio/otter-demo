-module(otter_demo__nif).
-moduledoc """
Erlang side of the otter_demo NIF.

The shared library is built by the `rebar3_otter` plugin (configured in
rebar.config) and staged into `priv/native/`. `-on_load` loads it; each stub
exits with `nif_not_loaded` until the load replaces it with the otter-generated
wrapper.
""".

-on_load(on_load/0).

-export([add/2, sum/1, shout/1, parity/1,
         counter_new/0, counter_inc/1, counter_get/1]).


%%%=============================================================================
%%% Callbacks

-spec on_load() -> ok | {error, term()}.
on_load() ->
  case code:priv_dir(otter_demo) of
    {error, _} -> error(unreachable);
    Dir ->
      Path = case filename:join(Dir, "native/otter_demo") of
        Binary when is_binary(Binary) -> binary_to_list(Binary);
        String -> String
      end,
      erlang:load_nif(Path, 0)
  end.


%%%=============================================================================
%%% Public — NIFs
%%
%% Stubs replaced at load time by the otter-generated wrappers in lib.rs.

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
