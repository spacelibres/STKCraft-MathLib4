//! Read-only evidence for a host-side verification tool.
//!
//! Both constants are data. Consumers must compare against an independently
//! reviewed pin and verify the claims against their own implementation records.
//! No external sources are parsed, extracted or executed by this crate.
#![no_std]
#![forbid(unsafe_code)]
#![deny(
    clippy::unwrap_used,
    clippy::expect_used,
    clippy::panic,
    clippy::unimplemented,
    clippy::todo,
    clippy::unreachable
)]

/// Canonical UTF-8 `stkcraft.mathlib4.scoped.v1` document, including its final LF.
pub const SCOPED_V1_JSON: &[u8] = include_bytes!("../evidence/scoped.json");

/// SHA-256 of the shipped bytes. This describes the artifact and grants no trust.
pub const SCOPED_V1_SHA256: &str =
    "069369e4cb4c85c19fdb8d1d4dca9fc9ba68f1619e5136f6debbb6501c7a086b";
