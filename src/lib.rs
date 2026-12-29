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
    "70a80cd41f0777c9ba646a047cb514243fa3ab13a42a3ea9299f4d847ed9bd7f";

/// Standalone GeoCalc source, separate from the 48-claim host bundle.
/// Verify against an independent pin before running any external checker.
pub const CK_LAYOUT_LEAN: &[u8] = include_bytes!("../formal/GeoCalc/CkLayout.lean");

/// SHA-256 of the original LF bytes. The source alone does not attest execution.
pub const CK_LAYOUT_SHA256: &str =
    "1a9ed27569f9e8036342163fa8421763d5b8755eeee933ee2ccde399392ecdc9";

/// Exact real identities for scalar-first rotations and common scaling.
/// The consumer must verify the input before invoking a pinned Lean checker.
pub const QUATERNION_LEAN: &[u8] = include_bytes!("../formal/GeoCalc/Quaternion.lean");

/// SHA-256 of the LF source, independent of the layout and formula bundles.
pub const QUATERNION_SHA256: &str =
    "b9a06fb6656fea23c857d748386ccd841580ac5118e6d78a57fa2cc2bc6ce97a";

/// Real CK clock windows and integer witnesses for two rounded lower endpoints.
pub const CK_WINDOW_LEAN: &[u8] = include_bytes!("../formal/GeoCalc/CkWindow.lean");

/// Digest of the separate LF proof source. Verify the independent host pin.
pub const CK_WINDOW_SHA256: &str =
    "5141cd3cc3881af88d891b5c26596096a3a8fe258f41b4c9c8ee4592329602d9";
