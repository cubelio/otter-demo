#!/usr/bin/env bash
# Build the native cdylib and stage it into priv/ — the job the rebar3_otter
# plugin normally does, done by hand here.
set -euo pipefail
cd "$(dirname "$0")"

( cd native/otter_extern_demo && cargo build --release )

mkdir -p priv
cp native/otter_extern_demo/target/release/libotter_extern_demo.so \
   priv/otter_extern_demo.so

echo "staged priv/otter_extern_demo.so"
