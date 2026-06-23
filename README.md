# otter_demo

A minimal Erlang app whose NIF is written in Rust, consuming **both halves of
otter from the public registries**:

- the **`otter-nif` crate from crates.io** (`otter-nif = "0.3"`), and
- the **`rebar3_otter` plugin from hex.pm**, which builds the Rust crate and
  stages the shared library — no hand-written build step.

## What it demonstrates

- **Native Rust type decode/encode** — `add/2` (`i64`), `sum/1` (`Vec<i64>`),
  `shout/1` (`String`). No BEAM term types; the codec path does the conversion.
- **A resource** — an atomic counter: `counter_new/0`, `counter_inc/1`,
  `counter_get/1`. Lifetime is reference-counted by the VM.
- **Init-time atom interning** — `atoms = [ok, even, odd]` in `init!`, retrieved
  with `otter::atom![...]`; `parity/1` returns `even`/`odd`, `counter_inc/1`
  returns `ok`.

## Layout

    rebar.config                  plugins + provider_hooks + otter_crates
    native/otter_demo/            the Rust cdylib (otter-nif from crates.io)
    src/otter_demo__nif.erl       NIF stubs + -on_load
    test/otter_demo__nif_test.erl EUnit

## How the wiring works

1. `{plugins, [rebar3_otter]}` pulls the plugin from hex.pm.
2. The `pre`-`compile` hook runs `cargo build --release` on the crate listed in
   `otter_crates` and installs `libotter_demo.so` to `priv/native/otter_demo.so`.
3. `otter_demo__nif:on_load/0` calls
   `erlang:load_nif(filename:join(code:priv_dir(otter_demo), "native/otter_demo"), 0)`.
4. `init!("otter_demo__nif", ...)` registers the NIFs under Erlang module
   `otter_demo__nif`.

## Build & test

    rebar3 compile        # plugin builds the Rust crate + stages the .so
    rebar3 eunit          # compile Erlang, run tests

Requires a Rust toolchain and an OTP install (tested on OTP 27):

    PATH=/opt/erlang/27/bin:$PATH rebar3 eunit
