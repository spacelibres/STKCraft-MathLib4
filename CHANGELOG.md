# Changes

## 0.1.1 · 2026-12-28

- Extended `stats.covariance.psd` from one pivot to the entire recursion for finite symmetric integer matrices. The proof covers singular matrices and a positive scale on the real quadratic form.
- The formula ID and scoped v1 format stay stable. Consumers must review the new statement, pin the new bundle and regenerate their own bindings. The original pivot lemma remains available.
- Checked all 48 scoped theorems and axioms with Lean 4.7.0 and the pinned mathlib revision. The other 47 statements, scopes and outstanding obligations are unchanged. The 80,345-byte export passed locked Rust tests, Clippy, a Windows release build and a WASM target check.
- Binary64 decoding, the common scale choice, array indexing, in-place execution, integer library implementation and statistical calibration remain open. No runtime model or service changed.

## 0.1.0 · 2026-12-28

- Prepared the first local proof library candidate with the eight STKCraft inputs, 48 scoped claims and a generated 76,230-byte document. The host reviewed them with Lean 4.7.0 and the pinned mathlib revision.
- Added a read-only Rust data interface and source consistency tests. Local Rust tests, Clippy, a Windows release build and a WASM check passed.
- The package is unpublished. Host-side exact output certificates and whole-algorithm refinement obligations are outside this artifact.
