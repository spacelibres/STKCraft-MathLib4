import Mathlib

/-!
Geometric relative state in common orthogonal inertial axes, with no delay.
x,y,z and u,v,w are target minus observer position and velocity. The first
law assumes the latter really is the derivative. The angular identities
assume differentiable local polar charts, with h the planar distance and
r the full distance. No global angular branch or floating arithmetic claim.
-/
namespace Stkcraft.GeoCalc

theorem relative_radius {x y z r : ℝ → ℝ} {t u v w d : ℝ}
    (hx : HasDerivAt x u t) (hy : HasDerivAt y v t)
    (hz : HasDerivAt z w t) (hr : HasDerivAt r d t) (hp : 0 < r t)
    (hs : ∀ s, r s * r s = x s * x s + y s * y s + z s * z s) :
    d = (x t * u + y t * v + z t * w) / r t := by
  have e : (fun s => r s * r s) = (fun s => x s * x s + y s * y s + z s * z s) := funext hs
  have hh := hr.mul hr
  rw [e] at hh
  have eq := hh.unique (((hx.mul hx).add (hy.mul hy)).add (hz.mul hz))
  apply (eq_div_iff hp.ne').mpr
  linarith

theorem relative_axis_positive (z w : ℝ) (hz : 0 < z) :
    z * w / |z| = w := by
  rw [abs_of_pos hz, div_eq_iff hz.ne']
  ring

theorem relative_axis_negative (z w : ℝ) (hz : z < 0) :
    z * w / |z| = -w := by
  rw [abs_of_neg hz, div_eq_iff (neg_pos.mpr hz).ne']
  ring

theorem relative_reverse (x y z u v w r : ℝ) :
    (-x * -u + -y * -v + -z * -w) / r = (x*u + y*v + z*w) / r := by
  ring

/-- The planar polar rate uses the transverse velocity, not total speed. -/
theorem relative_ra (h dh a da : ℝ) (hp : 0 < h) :
    ((h * Real.cos a) * (dh * Real.sin a + h * Real.cos a * da) -
     (h * Real.sin a) * (dh * Real.cos a - h * Real.sin a * da)) / h^2 = da := by
  apply (div_eq_iff (pow_pos hp 2).ne').mpr
  linear_combination h^2 * da * Real.sin_sq_add_cos_sq a

/-- With h=r cos δ and z=r sin δ, this is the signed declination rate. -/
theorem relative_dec (r dr δ dδ : ℝ) (hp : 0 < r) :
    ((r * Real.cos δ) * (dr * Real.sin δ + r * Real.cos δ * dδ) -
     (r * Real.sin δ) * (dr * Real.cos δ - r * Real.sin δ * dδ)) / r^2 = dδ :=
  relative_ra r dr δ dδ hp

/-- Squared speed checked independently of the polar angle convention. -/
theorem relative_speed (x y z u v w h r : ℝ)
    (hh : h^2 = x^2 + y^2) (hr : r^2 = h^2 + z^2) :
    h^2 * r^2 * (u^2+v^2+w^2) =
      h^2 * (x*u+y*v+z*w)^2 + r^2 * (x*v-y*u)^2 +
      (h^2*w-z*(x*u+y*v))^2 := by
  rw [hr, hh]
  ring

end Stkcraft.GeoCalc

#print axioms Stkcraft.GeoCalc.relative_radius
#print axioms Stkcraft.GeoCalc.relative_axis_positive
#print axioms Stkcraft.GeoCalc.relative_axis_negative
#print axioms Stkcraft.GeoCalc.relative_reverse
#print axioms Stkcraft.GeoCalc.relative_ra
#print axioms Stkcraft.GeoCalc.relative_dec
#print axioms Stkcraft.GeoCalc.relative_speed
