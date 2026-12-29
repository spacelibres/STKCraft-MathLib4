import GeoCalc.Binary64

/-!
Exact nonnegative decimal tokens for the standalone text PCK audit.
Only numeric byte literals are admitted by the caller. The kernel decodes
the decimal token independently of the reported Rust binary64 word.
-/
namespace Stkcraft.GeoCalc

private def step10 (acc digit : ℕ) : ℕ := acc * 10 + digit

-- The first digit has the weight determined by the number that follow.
def positional10 : List ℕ → ℕ
  | [] => 0
  | d :: ds => d * 10^ds.length + positional10 ds

theorem decimal_fold (ds : List ℕ) (seed : ℕ) :
    ds.foldl step10 seed = seed * 10^ds.length + positional10 ds := by
  induction ds generalizing seed with
  | nil => simp [positional10]
  | cons d ds ih =>
    rw [List.foldl_cons, ih, List.length_cons, pow_succ, positional10, step10]
    ring

theorem decimal_append (a b : List ℕ) :
    (a ++ b).foldl step10 0 = positional10 a * 10^b.length + positional10 b := by
  rw [List.foldl_append, decimal_fold a, decimal_fold b]
  simp

-- Exponents are split into numerator and denominator powers. The width
-- of the fractional part includes leading and trailing zeros.
def decimalParts (whole frac : List ℕ) (up down : ℕ) : ℕ × ℕ :=
  ((whole ++ frac).foldl step10 0 * 10^up, 10^(frac.length + down))

theorem decimal_scale (a b : List ℕ) (up down : ℕ) :
    let q := decimalParts a b up down
    (q.1 : ℝ) / q.2 =
      ((positional10 a : ℝ) + (positional10 b : ℝ) / 10^b.length) * 10^up / 10^down := by
  dsimp [decimalParts]
  rw [decimal_append]
  push_cast
  rw [pow_add]
  field_simp

private def isDigit10 (x : ℕ) : Bool := decide (48 ≤ x ∧ x ≤ 57)

private def splitDigits (xs : List ℕ) : List ℕ × List ℕ :=
  ((xs.takeWhile isDigit10).map (fun x => x - 48), xs.dropWhile isDigit10)

private def positiveSignificand (xs : List ℕ) : List ℕ :=
  match xs with
  | 43 :: rest => rest
  | _ => xs

private def exponent10 : List ℕ → Option (ℕ × ℕ)
  | [] => some (0, 0)
  | mark :: tail =>
    if !(mark == 68 || mark == 100 || mark == 69 || mark == 101) then none else
    let (negative, digits) := match tail with
      | 45 :: rest => (true, rest)
      | _ => (false, positiveSignificand tail)
    let (ds, rest) := splitDigits digits
    if ds.isEmpty || !rest.isEmpty then none else
    let e := ds.foldl step10 0
    if e > 400 then none else some (if negative then (0, e) else (e, 0))

def decimalRatio (xs : List ℕ) : Option (ℕ × ℕ) :=
  if xs.length > 128 then none else
  let (whole, tail) := splitDigits (positiveSignificand xs)
  let (frac, suffix) := match tail with
    | 46 :: rest => splitDigits rest
    | _ => ([], tail)
  if whole.isEmpty && frac.isEmpty then none else
  (exponent10 suffix).map (fun exp => decimalParts whole frac exp.1 exp.2)

theorem decimal_denominator (xs : List ℕ) (q : ℕ × ℕ) (h : decimalRatio xs = some q) :
    0 < q.2 := by
  unfold decimalRatio at h
  split at h
  · contradiction
  dsimp only at h
  simp only [ite_eq_iff] at h
  rcases h with ⟨_, bad⟩ | ⟨_, good⟩
  · contradiction
  obtain ⟨p, _, rfl⟩ := Option.map_eq_some.mp good
  exact pow_pos (by decide : 0 < (10:ℕ)) _

-- No positive quantity may be certified as zero. The grid itself cannot
-- decide an overflow to infinity, so restrict to the exact finite range.
def checkDecimal64 (xs : List ℕ) (i : Magnitude64) : Bool :=
  match decimalRatio xs with
  | none => false
  | some q => decide (q.1 ≤ q.2 * ((2^53 - 1) * 2^971) ∧ (q.1 = 0 ↔ i.val = 0)) &&
      check64 q.1 q.2 i

def matchesDecimal64 (xs : List ℕ) (i : Magnitude64) : Prop :=
  ∃ q : ℕ × ℕ, decimalRatio xs = some q ∧ 0 < q.2 ∧
    q.1 ≤ q.2 * ((2^53 - 1) * 2^971) ∧ (q.1 = 0 ↔ i.val = 0) ∧
    nearest64 ((q.1:ℝ) / q.2) i

theorem decimal64_certificate (xs : List ℕ) (i : Magnitude64)
    (ok : checkDecimal64 xs i = true) : matchesDecimal64 xs i := by
  unfold checkDecimal64 at ok
  cases h : decimalRatio xs with
  | none => rw [h] at ok; contradiction
  | some q =>
    rw [h] at ok
    simp only [Bool.and_eq_true, decide_eq_true_eq] at ok
    have hd := decimal_denominator xs q h
    exact ⟨q, h, hd, ok.1.1, ok.1.2, (binary64_certificate q.1 q.2 hd i ok.2).1⟩

theorem decimal64_unique (xs : List ℕ) (i j : Magnitude64)
    (hi : matchesDecimal64 xs i) (hj : matchesDecimal64 xs j) : i = j := by
  obtain ⟨p, h, _, _, _, a⟩ := hi
  obtain ⟨q, h', _, _, _, b⟩ := hj
  have pq : p = q := Option.some.inj (h.symm.trans h')
  subst q
  exact binary64_unique _ i j a b

-- Numeric bytes only. The first two cases denote exactly one.
example : checkDecimal64 [43,48,46,49,68,43,49] ⟨4607182418800017408, by decide⟩ = true := by decide
example : checkDecimal64 [49,48,46,101,45,49] ⟨4607182418800017409, by decide⟩ = false := by decide
example : checkDecimal64 [48,100,48] ⟨0, by decide⟩ = true := by decide
example : checkDecimal64 [49,69,45,52,48,48] ⟨0, by decide⟩ = false := by decide
example : checkDecimal64 [49,69,51,48,57] ⟨9218868437227405311, by decide⟩ = false := by decide
example : decimalRatio [46] = none := by decide
example : decimalRatio [49,68,45,43,49] = none := by decide
example : decimalRatio [49,46,50,46,51] = none := by decide
example : decimalRatio [49,69,52,48,49] = none := by decide
example : decimalRatio [49,69] = none := by decide
example : decimalRatio [45,48] = none := by decide

end Stkcraft.GeoCalc

#print axioms Stkcraft.GeoCalc.decimal_fold
#print axioms Stkcraft.GeoCalc.decimal_append
#print axioms Stkcraft.GeoCalc.decimal_scale
#print axioms Stkcraft.GeoCalc.decimal_denominator
#print axioms Stkcraft.GeoCalc.decimal64_certificate
#print axioms Stkcraft.GeoCalc.decimal64_unique
