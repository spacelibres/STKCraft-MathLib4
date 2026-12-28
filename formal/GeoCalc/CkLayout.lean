import Mathlib

/-!
Structural bounds for CK and DAF. The controls in this model have already
been decoded to natural numbers. The signed DAF address bound and the
physical file size are separate requirements. No pointing model, clock
conversion, binary64 decoder, or Rust execution is assumed correct here.
-/
namespace Stkcraft.GeoCalc

/-- A one-based DAF record admitted by the complete-record count is wholly present. -/
theorem daf_record (bytes record : ℕ) (lo : 2 ≤ record) (hi : record ≤ bytes / 1024) :
    (record - 1) * 1024 + 1024 = record * 1024 ∧ record * 1024 ≤ bytes := by
  omega

/-- Inverting the CK2 word count, including the step between each pair of
100-record groups. The final group has no following directory word. -/
theorem ck2_count (n : ℕ) (hn : 0 < n) :
    let span := 10 * n + (n - 1) / 100
    (span * 100 + 100) / 1001 = n := by
  dsimp
  omega

/-- Selecting a directory group always leaves at least one sample. -/
theorem ck_group (n group : ℕ) (hn : 0 < n) (hg : group ≤ (n - 1) / 100) :
    let skip := group * 100
    0 < min (n - skip) 100 ∧ skip + min (n - skip) 100 ≤ n := by
  dsimp
  omega

/-- A sample occupies its own words before the time tags. The last time tag
is inside the computed extent, even without an interval directory. -/
theorem ck_sample (n i width extra : ℕ) (hi : i < n) :
    let span := n * (width + 1) + (n - 1) / 100 + extra
    i * width + width ≤ n * width ∧ n * width + i < span := by
  dsimp
  constructor
  · rw [← Nat.succ_mul]
    exact Nat.mul_le_mul_right width hi
  · rw [Nat.mul_add, Nat.mul_one]
    omega

/-- CK1, CK2, CK3, CK5 and CK6 mini-segment layout arithmetic fits u64
before comparing with a physically present descriptor extent. -/
theorem ck_extent (n width intervals controls : ℕ) (hn : n ≤ 2147483647)
    (hw : width ≤ 14) (hi : intervals ≤ n) (hc : controls ≤ 5) :
    n * (width + 1) + (n - 1) / 100 + intervals + (intervals - 1) / 100 + controls <
      18446744073709551616 := by
  have bound : n * (width + 1) ≤ n * 15 := Nat.mul_le_mul_left n (by omega)
  omega

/-- CK6 has two arrays of n+1 words, a directory and two control words. -/
theorem ck6_directory (n first last : ℕ) (hn : 0 < n) (hf : 0 < first)
    (hs : 2 * n + 4 + n / 100 < last - first + 1) :
    let directory := last - (2 * n + 4 + n / 100) + 1
    first < directory ∧ directory + (n + 1) + n / 100 + (n + 1) + 2 = last + 1 := by
  dsimp
  omega

/-- One-based offsets with an exclusive stop pointer leave four readable
control words before the mini-segment interval directory. -/
theorem ck6_range (first directory a b : ℕ) (hf : first < directory)
    (ha : 0 < a) (hb : b ≤ directory - first + 1) (hs : 4 ≤ b - a) :
    let beginWord := first + (a - 1)
    let endWord := first + (b - 2)
    first ≤ beginWord ∧ beginWord + 3 ≤ endWord ∧ endWord < directory ∧
      endWord - beginWord + 1 = b - a := by
  dsimp
  omega

end Stkcraft.GeoCalc

#print axioms Stkcraft.GeoCalc.daf_record
#print axioms Stkcraft.GeoCalc.ck2_count
#print axioms Stkcraft.GeoCalc.ck_group
#print axioms Stkcraft.GeoCalc.ck_sample
#print axioms Stkcraft.GeoCalc.ck_extent
#print axioms Stkcraft.GeoCalc.ck6_directory
#print axioms Stkcraft.GeoCalc.ck6_range
