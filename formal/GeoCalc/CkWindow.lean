import Mathlib

/-!
CK selection and clock semantics. Window variables are real encoded ticks.
An affine clock claim applies only on a single such clock interval.
The two concrete cases use the binary64 inputs multiplied by 2^55.
The uniform grid is local to the binade containing the exact subtraction.
No theorem assumes a returned packet is the globally nearest observation.
-/
namespace Stkcraft.GeoCalc

theorem ck_window (t r m : ℝ) :
    t - r ≤ m ∧ m ≤ t + r ↔ |m - t| ≤ r := by
  rw [abs_le]
  constructor <;> rintro ⟨a, b⟩ <;> constructor <;> linarith

theorem ck_exact (t m : ℝ) :
    t - 0 ≤ m ∧ m ≤ t + 0 ↔ m = t := by
  rw [ck_window, abs_nonpos_iff, sub_eq_zero]

theorem ck_endpoint_error (t r m lo hi e : ℝ)
    (hl : t - r - e ≤ lo) (hu : hi ≤ t + r + e)
    (hit : lo ≤ m ∧ m ≤ hi) : |m - t| ≤ r + e := by
  rw [abs_le]
  constructor <;> linarith [hit.1, hit.2]

theorem ck_clock_offset (m t rate origin epoch : ℝ) :
    (epoch + (m - origin) * rate) - (epoch + (t - origin) * rate) =
      (m - t) * rate := by
  ring

/-- If the exact lower end lies strictly inside the first half step
after m, the sample at m is the unique nearest grid point. The exact
subtraction from t still exceeds the radius. Ties are excluded. -/
theorem ck_nearest_grid (t r m step : ℤ)
    (pos : 0 < t - r - m) (half : 2 * (t - r - m) < step) :
    r < t - m ∧ ∀ k : ℤ, k ≠ 0 →
      |t - r - m| < |t - r - (m + k * step)| := by
  refine ⟨by linarith, ?_⟩
  intro k hk
  have hs : 0 < step := by linarith
  rw [abs_of_pos pos]
  rcases lt_or_gt_of_ne hk with h | h
  · have hn : k * step < 0 := mul_neg_of_neg_of_pos h hs
    exact lt_of_lt_of_le (by linarith : t - r - m < t - r - (m + k * step)) (le_abs_self _)
  · have hone : (1 : ℤ) ≤ k := by omega
    have hp := mul_le_mul_of_nonneg_right hone hs.le
    exact lt_of_lt_of_le (by linarith : t - r - m < -(t - r - (m + k * step))) (neg_le_abs _)

def lowerWitness (t r m step : ℤ) : Prop :=
  r < t - m ∧ ∀ k : ℤ, k ≠ 0 →
    |t - r - m| < |t - r - (m + k * step)|

theorem ck_lower_260 :
    lowerWitness 9373341904446214144 3602879701896397 9369739024744316928 2048 := by
  unfold lowerWitness
  apply ck_nearest_grid <;> norm_num

theorem ck_lower_6140 :
    lowerWitness 221222668375954358272 3602879701896397 221219065496252448768 32768 := by
  unfold lowerWitness
  apply ck_nearest_grid <;> norm_num

/-- The inverse and forward map use the same affine segment.
This hypothesis is essential when the clock coefficients change. -/
theorem ck_et_inverse (t epoch origin rate : ℝ) (hr : 0 < rate) :
    epoch + ((origin + (t - epoch) / rate) - origin) * rate = t := by
  rw [add_comm origin, add_sub_cancel_right, div_mul_cancel₀ _ hr.ne']
  ring

/-- Separate conversion and selection shifts, both measured in TDB seconds. -/
theorem ck_et_residual (t clock selected : ℝ) :
    selected - t = (clock - t) + (selected - clock) := by
  ring

/-- After decoding each finite value to a common positive unit, compare
the integer difference directly. No subtraction of machine floats is assumed. -/
theorem ck_et_units (a b limit : ℤ) (u : ℝ) (hu : 0 < u) :
    |(a : ℝ) * u - (b : ℝ) * u| ≤ (limit : ℝ) * u ↔ |a - b| ≤ limit := by
  rw [← sub_mul, abs_mul, abs_of_pos hu, mul_le_mul_right hu]
  norm_cast

/-- A zero budget on both conversions forces the hit and the round
trip to agree with the original epoch. -/
theorem ck_et_exact (t clock selected : ℝ) :
    |clock - t| ≤ 0 ∧ |selected - t| ≤ 0 ↔ clock = t ∧ selected = t := by
  simp only [abs_nonpos_iff, sub_eq_zero]

/-- A zero clock tick offset alone cannot certify a time match.
If the inverse crosses into a new calibration after a positive jump,
the forward result can be beyond the entire allowed budget. -/
theorem ck_et_gap (t next tick edge rate budget : ℝ)
    (ht : t + budget < next) (hk : edge ≤ tick) (hr : 0 < rate) :
    budget < |next + (tick - edge) * rate - t| := by
  have h := mul_nonneg (sub_nonneg.mpr hk) hr.le
  exact lt_of_lt_of_le (by linarith : budget < next + (tick - edge) * rate - t) (le_abs_self _)

end Stkcraft.GeoCalc

#print axioms Stkcraft.GeoCalc.ck_window
#print axioms Stkcraft.GeoCalc.ck_exact
#print axioms Stkcraft.GeoCalc.ck_endpoint_error
#print axioms Stkcraft.GeoCalc.ck_clock_offset
#print axioms Stkcraft.GeoCalc.ck_nearest_grid
#print axioms Stkcraft.GeoCalc.ck_lower_260
#print axioms Stkcraft.GeoCalc.ck_lower_6140
#print axioms Stkcraft.GeoCalc.ck_et_inverse
#print axioms Stkcraft.GeoCalc.ck_et_residual
#print axioms Stkcraft.GeoCalc.ck_et_units
#print axioms Stkcraft.GeoCalc.ck_et_exact
#print axioms Stkcraft.GeoCalc.ck_et_gap
