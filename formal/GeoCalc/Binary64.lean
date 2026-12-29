import Stkcraft.Scientific

/-!
Nonnegative finite binary64 encodings, including positive zero. The upper
bound is the first word with a reserved exponent. Use the packed decoder
shared with the covariance proofs. The metric is exact real distance.
-/
namespace Stkcraft.GeoCalc

abbrev Magnitude64 := Fin (2047 * 2^52)

namespace Magnitude64

def bits (i : Magnitude64) : Fin (2^64) :=
  ⟨i.val, lt_trans i.isLt (by decide)⟩

def word (i : Magnitude64) : CovarianceWord :=
  packedWord i.bits (by
    rw [packed_exponent]
    change i.val / 2^52 % 2048 ≠ 2047
    have h := i.isLt
    norm_num at *
    omega)

noncomputable def real (i : Magnitude64) : ℝ := i.word.value

private theorem positiveSign (i : Magnitude64) : i.word.negative = false := by
  have h := i.isLt
  simp only [word, packedWord, bits, Nat.shiftRight_eq_div_pow, decide_eq_false_iff_not]
  norm_num at *
  omega

private theorem fields (i : Magnitude64) :
    2^52 * i.word.exponent.val + i.word.fraction.val = i.val := by
  have h : i.word.reassemble = i.val := packed_reassemble i.bits _
  simpa [CovarianceWord.reassemble, positiveSign] using h

private theorem significant (i : Magnitude64) :
    i.word.coefficient = (i.word.fraction.val:ℤ) +
      if i.word.exponent.val = 0 then 0 else (2:ℤ)^52 := by
  simp [CovarianceWord.coefficient, positiveSign]

private theorem scaled (w : CovarianceWord) :
    w.value = (w.coefficient:ℝ) * 2^w.power / 2^1075 := by
  unfold CovarianceWord.value CovarianceWord.coefficient
  split_ifs <;> push_cast <;> ring

private theorem progression (i j : Magnitude64) (h : j.val = i.val + 1) :
    (j.word.power = i.word.power ∧ j.word.coefficient = i.word.coefficient + 1) ∨
    (j.word.power = i.word.power + 1 ∧ 2 * j.word.coefficient = i.word.coefficient + 1) := by
  have fi := fields i
  have fj := fields j
  have li := i.word.fraction.isLt
  have lj := j.word.fraction.isLt
  rw [significant, significant]
  unfold CovarianceWord.power
  split_ifs <;> norm_num at * <;> omega

end Magnitude64

open Magnitude64

-- The gap to the next number uses the lower exponent, including across
-- a power of two. Exponents zero and one have the same absolute spacing.
theorem binary64_step (i j : Magnitude64) (h : j.val = i.val + 1) :
    j.real = i.real + (2:ℝ)^i.word.power / 2^1075 := by
  unfold Magnitude64.real
  rw [scaled, scaled]
  rcases progression i j h with ⟨hp, hc⟩ | ⟨hp, hc⟩
  · rw [hp, hc]
    push_cast
    ring
  · have h' : 2 * (j.word.coefficient:ℝ) = i.word.coefficient + 1 := by
      exact_mod_cast hc
    rw [hp, pow_succ]
    linear_combination (2:ℝ)^i.word.power / 2^1075 * h'

theorem binary64_order : StrictMono Magnitude64.real := by
  -- Fin.strictMono_iff_lt_succ needs the predecessor as a numeral.
  -- The type checks that its successor is exactly 2047 * 2^52.
  apply (Fin.strictMono_iff_lt_succ (n := 9218868437227405311)).2
  intro i
  rw [binary64_step i.castSucc i.succ rfl]
  exact lt_add_of_pos_right _ (by positivity)

theorem binary64_parity (i : Magnitude64) :
    i.word.coefficient % 2 = (i.val % 2 : ℕ) := by
  have hf := fields i
  rw [significant]
  split_ifs <;> norm_num at * <;> omega

-- Compare a rational n/d to the decoded word with integers alone. The
-- multiplier is the same for every candidate, including subnormals.
def binary64Error (n d : ℕ) (i : Magnitude64) : ℤ :=
  -- Nat powers let the kernel reduce the numeral directly before coercion.
  |(n:ℤ) * ((2^1075 : ℕ) : ℤ) - i.word.coefficient * ((2^i.word.power : ℕ) : ℤ) * d|

theorem binary64_distance (n d : ℕ) (hd : 0 < d) (i : Magnitude64) :
    |(n:ℝ) / d - i.real| * ((d:ℝ) * 2^1075) = (binary64Error n d i : ℝ) := by
  rw [Magnitude64.real, scaled, binary64Error, ← abs_of_pos (show 0 < (d:ℝ) * 2^1075 by positivity),
    ← abs_mul]
  push_cast
  congr 1
  field_simp
  ring

-- The missing neighbor at an endpoint imposes no test. This is a finite
-- grid comparison, with no decision about overflow to infinity.
def adjacent64 (i j : Magnitude64) : Prop :=
  i.val + 1 = j.val ∨ j.val + 1 = i.val

def accepts64 (n d : ℕ) (i : Magnitude64) : Prop :=
  ∀ j, adjacent64 i j →
    binary64Error n d i ≤ binary64Error n d j ∧
    (binary64Error n d i = binary64Error n d j → i.val % 2 = 0)

def nearest64 (x : ℝ) (i : Magnitude64) : Prop :=
  ∀ j : Magnitude64, j ≠ i →
    |x - i.real| ≤ |x - j.real| ∧
    (|x - i.real| = |x - j.real| → i.word.coefficient % 2 = 0)

private theorem farther {x a b c : ℝ} (hab : a < b) (hbc : b < c)
    (h : |x - a| ≤ |x - b|) : |x - a| < |x - c| := by
  have hx : x ≤ b := by
    by_contra! bad
    rw [abs_of_pos (sub_pos.mpr (hab.trans bad)), abs_of_pos (sub_pos.mpr bad)] at h
    linarith
  apply lt_of_le_of_lt h
  rw [abs_of_nonpos (sub_nonpos.mpr hx), abs_of_nonpos (sub_nonpos.mpr (hx.trans hbc.le))]
  linarith

private theorem strictFar {x : ℝ} {i j : Magnitude64}
    (h : ∀ k, adjacent64 i k → |x - i.real| ≤ |x - k.real|)
    (ne : j ≠ i) (far : ¬ adjacent64 i j) : |x - i.real| < |x - j.real| := by
  have v : j.val ≠ i.val := fun e => ne (Fin.ext e)
  unfold adjacent64 at far
  rcases lt_or_gt_of_ne v with lt | gt
  · let k : Magnitude64 := ⟨i.val - 1, lt_of_le_of_lt (Nat.sub_le _ _) i.isLt⟩
    have low : j.val < k.val := by dsimp [k]; omega
    have high : k.val + 1 = i.val := by dsimp [k]; omega
    have hki : k < i := show k.val < i.val by omega
    have hjk : j < k := low
    have ht := farther (x := -x) (neg_lt_neg (binary64_order hki))
      (neg_lt_neg (binary64_order hjk))
    simp only [neg_sub_neg, abs_sub_comm i.real, abs_sub_comm j.real, abs_sub_comm k.real] at ht
    exact ht (h k (Or.inr high))
  · have next : i.val + 1 < j.val := by omega
    let k : Magnitude64 := ⟨i.val + 1, next.trans j.isLt⟩
    have hik : i < k := Nat.lt_succ_self i.val
    have hkj : k < j := next
    exact farther (binary64_order hik) (binary64_order hkj) (h k (Or.inl rfl))

theorem binary64_rounding (n d : ℕ) (hd : 0 < d) (i : Magnitude64) :
    accepts64 n d i ↔ nearest64 ((n:ℝ) / d) i := by
  have adjacent (j : Magnitude64) :
      (binary64Error n d i ≤ binary64Error n d j ∧
       (binary64Error n d i = binary64Error n d j → i.val % 2 = 0)) ↔
      (|(n:ℝ) / d - i.real| ≤ |(n:ℝ) / d - j.real| ∧
       (|(n:ℝ) / d - i.real| = |(n:ℝ) / d - j.real| → i.word.coefficient % 2 = 0)) := by
    have scale : (0:ℝ) < (d:ℝ) * 2^1075 := by positivity
    rw [← mul_le_mul_right scale, ← mul_left_inj' scale.ne', binary64_distance n d hd i,
      binary64_distance n d hd j, binary64_parity]
    norm_cast
  constructor
  · intro accepted j ne
    by_cases h : adjacent64 i j
    · exact (adjacent j).mp (accepted j h)
    have strict := strictFar (fun k hk => ((adjacent k).mp (accepted k hk)).1) ne h
    exact ⟨strict.le, fun eq => (strict.ne eq).elim⟩
  · intro best j h
    apply (adjacent j).mpr
    apply best
    intro eq
    subst j
    unfold adjacent64 at h
    omega

theorem binary64_unique (x : ℝ) (i j : Magnitude64) (a : nearest64 x i) (b : nearest64 x j) :
    i = j := by
  by_contra ne
  have ai := a j (Ne.symm ne)
  have bj := b i ne
  have eq := le_antisymm ai.1 bj.1
  have adj : adjacent64 i j := by
    by_contra far
    apply (strictFar (x := x) (i := i) (j := j) ?_ (Ne.symm ne) far).ne eq
    intro k hk
    refine (a k ?_).1
    intro hki
    subst k
    unfold adjacent64 at hk
    omega
  have ei := ai.2 eq
  have ej := bj.2 eq.symm
  rw [binary64_parity] at ei ej
  unfold adjacent64 at adj
  omega

-- Every real input has a unique answer on this finite grid, even at
-- its endpoints. Overflow to a nonfinite result is a separate policy.
theorem binary64_exists (x : ℝ) : ∃! i, nearest64 x i := by
  obtain ⟨i, _, h⟩ := Finset.exists_min_image Finset.univ
    (fun i : Magnitude64 => |x - i.real|) Finset.univ_nonempty
  have least : ∀ k : Magnitude64, |x - i.real| ≤ |x - k.real| :=
    fun k => h k (Finset.mem_univ _)
  suffices found : ∃ i, nearest64 x i by
    obtain ⟨w, hw⟩ := found
    exact ⟨w, hw, fun j hj => binary64_unique x j w hj hw⟩
  by_cases tie : ∃ j : Magnitude64, j ≠ i ∧ |x - i.real| = |x - j.real|
  · obtain ⟨j, ne, eq⟩ := tie
    have adj : adjacent64 i j := by
      by_contra far
      exact (strictFar (x := x) (fun k _ => least k) ne far).ne eq
    have even : i.word.coefficient % 2 = 0 ∨ j.word.coefficient % 2 = 0 := by
      rw [binary64_parity, binary64_parity]
      unfold adjacent64 at adj
      omega
    rcases even with ei | ej
    · exact ⟨i, fun k _ => ⟨least k, fun _ => ei⟩⟩
    · exact ⟨j, fun k _ => ⟨eq.ge.trans (least k), fun _ => ej⟩⟩
  · exact ⟨i, fun k ne => ⟨least k, fun eq => (tie ⟨k, ne, eq⟩).elim⟩⟩

private def beats64 (n d : ℕ) (i j : Magnitude64) : Bool :=
  decide (binary64Error n d i ≤ binary64Error n d j ∧
    (binary64Error n d i = binary64Error n d j → i.val % 2 = 0))

-- Compute at most two comparisons. Fin bounds exclude the reserved exponent.
def check64 (n d : ℕ) (i : Magnitude64) : Bool :=
  (if 0 < i.val then beats64 n d i ⟨i.val - 1, lt_of_le_of_lt (Nat.sub_le _ _) i.isLt⟩
   else true) &&
  (if h : i.val + 1 < 2047 * 2^52 then beats64 n d i ⟨i.val + 1, h⟩ else true)

theorem binary64_certificate (n d : ℕ) (hd : 0 < d) (i : Magnitude64) (ok : check64 n d i = true) :
    nearest64 ((n:ℝ) / d) i ∧ ∀ j, nearest64 ((n:ℝ) / d) j → j = i := by
  have a : accepts64 n d i := by
    rw [check64, Bool.and_eq_true] at ok
    intro j adj
    rcases adj with high | low
    · have bound : i.val + 1 < 2047 * 2^52 := high.symm ▸ j.isLt
      have test := ok.2
      rw [dif_pos bound, show (⟨i.val + 1, bound⟩ : Magnitude64) = j from Fin.ext high,
        beats64, decide_eq_true_eq] at test
      exact test
    · have test := ok.1
      rw [if_pos (show 0 < i.val by omega),
        show (⟨i.val - 1, lt_of_le_of_lt (Nat.sub_le _ _) i.isLt⟩ : Magnitude64) = j
          from Fin.ext (by simp only; omega), beats64, decide_eq_true_eq] at test
      exact test
  have best := (binary64_rounding n d hd i).mp a
  exact ⟨best, fun j hj => binary64_unique _ j i hj best⟩

-- Exact synthetic controls, including both endpoints, adjacent exponent
-- fields, and midpoint ties on either side of the power of two 1.
example : check64 0 1 ⟨0, by decide⟩ = true := by decide
example : check64 1 (2^1075) ⟨0, by decide⟩ = true := by decide
example : check64 1 (2^1075) ⟨1, by decide⟩ = false := by decide
example : check64 1 (2^1074) ⟨1, by decide⟩ = true := by decide
example : check64 (2^53 - 1) (2^1075) ⟨2^52, by decide⟩ = true := by decide
example : check64 (2^53 - 1) (2^1075) ⟨2^52 - 1, by decide⟩ = false := by decide
example : check64 (2^54 - 1) (2^54) ⟨1023 * 2^52, by decide⟩ = true := by decide
example : check64 (2^53 + 1) (2^53) ⟨1023 * 2^52, by decide⟩ = true := by decide
example : check64 (2^53 + 1) (2^53) ⟨1023 * 2^52 + 1, by decide⟩ = false := by decide
example : check64 ((2^53 - 1) * 2^971) 1 ⟨2047 * 2^52 - 1, by decide⟩ = true := by decide

end Stkcraft.GeoCalc

#print axioms Stkcraft.GeoCalc.binary64_step
#print axioms Stkcraft.GeoCalc.binary64_order
#print axioms Stkcraft.GeoCalc.binary64_parity
#print axioms Stkcraft.GeoCalc.binary64_distance
#print axioms Stkcraft.GeoCalc.binary64_rounding
#print axioms Stkcraft.GeoCalc.binary64_unique
#print axioms Stkcraft.GeoCalc.binary64_exists
#print axioms Stkcraft.GeoCalc.binary64_certificate
