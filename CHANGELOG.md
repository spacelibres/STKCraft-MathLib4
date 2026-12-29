# Changes

## 0.1.16 · 2026-12-30

- The scoped bundle now carries 50 claims. Add the inverse and norm
  laws for the velocity-aligned orbital frame and the exact unequal-step
  quadratic secant identity. Check the statements against the Lean
  source and audit both with Lean 4.7.0 and the pinned mathlib revision.
- Consumers must update both the digest and their formula records.
  Earlier consumers retain the 0.1.15 pin. Floating-point behavior and
  sampling error remain open. No package publication.

## 0.1.15 · 2026-12-30

- Package Relative.lean and its LF digest for G2 and F2. Seven Lean 4.7.0
  theorems cover the differentiable range, both axial directions,
  reversal and local velocity projections. Check their order and axioms.
  Model derivatives and finite arithmetic remain outside the proof.
- Additive exports only. Restore the preceding source pin and digest to
  roll back. No runtime or registry changes and no publication.

## 0.1.14 · 2026-12-30

- Export the independent osculating conic source and digest for G2 and F2.
  Consumers keep their own pins. No change to the scoped formula registry.
- Lean 4.7.0 verified seven real identities with the pinned mathlib and
  audited their axioms. Rust checks bind the source and declaration order.
  Floating-point thresholds, angles and state provenance are outside the proofs.
  No publication or runtime changes.

## 0.1.13 · 2026-12-29

- Package the bounded ASCII decimal model and digest. Six theorems
  connect decimal positions and scale to the existing nearest-even
  binary64 certificate, including denominator positivity and uniqueness.
- Lean 4.7.0 checked all six axiom reports, malformed input and range
  controls, and two independent long-token instantiations. Rust checks
  cover source identity, imports and ordered declarations. No runtime
  change, file parser proof, physical validation or publication.

## 0.1.12 · 2026-12-29

- Reuse the packed-word decoder from Scientific.lean to prove the step
  size, strict order and significand parity of finite nonnegative binary64
  encodings. Prove exact integer error scaling, nearest-even selection
  from the available neighbors, uniqueness, existence and the implication
  from a successful two-comparison certificate.
- Export the separate Binary64.lean bytes and digest in the Rust data API.
  Earlier sources and the 48-claim document retain their previous bytes.
  Consumers must verify the imported definitions before the new source.
- Lean 4.7.0 with mathlib4 a45ae63747140c1b2cbad9d46f518015c047047a
  verified all eight reports and ten boundary checks using only the
  existing axiom set. Natural powers are evaluated before the integer
  cast so the checks reduce at default recursion depth.
- The scope excludes negative words, nonfinite results, overflow policy,
  decimal parsing, Rust correspondence and physical accuracy. Existing
  consumers need no data migration. Roll back by retaining the earlier
  dependency pin and omitting the new certificate.

## 0.1.11 · 2026-12-29

- Add PckConstants.lean and a separate source digest. Seven results cover
  arity and positivity, cross-multiplied distances, adjacent comparisons
  on a strictly increasing grid and parity of consecutive indices.
- Audited with Lean 4.7.0 and mathlib4 a45ae63747140c1b2cbad9d46f518015c047047a.
  The reports use only propext, Classical.choice and Quot.sound.
  Finite decoding and the embedding of binary64 in the ordered grid are
  assumptions. The parser, its Rust implementation and kernel contents
  remain outside the proof. All earlier evidence bytes are unchanged.

## 0.1.10 · 2026-12-29

- Add the standalone CkHistory.lean source and digest to the Rust data API.
  Eight results cover ordered search, independent reads, gap midpoints and
  the effect of a changed seconds-per-tick factor on a fixed derivative.
- Audited with Lean 4.7.0 and mathlib4 a45ae63747140c1b2cbad9d46f518015c047047a.
  The reports use only propext, Classical.choice and Quot.sound.
  The proof assumes a deterministic step and complete state reset.
  No proof of the floating-point reader, native cache or Rust implementation.
- Existing artifacts and their digests remain unchanged. No registry release.

## 0.1.9 · 2026-12-29

- Fix the transposed 0.1.7 and 0.1.8 changelog headings found by the host assembly check. Version 0.1.8 added five epoch statements to the seven clock statements from 0.1.7.
- Test that the leading entry matches the Cargo package and that numeric versions decrease strictly. The regression rejected the old order.
- The Rust data API and all proof bytes are unchanged from 0.1.8. Refresh the host revision, package version and changelog digest together. No registry release.

## 0.1.8 · 2026-12-29

- Extend the CK window artifact with five real and integer results for epoch requests. They cover one-segment inversion, separate clock and selection offsets, exact comparisons in a common positive unit, a zero budget and a calibration jump.
- Lean 4.7.0 with mathlib4 `a45ae63747140c1b2cbad9d46f518015c047047a` checked all twelve window reports with only propext, Classical.choice and Quot.sound. No proof of Rust, floating-point clock conversion, segment selection or calibration accuracy.
- Consumers must review and update the independent window pin and theorem list together. Keep 0.1.7 and its pin when reverting. Other proof sources and the 48-claim bundle are unchanged. No tag or registry release.

## 0.1.7 · 2026-12-29

- Expose a separate CK window proof and digest through Rust. Four real identities cover interval selection, exact queries, endpoint perturbations and an affine clock. Three integer results check two CK5 boundary cases against their local grids.
- Match the integer witnesses to binary64 requests in Rust. Lean 4.7.0 with mathlib4 `a45ae63747140c1b2cbad9d46f518015c047047a` reported only propext, Classical.choice and Quot.sound.
- Prior proof sources and the 48-claim document are unchanged. No entire floating-point or CK evaluation proof, runtime dependency, tag or registry release.

## 0.1.6 · 2026-12-29

- Added seven quaternion theorems on real components, including the signed stress family, scaled product and derivative identities, Gram matrix and determinant. The optional source and its digest are available through the Rust library.
- Lean 4.7.0 and mathlib4 `a45ae63747140c1b2cbad9d46f518015c047047a` reported only propext, Classical.choice and Quot.sound. No binary64 or complete CK evaluation proof is claimed.
- No change to the 48-claim formula or CK layout sources. No runtime dependency, tag or registry release.

## 0.1.5 · 2026-12-29

- Added a separate GeoCalc proof source for DAF record offsets, CK directory groups and extents, type 2 record count inversion and type 6 mini-segment ranges. Consumers can pin the exact source via `CK_LAYOUT_LEAN` and `CK_LAYOUT_SHA256`.
- Lean 4.7.0 and mathlib4 at `a45ae63747140c1b2cbad9d46f518015c047047a` checked all seven theorems with only propext, Classical.choice and Quot.sound. Integer premises exclude decoding, physical pointing accuracy and Rust correspondence.
- The original 48-claim bundle and digest stay unchanged. No numerical dependency, tag or registry publication.

## 0.1.4 · 2026-12-29

- Extended `stats.covariance.psd` to all 21 packed binary64 words of a symmetric 6 × 6 matrix. `Stkcraft.covariance_packed64` covers nonfinite rejection, field recovery, unique lower-triangle slots, scaling, sequential updates and both finite verdicts. The previous theorems remain available.
- Lean 4.7.0 checked all 48 claims and their axioms. The other 47 records are unchanged. The executable model and STKCraft 0.1.118's Rust API agreed on 4,762 synthetic cases, including 128 nonfinite inputs. This finite comparison does not prove Rust execution or statistical calibration.
- Consumers must review the new 97,106-byte v1 bundle and refresh their evidence bindings. No runtime dependency or project data change.

## 0.1.3 · 2026-12-29

- The scoped claim for `sensor.fov.conic` now uses `Stkcraft.cone_half_chord`. For real unit directions it recovers the principal angle from the difference or sum chord and covers a zero dot product. The earlier component identity remains available.
- Lean 4.7.0 with the pinned mathlib revision checked all 48 statements and their axioms. The other 47 records remain unchanged. Consumers must review the new 85,720-byte bundle and refresh their local bindings.
- This does not certify binary64 normalization or rounding, pointing, selection of a branch on a computer or comparison with a physical aperture. No runtime dependency or data migration.

## 0.1.2 · 2026-12-28

- Extended `stats.covariance.psd` to finite binary64 fields, including subnormals and signed zeros. The common scale selected from nonzero entries, the empty fallback and all integer pivots preserve the real quadratic-form criterion.
- The scoped v1 format and formula ID stay stable. Review `Stkcraft.covariance_binary64`, pin the new 83,605-byte bundle and regenerate host bindings. Both earlier pivot theorems remain available.
- Lean 4.7.0 with the pinned mathlib revision checked all 48 claims and their axioms. The other 47 statements, scopes and open obligations stayed unchanged. Locked Rust tests, Clippy, a Windows release build and a WASM target check passed.
- Rust field extraction, nonfinite input handling, storage, updates, integer library execution and statistical calibration remain outside the proof.

## 0.1.1 · 2026-12-28

- Extended `stats.covariance.psd` from one pivot to the entire recursion for finite symmetric integer matrices. The proof covers singular matrices and a positive scale on the real quadratic form.
- The formula ID and scoped v1 format stay stable. Consumers must review the new statement, pin the new bundle and regenerate their own bindings. The original pivot lemma remains available.
- Checked all 48 scoped theorems and axioms with Lean 4.7.0 and the pinned mathlib revision. The other 47 statements, scopes and outstanding obligations are unchanged. The 80,345-byte export passed locked Rust tests, Clippy, a Windows release build and a WASM target check.
- Binary64 decoding, the common scale choice, array indexing, in-place execution, integer library implementation and statistical calibration remain open. No runtime model or service changed.

## 0.1.0 · 2026-12-28

- Prepared the first local proof library candidate with the eight STKCraft inputs, 48 scoped claims and a generated 76,230-byte document. The host reviewed them with Lean 4.7.0 and the pinned mathlib revision.
- Added a read-only Rust data interface and source consistency tests. Local Rust tests, Clippy, a Windows release build and a WASM check passed.
- The package is unpublished. Host-side exact output certificates and whole-algorithm refinement obligations are outside this artifact.
