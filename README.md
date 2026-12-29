# STKCraft-MathLib4

The 0.1.16 Rust crate packages the STKCraft proof sources and the reviewed
scope of each theorem for offline use. It has no published release. The
[Lean project](formal/lakefile.lean) contains the proof definitions. The
[generated document](evidence/scoped.json) is derived from them. Do not edit the
JSON to change a formula or its scope.

## Orbital frames and sampled rates

In [Scientific.lean](formal/Stkcraft/Scientific.lean), `orbital_ntc`
uses a unit velocity with positive in-track component in a right-handed
RIC basis. The resulting normal points outward and the in-plane rotation
preserves squared length. See the [Relative Motion conventions](https://help.agi.com/stk/Subsystems/dataProviders/Content/html/dataProviders/Relative_Motion.htm).
`sampled_secants` checks the slope of a quadratic on a nonuniform grid
and the curvature terms in both adjacent secants. The proof assumes
positive time steps and does not bound the error on a sampled orbit.

## Relative geometry

[Relative.lean](formal/GeoCalc/Relative.lean) proves the range derivative
for differentiable simultaneous Cartesian states. It checks both axial
signs, endpoint reversal, the local polar rate identities and a speed
decomposition. The angular charts require nonzero projected distance.
Reported model velocities need not differentiate an interpolated position.
The proof does not certify propagation, the angular branch or binary64.

## Osculating elements

[Osculating.lean](formal/GeoCalc/Osculating.lean) checks Lagrange's identity,
the eccentricity vector norm, the relation of eccentricity to specific energy,
the three conic classes and the nonparabolic periapsis equation. Use the same
inertial origin, epoch and positive GM throughout, with positive radius and
nonzero angular momentum. See the [NAIF oscltx specification](https://naif.jpl.nasa.gov/pub/naif/toolkit_docs/C/cspice/oscltx_c.html)
for the state convention. These real identities leave numerical thresholds,
singular angles, propagation and time scaling unverified.

Pin `OSCULATING_LEAN` and `OSCULATING_SHA256`. Check the seven declarations
from `formal/` with `lake env lean -DwarningAsError=true GeoCalc/Osculating.lean`.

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

## ASCII decimal certificates

[Decimal64.lean](formal/GeoCalc/Decimal64.lean) checks a bounded subset of
[NAIF text kernel numbers](https://naif.jpl.nasa.gov/pub/naif/toolkit_docs/C/req/kernel.html).
Each token has at most 128 ASCII bytes, an optional plus, at least one digit
across the two sides of an optional point, and an optional signed E/e or
D/d exponent of magnitude at most 400. Negative significands are excluded.
The model proves positional accumulation, decimal scaling, a positive
denominator and unique nearest-even rounding on the finite nonnegative grid.
The exact input must fit the grid range and only exact zero may round to zero.

Pin `DECIMAL64_LEAN`, its digest `DECIMAL64_SHA256` and the imports independently.
From `formal/`, run `lake build Stkcraft.Scientific`, create the directory
`.lake/build/lib/GeoCalc`, then run
`lake env lean -DwarningAsError=true -R . -o .lake/build/lib/GeoCalc/Binary64.olean GeoCalc/Binary64.lean`
and `lake env lean -DwarningAsError=true GeoCalc/Decimal64.lean`.
Instantiate `decimal64_certificate` with byte literals, a word and `by decide`.
The claim concerns that pair only. File selection, assignments, units,
physical validity and Rust implementation correspondence remain external.

## Finite binary64 rounding

[Binary64.lean](formal/GeoCalc/Binary64.lean) imports the existing packed
word decoder in [Scientific.lean](formal/Stkcraft/Scientific.lean). The
[field layout and nearest-even convention](https://docs.oracle.com/cd/E19957-01/806-3568/ncg_math.html)
determine the sign, exponent, significand and tie rule. The model ranges
from positive zero through the largest positive finite encoding. It includes
subnormal numbers and exponent transitions. No uniform spacing is assumed.

Given natural numbers `n` and `d` with `d > 0`, the exact error of a
candidate is multiplied by `d * 2^1075`. This is an integer comparison
using the same scale for each word. The order and parity proofs justify
checking just the existing neighbors. `binary64_certificate` turns a
successful `check64` into a theorem about the unique nearest-even word
on the finite grid. The theorem also covers the two endpoints. For inputs
above the largest finite value it describes only this grid, never the
decision to overflow to infinity.

Check `BINARY64_LEAN` against an independently reviewed `BINARY64_SHA256`,
and the imported sources against the reviewed formula bundle. In a clean
`formal/` with the pinned Lake packages run `lake build Stkcraft.Scientific`
and `lake env lean -DwarningAsError=true GeoCalc/Binary64.lean`. Audit
all eight axiom reports. Ten exact examples exercise zero, subnormals,
the normal boundary, ties around one and the largest finite value.
The certificate takes integers and a bit pattern. Derivation of those
inputs from decimal text, source authenticity, Rust execution and physical
accuracy remain separate obligations.

## Planetary constants

Compare `PCK_CONSTANTS_LEAN` with an independent pin of `PCK_CONSTANTS_SHA256`.
From `formal/`, run `lake env lean -DwarningAsError=true GeoCalc/PckConstants.lean`
and check the seven axiom reports. The check uses one positive GM and three
positive axes in source order. The distance lemma supports exact rational
controls with positive denominators. The nearest-point result requires an
ordered grid and both neighboring values. Ties require a separate check
of the even index. The Rust decimal parser and the correspondence between
indices and binary64 encoding are outside this proof. The separate binary64
result above supplies the grid and parity for finite nonnegative words.

## Independent CK queries

Verify `CK_HISTORY_LEAN` against an independent pin of `CK_HISTORY_SHA256`.
From `formal/`, run `lake env lean -DwarningAsError=true GeoCalc/CkHistory.lean`
and audit all eight reports. See the [type 6 format](https://naif.jpl.nasa.gov/pub/naif/toolkit_docs/C/req/ck.html)
and [CKGPAV](https://naif.jpl.nasa.gov/pub/naif/toolkit_docs/C/cspice/ckgpav_c.html).

An ordered probe distinguishes a miss from a terminal result, including an
error. At fixed inputs and fixed evaluation policy, resetting both histories
for each query makes reversal commute with evaluation. The proof permits
state transitions within one query. It makes no such promise for a batch
that deliberately carries state between calls.

The real midpoint comparison assigns a gap tie to the earlier endpoint.
For a fixed subtype 1 derivative product, a change in positive seconds per
tick changes every nonzero angular rate component. The result does not
apply when interpolation itself changes with the rate. It cannot attest
clock calibration, packet selection, binary64 results or Rust code.

## CK selection windows

Check `CK_WINDOW_LEAN` against an independent pin of `CK_WINDOW_SHA256`.
From `formal/`, run `lake env lean -DwarningAsError=true GeoCalc/CkWindow.lean`
and audit all twelve reports. [NAIF CKGP](https://naif.jpl.nasa.gov/pub/naif/toolkit_docs/C/cspice/ckgp_c.html)
distinguishes the requested time from the returned clock. A constant-rate
clock model applies only within its own coefficient interval.

[NAIF SCE2C](https://naif.jpl.nasa.gov/pub/naif/toolkit_docs/C/cspice/sce2c_c.html)
converts ET to continuous ticks. Compare both the time obtained from those
ticks and the actual CK epoch to the original ET. In `ck_et_units` the unit
can be 2⁻¹⁰⁷⁴ second for finite binary64 inputs. The integer comparison assumes
correct decoding. The inverse identity applies only within one affine
segment of the parallel scale, without a TT to TDB conversion.

The Rust test decodes the binary64 inputs of two CK5 boundary cases in units
of 2⁻⁵⁵. For requests 260.1625 and 6140.1625 with a tolerance of 0.1 tick,
the exact differences exceed the encoded tolerance by 819 and 13,107 such
units. Yet the rounded lower endpoints are the returned ticks. Lean proves
strict nearest-grid selection on the local uniform grids and the inequalities
on those integers. This leaves binary64 decoding, the general rounding
implementation, segment priority and physical accuracy outside the proof.

## Quaternion scaling

Use `QUATERNION_LEAN` and an independent pin for `QUATERNION_SHA256`.
Run `lake env lean -DwarningAsError=true GeoCalc/Quaternion.lean` from
`formal/` and inspect the seven axiom reports. The real-number model uses
the scalar-first [NAIF Q2M](https://naif.jpl.nasa.gov/pub/naif/toolkit_docs/C/cspice/q2m_c.html)
convention. The four components share a positive divisor. The projected
derivative uses the same divisor as the quaternion. Gram and determinant
identities apply to the numerator before division by the positive squared
length. See [the formal statements](formal/GeoCalc/Quaternion.lean).
These checks do not certify floating-point arithmetic, interpolation,
kernel validity, angular velocity or the Rust implementation.

## GeoCalc CK layout

[CkLayout.lean](formal/GeoCalc/CkLayout.lean) is a separate input for the
GeoCalc reader. It follows the [DAF record convention](https://naif.jpl.nasa.gov/pub/naif/toolkit_docs/C/req/daf.html)
and [CK segment layouts](https://naif.jpl.nasa.gov/pub/naif/toolkit_docs/C/req/ck.html).
After checking the revision and the SHA-256 of `CK_LAYOUT_LEAN`, run
`lake env lean -DwarningAsError=true GeoCalc/CkLayout.lean` in `formal/`.
Verify the seven printed axiom lists against propext, Classical.choice
and Quot.sound. The original v1 JSON carries only the host's eight source
files. Its offline check does not cover this separate input.

The natural-number model assumes validated integer controls and matching
physical lengths. It covers record bounds, packet offsets, the CK2 count,
group selection and CK6 tail and pointer arithmetic. It excludes binary
decoding, generic packet semantics, time conversion, interpolation,
rotation accuracy and the correspondence of any program to these statements.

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

## Direction angles

For two simultaneous unit directions in one orthonormal frame,
`Stkcraft.cone_half_chord` identifies the signed dot product branch,
the lengths of the shorter chords and the principal angle in radians.
It includes the aligned, orthogonal and opposite cases.
See [NAIF VSEP](https://naif.jpl.nasa.gov/pub/naif/toolkit_docs/C/cspice/vsep_c.html)
for the geometric convention. There is no assumption that a Rust vector
has been normalized correctly. Proving that step, binary64 branch
selection, transcendental evaluation and the final aperture test remains
separate. The earlier `Stkcraft.cone_components` lemma remains available.

## Covariance check

For `stats.covariance.psd`, `Stkcraft.covariance_packed64` starts with 21
raw binary64 words. They encode the lower triangle of a symmetric 6 × 6
matrix, row by row, with the diagonal last in each row. Each word occupies
exactly one slot. The [binary64 encoding](https://docs.oracle.com/cd/E19957-01/806-3568/ncg_math.html)
follows Table 2-4 of the Numerical Computation Guide.

The executable Lean model `Stkcraft.packedVerdict` returns `none` exactly
when a word has exponent field 2047, even if a different entry would fail
a pivot check. For finite inputs it returns `some true` exactly when the
real quadratic form is nonnegative for every vector, and `some false`
otherwise. Both signed zeros represent zero. Subnormals share the scale
of the smallest normal without its leading unit. The common base is the
minimum effective exponent of nonzero entries, or 1 when all are zero.

The proof relates sequential lower-triangle updates to the exact integer
pivots of `covariance_binary64`, including singular blocks. Consumers must
still verify Rust bit access, traversal, mutation, integer library and
compiler behavior. The result gives no assurance of statistical calibration.

The 50 scoped claims prove only the stated propositions. Read each `remaining`
field before applying it. They do not certify complete Rust algorithms, input
quality, numerical precision or product compatibility. See [NOTICE](NOTICE)
for provenance and licensing.
