//! Demo NIF crate built against the published `otter-nif` crate from crates.io.
//!
//! Demonstrates three things end-to-end:
//!   1. Native Rust type decode/encode (the codec path): `i64`, `Vec<i64>`, `String`.
//!   2. A reference-counted resource: an atomic counter.
//!   3. Init-time atom interning (`atoms = [...]`) and retrieval with `atom![...]`.

use std::sync::atomic::{AtomicI64, Ordering};

use otter::resource::{make_resource, Resource, ResourceArc};
use otter::types::{Atom, CallEnv};

// `ok`, `even`, `odd` are interned once at NIF load and used via `atom![...]`.
otter::init!(
    "otter_demo__nif",
    [add, sum, shout, parity, counter_new, counter_inc, counter_get],
    atoms = [ok, even, odd],
    resources = [Counter]
);

// --- 1. native Rust type decode/encode ---------------------------------------

/// `i64` arguments decode directly; the `i64` return encodes back. No term types.
#[otter::nif]
fn add(_env: CallEnv, a: i64, b: i64) -> i64 {
    a + b
}

/// `Vec<i64>` decodes a whole Erlang list up front (badarg if any element is not
/// an integer); the `i64` sum encodes back.
#[otter::nif]
fn sum(_env: CallEnv, xs: Vec<i64>) -> i64 {
    xs.iter().sum()
}

/// `String` decodes from a binary or charlist and encodes back as a UTF-8 binary.
#[otter::nif]
fn shout(_env: CallEnv, s: String) -> String {
    s.to_uppercase()
}

// --- 2. resource: an atomic counter ------------------------------------------

/// Rust state owned from the BEAM side. Lifetime is reference-counted by the VM.
struct Counter {
    n: AtomicI64,
}

impl Resource for Counter {}

/// Create a counter resource. `ResourceArc<Counter>` encodes to an opaque term.
#[otter::nif]
fn counter_new(env: CallEnv) -> ResourceArc<Counter> {
    make_resource(env, Counter { n: AtomicI64::new(0) })
}

/// Increment through the resource handle; returns the interned atom `ok`.
#[otter::nif]
fn counter_inc(_env: CallEnv, c: ResourceArc<Counter>) -> Atom {
    c.n.fetch_add(1, Ordering::Relaxed);
    otter::atom![ok]
}

/// Read the current value back as a native `i64`.
#[otter::nif]
fn counter_get(_env: CallEnv, c: ResourceArc<Counter>) -> i64 {
    c.n.load(Ordering::Relaxed)
}

// --- 3. init-time interned atoms ---------------------------------------------

/// Return one of the pre-declared atoms — retrieved with `atom![...]`, a single
/// atomic load, no NIF call.
#[otter::nif]
fn parity(_env: CallEnv, n: i64) -> Atom {
    if n % 2 == 0 {
        otter::atom![even]
    } else {
        otter::atom![odd]
    }
}
