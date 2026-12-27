# STKCraft-MathLib4

This local 0.1.0 candidate packages the STKCraft proof sources and the reviewed
scope of each theorem for offline use. It has no published release. The
[Lean project](formal/lakefile.lean) contains the proof definitions. The
[generated document](evidence/scoped.json) is derived from them. Do not edit the
JSON to change a formula or its scope.

## Rust consumers

Use this checkout as a path dependency named `stkcraft-mathlib4`. The library
is `no_std` and has no runtime dependencies. Verification tools can access
`stkcraft_mathlib4::SCOPED_V1_JSON` and `stkcraft_mathlib4::SCOPED_V1_SHA256`.
The latter identifies the supplied bytes. Each consumer must keep its own
reviewed digest and bind the claims to its implementation and regression inputs.
Keep proof data out of numerical runtime dependencies.

Run `cargo test --offline --locked` after dependencies have been cached. The test
matches the embedded bytes to all eight files, checks source digests and the
scope fields, and rejects missing or additional claims by count. Use the host
verification below to check exact theorem identities and axioms.

## Proof verification

1. Review the [theorems](formal/Stkcraft/Scientific.lean), the
   [toolchain](formal/lean-toolchain) and [Lake pins](formal/lake-manifest.json).
   Prepare the declared Lean compiler and pinned, trusted Lake cache.
   Run `lake build` in `formal/` for a standalone Lean build.
2. To audit the interface, use the STKCraft Rust host with the P2cr verifier.
   Set `STKCRAFT_LAKE_PACKAGES` to the absolute path of an operator-managed
   Lake packages directory when the host has no local cache. From that host,
   run `cargo xtask lean --provider <this-checkout> --export-bundle <new.json>`.
   External proofs must match the host's reviewed bindings before compilation.
   Host-specific output certificates and numerical regression tests stay in
   STKCraft. Review new propositions with the host before updating those bindings.
3. Compare the export with the packaged JSON. The consumer can verify a data
   file offline via `cargo xtask mathlib --check-bundle <file> <reviewed-sha256>`.
   It will not execute code from the bundle.

The 48 scoped claims prove only the stated propositions. Read each `remaining`
field before applying it. They do not certify complete Rust algorithms, input
quality, numerical precision or product compatibility. See [NOTICE](NOTICE)
for provenance and licensing.
