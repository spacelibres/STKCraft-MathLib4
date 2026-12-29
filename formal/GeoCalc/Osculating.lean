import Mathlib

/-!
Algebraic checks for osculating elements relative to the central body.
The state has inertial axes, r > 0 is its distance, v2 the squared speed,
d the position-velocity dot product and μ > 0 the selected two-body GM.
The proofs use exact reals. They make no claim about angle recovery,
finite arithmetic, singularity tolerances or the accuracy of the input.
-/
namespace Stkcraft.GeoCalc

theorem osc_momentum (x y z u v w : ℝ) :
    (y*w-z*v)^2 + (z*u-x*w)^2 + (x*v-y*u)^2 =
    (x^2+y^2+z^2)*(u^2+v^2+w^2) - (x*u+y*v+z*w)^2 := by
  ring

/-- Squared norm of the eccentricity numerator, before division by GM. -/
theorem osc_eccentricity (x y z u v w t d : ℝ) :
    (t*x-d*u)^2 + (t*y-d*v)^2 + (t*z-d*w)^2 =
    t^2*(x^2+y^2+z^2) - 2*t*d*(x*u+y*v+z*w) + d^2*(u^2+v^2+w^2) := by
  ring

/-- Twice the specific energy is v2 - 2μ/r. -/
theorem osc_eccentricity_energy (r v2 d μ : ℝ) (hr : 0 < r) (hm : 0 < μ) :
    (((v2-μ/r)^2*r^2 - 2*(v2-μ/r)*d^2 + d^2*v2) / μ^2) - 1 =
    (v2-2*μ/r)*(r^2*v2-d^2) / μ^2 := by
  field_simp
  ring

theorem osc_ellipse (e k h2 μ : ℝ) (he : 0 ≤ e) (hh : 0 < h2) (hm : 0 < μ)
    (bind : e^2-1 = k*h2/μ^2) : e < 1 ↔ k < 0 := by
  have h : e^2-1 < 0 ↔ k < 0 := by
    rw [bind, div_lt_iff (by positivity : 0 < μ^2), zero_mul]
    simpa only [zero_mul] using (mul_lt_mul_right hh : k*h2 < 0*h2 ↔ k < 0)
  exact Iff.trans (by constructor <;> intro ha <;> nlinarith) h

theorem osc_parabola (e k h2 μ : ℝ) (he : 0 ≤ e) (hh : 0 < h2) (hm : 0 < μ)
    (bind : e^2-1 = k*h2/μ^2) : e = 1 ↔ k = 0 := by
  have h : e^2-1 = 0 ↔ k = 0 := by
    rw [bind, div_eq_zero_iff, mul_eq_zero]
    simp [ne_of_gt hh, ne_of_gt hm]
  exact Iff.trans (by constructor <;> intro ha <;> nlinarith) h

theorem osc_hyperbola (e k h2 μ : ℝ) (he : 0 ≤ e) (hh : 0 < h2) (hm : 0 < μ)
    (bind : e^2-1 = k*h2/μ^2) : 1 < e ↔ 0 < k := by
  have h : 0 < e^2-1 ↔ 0 < k := by
    rw [bind, div_pos_iff_of_pos_right (by positivity : 0 < μ^2), mul_pos_iff_of_pos_right hh]
  exact Iff.trans (by constructor <;> intro ha <;> nlinarith) h

theorem osc_periapsis (e k h2 μ : ℝ) (he : 0 ≤ e) (hh : 0 < h2) (hm : 0 < μ)
    (hk : k ≠ 0) (bind : e^2-1 = k*h2/μ^2) :
    0 < h2/μ/(e+1) ∧ h2/μ/(e+1) = (-μ/k)*(1-e) := by
  constructor
  · positivity
  · have h := (eq_div_iff (by positivity : μ^2 ≠ 0)).mp bind
    field_simp
    nlinarith

end Stkcraft.GeoCalc

#print axioms Stkcraft.GeoCalc.osc_momentum
#print axioms Stkcraft.GeoCalc.osc_eccentricity
#print axioms Stkcraft.GeoCalc.osc_eccentricity_energy
#print axioms Stkcraft.GeoCalc.osc_ellipse
#print axioms Stkcraft.GeoCalc.osc_parabola
#print axioms Stkcraft.GeoCalc.osc_hyperbola
#print axioms Stkcraft.GeoCalc.osc_periapsis
