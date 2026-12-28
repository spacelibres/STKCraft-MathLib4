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
    "96070fe37f9f1467240c40e6a509133aea3de480cf7071017180c6278bcf2c7b";
