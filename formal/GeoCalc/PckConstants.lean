import Mathlib

/-!
Standalone planetary constants. Values in the mathematical model have
already passed finite decoding. Missing, invalid and valid remain distinct.
For rounding, index a strictly increasing list of representable values by
natural numbers. No uniform spacing at a binade boundary is assumed.
-/
namespace Stkcraft.GeoCalc

def pckCheck (arity : ℕ) (xs : List ℝ) : Prop :=
  xs.length = arity ∧ ∀ x ∈ xs, 0 < x

theorem pck_gm (x : ℝ) : pckCheck 1 [x] ↔ 0 < x := by
  simp [pckCheck]

theorem pck_radii (x y z : ℝ) :
    pckCheck 3 [x, y, z] ↔ 0 < x ∧ 0 < y ∧ 0 < z := by
  simp [pckCheck, and_assoc]

theorem pck_wrong_arity (n : ℕ) (xs : List ℝ) (h : xs.length ≠ n) :
    ¬ pckCheck n xs := by
  exact fun ok => h ok.1

theorem pck_not_positive (n : ℕ) (xs : List ℝ) (x : ℝ)
    (hx : x ∈ xs) (h : x ≤ 0) : ¬ pckCheck n xs := by
  exact fun ok => (not_lt_of_ge h) (ok.2 x hx)

-- Numerator/denominator and mantissa/binary denominator are integers.
-- The common scale preserves every ordering of absolute errors.
theorem pck_distance (n d m b : ℝ) (hd : 0 < d) (hb : 0 < b) :
    |n / d - m / b| * (d * b) = |n * b - m * d| := by
  rw [← abs_of_pos (mul_pos hd hb), ← abs_mul]
  congr 1
  field_simp
  ring

-- No equal-spacing assumption. Only adjacent representable values
-- need to be compared, even when exponents differ.
theorem pck_nearest (f : ℕ → ℝ) (hf : StrictMono f) (x : ℝ) (i : ℕ)
    (lo : |x - f (i + 1)| ≤ |x - f i|)
    (hi : |x - f (i + 1)| ≤ |x - f (i + 2)|) (j : ℕ) :
    |x - f (i + 1)| ≤ |x - f j| := by
  rcases lt_trichotomy j (i+1) with h | h | h
  · have hj : f j ≤ f i := hf.monotone (by omega)
    have hl : f i < f (i+1) := hf (by omega)
    have hx : f i ≤ x := by
      by_contra! bad
      rw [abs_of_neg (sub_neg.mpr bad), abs_of_neg (sub_neg.mpr (bad.trans hl))] at lo
      linarith
    exact lo.trans (by rw [abs_of_nonneg (sub_nonneg.mpr hx),
      abs_of_nonneg (sub_nonneg.mpr (hj.trans hx))]; linarith)
  · rw [h]
  · have hj : f (i+2) ≤ f j := hf.monotone (by omega)
    have hh : f (i+1) < f (i+2) := hf (by omega)
    have hx : x ≤ f (i+2) := by
      by_contra! bad
      rw [abs_of_pos (sub_pos.mpr bad), abs_of_pos (sub_pos.mpr (hh.trans bad))] at hi
      linarith
    exact hi.trans (by rw [abs_of_nonpos (sub_nonpos.mpr hx),
      abs_of_nonpos (sub_nonpos.mpr (hx.trans hj))]; linarith)

theorem pck_even_neighbor (n : ℕ) :
    (n % 2 = 0 ↔ (n+1) % 2 ≠ 0) := by
  omega

end Stkcraft.GeoCalc

#print axioms Stkcraft.GeoCalc.pck_gm
#print axioms Stkcraft.GeoCalc.pck_radii
#print axioms Stkcraft.GeoCalc.pck_wrong_arity
#print axioms Stkcraft.GeoCalc.pck_not_positive
#print axioms Stkcraft.GeoCalc.pck_distance
#print axioms Stkcraft.GeoCalc.pck_nearest
#print axioms Stkcraft.GeoCalc.pck_even_neighbor
