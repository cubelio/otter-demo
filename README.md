# otter_extern_demo

A minimal Erlang app whose NIF is written in Rust against the **published
`otter-nif` crate from crates.io** (`otter-nif = "0.3"`). It deliberately does
**not** use the `rebar3_otter` plugin — the native-build step is done by hand so
the full wiring is visible.

## What it demonstrates

- **Native Rust type decode/encode** — `add/2` (`i64`), `sum/1` (`Vec<i64>`),
  `shout/1` (`String`). No BEAM term types; the codec path does the conversion.
- **A resource** — an atomic counter: `counter_new/0`, `counter_inc/1`,
  `counter_get/1`. Lifetime is reference-counted by the VM.
- **Init-time atom interning** — `atoms = [ok, even, odd]` in `init!`, retrieved
  with `otter::atom![...]`; `parity/1` returns `even`/`odd`, `counter_inc/1`
  returns `ok`.

## Layout

    build.sh                          cargo build + stage .so into priv/
    rebar.config                      Erlang only — no plugin, no hooks
    native/otter_extern_demo/         the Rust cdylib (otter-nif from crates.io)
    src/oed.erl                       NIF stubs + -on_load
    test/oed_test.erl                 EUnit

## The manual wiring (what the plugin normally does)

1. `cargo build --release` produces `libotter_extern_demo.so`.
2. `build.sh` copies it to `priv/otter_extern_demo.so`.
3. `oed:on_load/0` calls
   `erlang:load_nif(filename:join(code:priv_dir(otter_extern_demo), "otter_extern_demo"), 0)`.
4. `init!("oed", ...)` registers the NIFs under Erlang module `oed`.

## Build & test

    ./build.sh            # build native lib, stage into priv/  (needs network: pulls otter-nif 0.3)
    rebar3 eunit          # compile Erlang, run tests  (rebar3 never touches Rust)

Requires a Rust toolchain and an OTP install (tested on OTP 27):

    PATH=/opt/erlang/27/bin:$PATH rebar3 eunit
