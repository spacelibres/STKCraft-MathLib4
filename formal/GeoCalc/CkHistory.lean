import Mathlib

/-!
Independent CK reads. Segments are listed in search order. A probe returns
none only for a miss. Hits and terminal errors are both resolved replies.
Each request holds one state for its entire scan, including any transitions
between type 6 mini-segments. Only the next request starts over.
-/
namespace Stkcraft.GeoCalc

variable {S R Q C : Type}

def ckScan (probe : S → Option R) : List S → Option R
  | [] => none
  | s :: tail =>
    match probe s with
    | none => ckScan probe tail
    | some r => some r

theorem ck_scan_miss (probe : S → Option R) (xs : List S) :
    ckScan probe xs = none ↔ ∀ s ∈ xs, probe s = none := by
  induction xs with
  | nil => simp [ckScan]
  | cons s xs ih =>
    cases h : probe s <;> simp [ckScan, h, ih]

theorem ck_scan_priority (probe : S → Option R) (before after : List S)
    (s : S) (r : R) (hm : ∀ t ∈ before, probe t = none)
    (hr : probe s = some r) :
    ckScan probe (before ++ s :: after) = some r := by
  induction before with
  | nil => simp [ckScan, hr]
  | cons x xs ih =>
    have hx := hm x (by simp)
    have ht : ∀ t ∈ xs, probe t = none := fun t h => hm t (by simp [h])
    simpa [ckScan, hx] using ih ht

def ckBatch (step : C → Q → R × C) (reset : C → C) : C → List Q → List R
  | _, [] => []
  | old, q :: qs =>
    let out := step (reset old) q
    out.1 :: ckBatch step reset out.2 qs

/-- State C represents both the segment and mini-segment search histories.
    The step is deterministic at fixed bytes, configuration and query. -/
theorem ck_batch_reset (step : C → Q → R × C) (empty old : C) (qs : List Q) :
    ckBatch step (fun _ => empty) old qs = qs.map (fun q => (step empty q).1) := by
  induction qs generalizing old with
  | nil => rfl
  | cons q qs ih => simp [ckBatch, ih]

theorem ck_batch_reverse (step : C → Q → R × C) (empty old other : C) (qs : List Q) :
    ckBatch step (fun _ => empty) other qs.reverse =
    (ckBatch step (fun _ => empty) old qs).reverse := by
  simp [ck_batch_reset, List.map_reverse]

/-- Two admissible gap edges, in encoded ticks. At the midpoint take the
    earlier endpoint. Neither theorem asserts availability outside the search. -/
theorem ck_gap_earlier (a b t : ℝ) (ha : a ≤ t) (hb : t ≤ b) :
    t - a ≤ (b - a) / 2 ↔ |t - a| ≤ |t - b| := by
  rw [abs_of_nonneg (sub_nonneg.mpr ha), abs_of_nonpos (sub_nonpos.mpr hb)]
  constructor <;> intro h <;> linarith

theorem ck_gap_later (a b t : ℝ) (ha : a ≤ t) (hb : t ≤ b) :
    (b - a) / 2 < t - a ↔ |t - b| < |t - a| := by
  exact (not_le.symm.trans (ck_gap_earlier a b t ha hb).not).trans not_le

/-- For a fixed subtype 1 quaternion window v is one component of the
    projected quaternion product per tick. Rates a and b are seconds/tick.
    This scaling law excludes windows whose interpolation itself uses rate. -/
theorem ck_rate_change (v a b : ℝ) (ha : 0 < a) (hb : 0 < b) :
    (1 / b) * (-2 * v) - (1 / a) * (-2 * v) = 2 * v * (b - a) / (a * b) := by
  field_simp
  ring

theorem ck_rate_agree (v a b : ℝ) (ha : 0 < a) (hb : 0 < b) :
    (1 / b) * (-2 * v) = (1 / a) * (-2 * v) ↔ v = 0 ∨ b = a := by
  rw [← sub_eq_zero, ck_rate_change v a b ha hb]
  simp [div_eq_zero_iff, ne_of_gt ha, ne_of_gt hb, sub_eq_zero]

end Stkcraft.GeoCalc

#print axioms Stkcraft.GeoCalc.ck_scan_miss
#print axioms Stkcraft.GeoCalc.ck_scan_priority
#print axioms Stkcraft.GeoCalc.ck_batch_reset
#print axioms Stkcraft.GeoCalc.ck_batch_reverse
#print axioms Stkcraft.GeoCalc.ck_gap_earlier
#print axioms Stkcraft.GeoCalc.ck_gap_later
#print axioms Stkcraft.GeoCalc.ck_rate_change
#print axioms Stkcraft.GeoCalc.ck_rate_agree
