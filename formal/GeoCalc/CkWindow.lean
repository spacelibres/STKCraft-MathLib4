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

end Stkcraft.GeoCalc

#print axioms Stkcraft.GeoCalc.ck_window
#print axioms Stkcraft.GeoCalc.ck_exact
#print axioms Stkcraft.GeoCalc.ck_endpoint_error
#print axioms Stkcraft.GeoCalc.ck_clock_offset
#print axioms Stkcraft.GeoCalc.ck_nearest_grid
#print axioms Stkcraft.GeoCalc.ck_lower_260
#print axioms Stkcraft.GeoCalc.ck_lower_6140
