import Mathlib

/-!
Scalar-first real quaternion products used by CK and fixed frames.
The denominator is the squared length. The Gram and determinant checks
are on the unnormalised numerator, so they also apply after division
by a positive squared length. No assumption about decoding, rounding
or the accuracy of an interpolated packet is made.
-/
namespace Stkcraft.GeoCalc

def qLen (w x y z : ℝ) : ℝ := w^2 + x^2 + y^2 + z^2

/-- A power-of-two scale can put the leading magnitude in [1, 2).
    Only the inequalities on the resulting components are assumed here. -/
theorem q_scale_bounds (w x y z : ℝ)
    (hw : |w| < 2) (hx : |x| < 2) (hy : |y| < 2) (hz : |z| < 2)
    (h : 1 ≤ |w| ∨ 1 ≤ |x| ∨ 1 ≤ |y| ∨ 1 ≤ |z|) :
    1 ≤ qLen w x y z ∧ qLen w x y z < 16 := by
  have lower : ∀ a : ℝ, 1 ≤ |a| → 1 ≤ a^2 := by
    intro a ha
    nlinarith [sq_abs a]
  have upper : ∀ a : ℝ, |a| < 2 → a^2 < 4 := by
    intro a ha
    nlinarith [sq_abs a, abs_nonneg a]
  unfold qLen
  constructor
  · rcases h with h|h|h|h <;>
      nlinarith [lower _ h, sq_nonneg w, sq_nonneg x, sq_nonneg y, sq_nonneg z]
  · linarith [upper _ hw, upper _ hx, upper _ hy, upper _ hz]

theorem q_len_scale (w x y z s : ℝ) :
    qLen (w/s) (x/s) (y/s) (z/s) = qLen w x y z / s^2 := by
  unfold qLen
  ring

/-- Every diagonal and off-diagonal normalized product has this form.
    a and b may also be equal. -/
theorem q_product_scale (a b n s : ℝ) (hn : 0 < n) (hs : 0 < s) :
    (a / s) * (b / s) / (n / s^2) = a*b/n := by
  field_simp
  ring

def qA (w x y z : ℝ) := qLen w x y z - 2*(y^2 + z^2)
def qB (w x y z : ℝ) := 2*(x*y - w*z)
def qC (w x y z : ℝ) := 2*(x*z + w*y)
def qD (w x y z : ℝ) := 2*(x*y + w*z)
def qE (w x y z : ℝ) := qLen w x y z - 2*(x^2 + z^2)
def qF (w x y z : ℝ) := 2*(y*z - w*x)
def qG (w x y z : ℝ) := 2*(x*z - w*y)
def qH (w x y z : ℝ) := 2*(y*z + w*x)
def qI (w x y z : ℝ) := qLen w x y z - 2*(x^2 + y^2)

theorem q_gram (w x y z : ℝ) :
    let a := qA w x y z
    let b := qB w x y z
    let c := qC w x y z
    let d := qD w x y z
    let e := qE w x y z
    let f := qF w x y z
    let g := qG w x y z
    let h := qH w x y z
    let i := qI w x y z
    let n := qLen w x y z
    a^2+b^2+c^2 = n^2 ∧ d^2+e^2+f^2 = n^2 ∧ g^2+h^2+i^2 = n^2 ∧
    a*d+b*e+c*f = 0 ∧ a*g+b*h+c*i = 0 ∧ d*g+e*h+f*i = 0 := by
  dsimp [qA, qB, qC, qD, qE, qF, qG, qH, qI, qLen]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> ring

theorem q_det (w x y z : ℝ) :
    let a := qA w x y z
    let b := qB w x y z
    let c := qC w x y z
    let d := qD w x y z
    let e := qE w x y z
    let f := qF w x y z
    let g := qG w x y z
    let h := qH w x y z
    let i := qI w x y z
    a*(e*i-f*h) - b*(d*i-f*g) + c*(d*h-e*g) = (qLen w x y z)^3 := by
  dsimp [qA, qB, qC, qD, qE, qF, qG, qH, qI, qLen]
  ring

/-- One component of the projected derivative. q is unit length,
    d is a raw derivative component and p the dot product with the unit
    quaternion. Both d and p must use the same scale as the length m. -/
theorem q_rate_scale (q d p m s : ℝ) (hm : 0 < m) (hs : 0 < s) :
    (d/s)/(m/s) - ((p/s)/(m/s))*q = d/m - (p/m)*q := by
  field_simp

theorem q_stress (t : ℝ) (ht : t ≠ 0) :
    let n := qLen t (-t) t (-t)
    0 < n ∧ qA t (-t) t (-t) = 0 ∧ qB t (-t) t (-t) = 0 ∧ qC t (-t) t (-t) = n ∧
    qD t (-t) t (-t) = -n ∧ qE t (-t) t (-t) = 0 ∧ qF t (-t) t (-t) = 0 ∧
    qG t (-t) t (-t) = 0 ∧ qH t (-t) t (-t) = -n ∧ qI t (-t) t (-t) = 0 := by
  dsimp [qA, qB, qC, qD, qE, qF, qG, qH, qI, qLen]
  refine ⟨by positivity, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> ring

end Stkcraft.GeoCalc

#print axioms Stkcraft.GeoCalc.q_scale_bounds
#print axioms Stkcraft.GeoCalc.q_len_scale
#print axioms Stkcraft.GeoCalc.q_product_scale
#print axioms Stkcraft.GeoCalc.q_gram
#print axioms Stkcraft.GeoCalc.q_det
#print axioms Stkcraft.GeoCalc.q_rate_scale
#print axioms Stkcraft.GeoCalc.q_stress
