import TwoButton.Basic

namespace TwoButton

open Letter
variable {n : Nat}

theorem run_append (u v : Word) (x : Fin n) :
    run (u ++ v) x = run v (run u x) := by
  induction u generalizing x with
  | nil => rfl
  | cons c u ih => exact ih (step c x)

private theorem val_A (x : Fin n) :
    (step A x).val = if x.val + 1 < n then x.val + 1 else 0 := by
  simp only [step]
  split <;> rfl

private theorem val_B (x : Fin n) :
    (step B x).val = x.val - x.val % 2 := by
  simp only [step]
  split
  · simp only
    omega
  · omega

-- In an even cycle, a pair at clockwise distance two has equal parity.
-- Both buttons preserve that distance, even across the end of the cycle.
private def twoApart (x y : Fin n) : Prop :=
  y.val = x.val + 2 ∨ y.val + n = x.val + 2

private theorem step_twoApart (he : n % 2 = 0) (c : Letter) (x y : Fin n)
    (h : twoApart x y) : twoApart (step c x) (step c y) := by
  unfold twoApart at *
  cases c with
  | A => rw [val_A, val_A]; split <;> split <;> omega
  | B => rw [val_B, val_B]; omega

private theorem run_twoApart (he : n % 2 = 0) (w : Word) (x y : Fin n)
    (h : twoApart x y) : twoApart (run w x) (run w y) := by
  induction w generalizing x y with
  | nil => exact h
  | cons c w ih => exact ih _ _ (step_twoApart he c x y h)

theorem even_impossible (hn : 3 ≤ n) (he : n % 2 = 0) (w : Word) :
    ¬ Resets (n := n) w := by
  rintro ⟨z, hz⟩
  have h := run_twoApart he w ⟨0, by omega⟩ ⟨2, by omega⟩ (Or.inl rfl)
  rw [hz, hz] at h
  unfold twoApart at h
  omega

private def trim : Word := [B, A, B]
private def block (n : Nat) : Word := List.replicate (n - 1) A ++ trim

private def blocks (n : Nat) : Nat → Word
  | 0 => []
  | k + 1 => block n ++ blocks n k

/-- For odd n ≥ 3 use BAB followed by (n−3)/2 copies of A^(n−1) BAB. -/
def resetWord (n : Nat) : Word := trim ++ blocks n ((n - 3) / 2)

private theorem val_A_mod (x : Fin n) :
    (step A x).val = (x.val + 1) % n := by
  rw [val_A]
  split
  · exact (Nat.mod_eq_of_lt (by omega)).symm
  · rw [show x.val + 1 = n by omega, Nat.mod_self]

private theorem run_rotate (x : Fin n) (k : Nat) :
    (run (List.replicate k A) x).val = (x.val + k) % n := by
  induction k with
  | zero => exact (Nat.mod_eq_of_lt x.isLt).symm
  | succ k ih =>
    rw [List.replicate_succ', run_append, run, run, val_A_mod, ih, Nat.mod_add_mod,
        Nat.add_assoc]

private theorem rotate_back (x : Fin n) :
    (run (List.replicate (n - 1) A) x).val = if x.val = 0 then n - 1 else x.val - 1 := by
  rw [run_rotate]
  split
  · rw [Nat.mod_eq_of_lt (by omega)]
    omega
  · rw [Nat.mod_eq_sub_mod (by omega), Nat.mod_eq_of_lt (by omega)]
    omega

-- On an odd cycle BAB rounds down to an even number, except that n−1 wraps to zero.
private theorem run_trim (ho : n % 2 = 1) (x : Fin n) :
    (run trim x).val = if x.val + 1 = n then 0 else x.val - x.val % 2 := by
  simp only [trim, run, val_B, val_A]
  split <;> split <;> omega

private theorem run_block (ho : n % 2 = 1) (x : Fin n) (hx : x.val % 2 = 0) :
    (run (block n) x).val = x.val - 2 := by
  rw [block, run_append, run_trim ho, rotate_back]
  split <;> split <;> omega

private theorem run_blocks (ho : n % 2 = 1) (k : Nat) (x : Fin n) (hx : x.val % 2 = 0) :
    (run (blocks n k) x).val = x.val - 2 * k := by
  induction k generalizing x with
  | zero => simp [blocks, run]
  | succ k ih =>
    have h := run_block ho x hx
    rw [blocks, run_append, ih _ (by omega), h]
    omega

theorem odd_resets (hn : 3 ≤ n) (ho : n % 2 = 1) :
    Resets (n := n) (resetWord n) := by
  refine ⟨⟨0, by omega⟩, fun x => Fin.ext ?_⟩
  have h := run_trim ho x
  split at h <;> rw [resetWord, run_append, run_blocks ho _ _ (by omega)] <;>
    simp only <;> omega

private theorem blocks_length (n k : Nat) :
    (blocks n k).length = k * (block n).length := by
  induction k with
  | zero => simp [blocks]
  | succ k ih => rw [blocks, List.length_append, ih, Nat.succ_mul, Nat.add_comm]

private theorem blocks_count (n k : Nat) (c : Letter) :
    (blocks n k).count c = k * (block n).count c := by
  induction k with
  | zero => simp [blocks]
  | succ k ih => rw [blocks, List.count_append, ih, Nat.succ_mul, Nat.add_comm]

theorem odd_length (hn : 3 ≤ n) (ho : n % 2 = 1) :
    (resetWord n).length = n * (n - 1) / 2 := by
  simp only [resetWord, List.length_append, blocks_length, block, List.length_replicate]
  change 3 + (n - 3) / 2 * (n - 1 + 3) = _
  generalize hk : (n - 3) / 2 = k
  rw [show n - 1 + 3 = n + 2 by omega, show n - 1 = 2 * (k + 1) by omega,
      Nat.mul_left_comm n 2, Nat.mul_div_cancel_left _ (by decide),
      Nat.mul_add k, Nat.mul_succ n k, Nat.mul_comm k n]
  omega

theorem odd_count_A (hn : 3 ≤ n) (ho : n % 2 = 1) :
    (resetWord n).count A = (n - 1) * (n - 2) / 2 := by
  simp only [resetWord, List.count_append, blocks_count, block, List.count_replicate]
  change 1 + (n - 3) / 2 * (n - 1 + 1) = _
  generalize hk : (n - 3) / 2 = k
  rw [show n - 1 + 1 = n by omega, show n - 1 = 2 * (k + 1) by omega,
      Nat.mul_assoc, Nat.mul_div_cancel_left _ (by decide),
      Nat.add_mul, Nat.one_mul,
      show k * n = k * (n - 2) + k * 2 by
        rw [← Nat.mul_add, show n - 2 + 2 = n by omega]]
  omega

theorem odd_count_B (hn : 3 ≤ n) (ho : n % 2 = 1) :
    (resetWord n).count B = n - 1 := by
  simp only [resetWord, List.count_append, blocks_count, block, List.count_replicate]
  change 2 + (n - 3) / 2 * (0 + 2) = _
  omega

end TwoButton
