import TwoButton.Upper
import TwoButton.Lower

namespace TwoButton
open Letter
variable {n : Nat}

/-- A concrete minimum, containing both attainment and the universal bound.
    Nonexistence is expressed separately by the classification theorem. -/
def HasThreshold (n d : Nat) : Prop :=
  (∃ w : Word, Resets (n := n) w ∧ w.length = d) ∧
  ∀ w : Word, Resets (n := n) w → d ≤ w.length

theorem synchronizing_iff (hn : 3 ≤ n) :
    (∃ w : Word, Resets (n := n) w) ↔ n % 2 = 1 := by
  constructor
  · rintro ⟨w, hw⟩
    by_cases he : n % 2 = 0
    · exact False.elim (even_impossible hn he w hw)
    · omega
  · exact fun ho => ⟨_, odd_resets hn ho⟩

theorem lower_bound (hn : 3 ≤ n) (ho : n % 2 = 1) (w : Word)
    (hw : Resets (n := n) w) : n*(n-1)/2 ≤ w.length := by
  have h := letter_bounds hn ho hw
  rw [← odd_length hn ho, count_letters, count_letters w,
      odd_count_A hn ho, odd_count_B hn ho]
  omega

theorem exact_threshold (hn : 3 ≤ n) (ho : n % 2 = 1) :
    HasThreshold n (n*(n-1)/2) :=
  ⟨⟨_, odd_resets hn ho, odd_length hn ho⟩, lower_bound hn ho⟩

/-- The complete conjecture, with n as the sole parameter. -/
theorem two_button_reset (n : Nat) (hn : 3 ≤ n) :
    ((∃ w : Word, Resets (n := n) w) ↔ n % 2 = 1) ∧
    (n % 2 = 1 → HasThreshold n (n*(n-1)/2)) :=
  ⟨synchronizing_iff hn, exact_threshold hn⟩

/-- If the output is prescribed, the extra cost is exactly its label. -/
theorem target_threshold (hn : 3 ≤ n) (ho : n % 2 = 1) (z : Fin n) :
    (∃ w : Word, (∀ x : Fin n, run w x = z) ∧ w.length = n*(n-1)/2 + z.val) ∧
    ∀ w : Word, (∀ x : Fin n, run w x = z) → n*(n-1)/2 + z.val ≤ w.length := by
  obtain ⟨y, hy⟩ := odd_resets hn ho
  have h := target_bounds hn ho hy
  rw [odd_count_A hn ho] at h
  have hz : y.val = 0 := by omega
  have hrot : ∀ k : Nat, k < n → (run (List.replicate k A) y).val = k := by
    intro k
    induction k with
    | zero => exact fun _ => hz
    | succ k ih =>
      intro hk
      rw [List.replicate_succ', run_append, run, run]
      have hv := ih (by omega)
      simp only [step]
      split
      · exact congrArg Nat.succ hv
      · omega
  constructor
  · refine ⟨resetWord n ++ List.replicate z.val A, ?_, ?_⟩
    · intro x
      rw [run_append, hy]
      exact Fin.ext (hrot z.val z.isLt)
    · rw [List.length_append, odd_length hn ho, List.length_replicate]
  · intro w hw
    have hb := target_bounds hn ho hw
    rw [← odd_length hn ho, count_letters, count_letters w,
        odd_count_A hn ho, odd_count_B hn ho]
    omega

end TwoButton
