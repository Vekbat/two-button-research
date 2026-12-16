import TwoButton.Upper

namespace TwoButton
open Letter

/- Both representatives x and x+n are tested. Left endpoints are in [0,n)
   and right endpoints are in [l,l+n]. Equal residues need not mean size 0. -/
def Arc {n : Nat} (l r : Nat) (x : Fin n) : Prop :=
  (l ≤ x.val ∧ x.val < r) ∨ (l ≤ x.val + n ∧ x.val + n < r)

variable {n : Nat}

-- For a boundary t in [0,2n), take parity only AFTER reducing modulo n.
def boundary (n t : Nat) : Nat :=
  if t < n then t + t % 2 else t + (t - n) % 2

private theorem stepB_val (x : Fin n) :
    (step B x).val = x.val - x.val % 2 := by
  simp only [step]
  split
  · simp only
    omega
  · omega

private theorem cut_low (x : Fin n) (t : Nat) :
    (step B x).val < t ↔ x.val < boundary n t := by
  rw [stepB_val]
  unfold boundary
  split <;> omega

private theorem cut_high (x : Fin n) (t : Nat) :
    (step B x).val + n < t ↔ x.val + n < boundary n t := by
  rw [stepB_val]
  unfold boundary
  split <;> omega

theorem preimage_B (l r : Nat) (x : Fin n) :
    Arc l r (step B x) ↔ Arc (boundary n l) (boundary n r) x := by
  unfold Arc
  rw [← Nat.not_lt, ← Nat.not_lt (a := (step B x).val + n) (b := l),
    cut_low, cut_low, cut_high, cut_high]
  simp only [Nat.not_lt]

private theorem stepA_val (x : Fin n) :
    (step A x).val = if x.val + 1 < n then x.val + 1 else 0 := by
  simp only [step]
  split <;> rfl

theorem preimage_A {l r : Nat} (hl : l < n) (hlr : l ≤ r) (hr : r ≤ l + n)
    (hpos : 0 < l) (x : Fin n) :
    Arc l r (step A x) ↔ Arc (l - 1) (r - 1) x := by
  unfold Arc
  rw [stepA_val]
  split <;> omega

theorem preimage_A_cross {r : Nat} (hr : r ≤ n) (x : Fin n) :
    Arc 0 r (step A x) ↔ Arc (n - 1) (n - 1 + r) x := by
  unfold Arc
  rw [stepA_val]
  split <;> omega

-- The number c is a witness counting inverse A steps from left endpoint 0.
-- The last implication says that an arc at the size ceiling omits n-1.
structure Cert (n y a b l r c : Nat) : Prop where
  left : l < n
  ordered : l ≤ r
  bounded : r ≤ l + n
  paidB : r ≤ l + b + 1
  paidA : y + c * n ≤ a + l
  size : r ≤ l + 2 * c + 2
  edge : r = l + 2 * c + 2 → r < n

variable {y a b l r c : Nat}

theorem Cert.rotate (h : Cert n y a b l r c) (hp : 0 < l) :
    Cert n y (a+1) b (l-1) (r-1) c := by
  rcases h with ⟨_, _, _, _, _, _, _⟩
  constructor <;> omega

theorem Cert.cross (h : Cert n y a b 0 r c) :
    Cert n y (a+1) b (n-1) (n-1+r) (c+1) := by
  rcases h with ⟨_, _, _, _, _, _, _⟩
  constructor
  · omega
  · omega
  · omega
  · omega
  · rw [Nat.succ_mul]; omega
  · omega
  · omega

theorem Cert.compress (ho : n % 2 = 1) (h : Cert n y a b l r c) :
    Cert n y a (b+1) (boundary n l) (boundary n r) c := by
  have hl := h.left
  rcases h with ⟨_, _, _, _, _, _, _⟩
  unfold boundary
  rw [if_pos hl]
  split <;> constructor <;> omega

/-- The fiber of any target, for every word, including empty and full fibers.
    Induction on a cons processes the tail first, i.e. it takes full preimages. -/
theorem fiber_certificate (ho : n % 2 = 1) (w : Word) (z : Fin n) :
    ∃ l r c : Nat, Cert n z.val (w.count A) (w.count B) l r c ∧
      ∀ x : Fin n, run w x = z ↔ Arc l r x := by
  induction w with
  | nil =>
    refine ⟨z.val, z.val + 1, 0, ?_, ?_⟩
    · simp only [List.count_nil]
      constructor <;> (try simp only [Nat.zero_mul]) <;> omega
    · intro x
      rw [run, Fin.ext_iff]
      unfold Arc
      omega
  | cons letter t ih =>
    obtain ⟨l, r, c, h, he⟩ := ih
    cases letter with
    | A =>
      rw [List.count_cons_self, List.count_cons_of_ne (show A ≠ B by decide)]
      by_cases hl : l = 0
      · subst l
        refine ⟨_, _, _, h.cross, fun x => ?_⟩
        rw [run, he, preimage_A_cross (by simpa using h.bounded)]
      · refine ⟨_, _, _, h.rotate (by omega), fun x => ?_⟩
        rw [run, he, preimage_A h.left h.ordered h.bounded (by omega)]
    | B =>
      rw [List.count_cons_of_ne (show B ≠ A by decide), List.count_cons_self]
      refine ⟨_, _, _, h.compress ho, fun x => ?_⟩
      rw [run, he, preimage_B]

theorem full_arc (hl : l < n) (hb : r ≤ l + n) (hall : ∀ x : Fin n, Arc l r x) :
    r = l + n := by
  by_cases hz : l = 0
  · have h := hall ⟨n-1, by omega⟩
    simp only [Arc] at h
    omega
  · have h := hall ⟨l-1, by omega⟩
    simp only [Arc] at h
    omega

private theorem cost_identity (hn : 3 ≤ n) (ho : n % 2 = 1) :
    (n - 1) * (n - 2) / 2 = (n - 3) / 2 * n + 1 := by
  generalize hk : (n - 3) / 2 = k
  rw [show n - 1 = 2 * (k + 1) by omega, Nat.mul_assoc,
      Nat.mul_div_cancel_left _ (by decide), Nat.add_mul, Nat.one_mul,
      show k * n = k * (n - 2) + k * 2 by
        rw [← Nat.mul_add, show n - 2 + 2 = n by omega]]
  omega

/-- Separate letter bounds, strengthened by the actual output label. -/
theorem target_bounds (hn : 3 ≤ n) (ho : n % 2 = 1) {w : Word} {z : Fin n}
    (hw : ∀ x : Fin n, run w x = z) :
    (n-1)*(n-2)/2 + z.val ≤ w.count A ∧ n-1 ≤ w.count B := by
  obtain ⟨l, r, c, h, he⟩ := fiber_certificate ho w z
  have hf := full_arc h.left h.bounded (fun x => (he x).mp (hw x))
  have hs := h.size
  have hp := h.paidA
  have hq := h.paidB
  have hl := h.left
  have hc : (n-3)/2 + 1 ≤ c := by omega
  have hm := Nat.mul_le_mul_right n hc
  rw [Nat.succ_mul] at hm
  rw [cost_identity hn ho]
  omega

theorem letter_bounds (hn : 3 ≤ n) (ho : n % 2 = 1) {w : Word}
    (hw : Resets (n := n) w) :
    (n-1)*(n-2)/2 ≤ w.count A ∧ n-1 ≤ w.count B := by
  obtain ⟨_, hz⟩ := hw
  have := target_bounds hn ho hz
  omega

theorem count_letters (w : Word) : w.length = w.count A + w.count B := by
  induction w with
  | nil => rfl
  | cons c t ih =>
    cases c <;> simp [ih] <;> omega
end TwoButton
