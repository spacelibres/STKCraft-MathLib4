//! Read-only evidence for a host-side verification tool.
//!
//! The constants are data. Consumers must compare against an independently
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

/// CK tick windows, two endpoint witnesses and absolute epoch budgets.
pub const CK_WINDOW_LEAN: &[u8] = include_bytes!("../formal/GeoCalc/CkWindow.lean");

/// Digest of the separate LF proof source. Verify the independent host pin.
pub const CK_WINDOW_SHA256: &str =
    "58757df42a375b6452028ddca8cfae5d6abd27f7916d412b0cecaaa65f1b5b34";

/// Ordered CK search, reset semantics, gap boundaries and rate sensitivity.
pub const CK_HISTORY_LEAN: &[u8] = include_bytes!("../formal/GeoCalc/CkHistory.lean");

/// LF source digest. Consumers must check an independently reviewed pin.
pub const CK_HISTORY_SHA256: &str =
    "42a34e143ee74418805cac2977ad2dfe6bd03939c524d089371293901507dcc9";

/// Exact arity, positivity and adjacent-distance tests for PCK constants.
pub const PCK_CONSTANTS_LEAN: &[u8] = include_bytes!("../formal/GeoCalc/PckConstants.lean");

/// LF source digest. Independent verification pins this value outside the package.
pub const PCK_CONSTANTS_SHA256: &str =
    "fe64b8c5e76ed4dd32ce612017b2432c4b7f128dbca912d23038c289d871386a";

/// Finite nonnegative binary64 order and nearest-even rational certificates.
/// Depends on the packed-word definitions in the scoped Scientific.lean source.
pub const BINARY64_LEAN: &[u8] = include_bytes!("../formal/GeoCalc/Binary64.lean");

/// Pin the LF bytes independently and verify the imported sources before checking.
pub const BINARY64_SHA256: &str =
    "5f5a44504c8f793f9eebdd87dc8239468179b939b78e9504532288e783949882";

/// Nonnegative ASCII decimal tokens with a checked nearest-even word.
pub const DECIMAL64_LEAN: &[u8] = include_bytes!("../formal/GeoCalc/Decimal64.lean");

/// Consumers also pin Binary64.lean and its transitive imports.
pub const DECIMAL64_SHA256: &str =
    "08e1433f1f92c9f0b9923fc3cf3a1375e0797a70a3ab208e57d09d23885b1f43";

/// Real-valued conic identities for inertial states relative to the central body.
pub const OSCULATING_LEAN: &[u8] = include_bytes!("../formal/GeoCalc/Osculating.lean");

/// Verify the LF bytes and independently check the Mathlib import and axioms.
pub const OSCULATING_SHA256: &str =
    "45dc0d98e9f7e3b195037bfc13db1893a42a68ef5a1867ec85b13dedeb7a57bb";

/// Range, polar signs and equatorial rate identities for simultaneous states.
pub const RELATIVE_LEAN: &[u8] = include_bytes!("../formal/GeoCalc/Relative.lean");

/// LF source identity. Consumers independently verify imports and axiom use.
pub const RELATIVE_SHA256: &str =
    "5e5284e6dc28e13d404294991cc4d6b08c78a801e208326621327064f39d2b17";
