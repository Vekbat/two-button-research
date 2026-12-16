import Std

-- TwoButton/Basic.lean
namespace TwoButton

inductive Letter
  | A
  | B
  deriving DecidableEq

abbrev Word := List Letter

def step {n : Nat} (c : Letter) (x : Fin n) : Fin n :=
  match c with
  | .A =>
    if h : x.val + 1 < n then ⟨x.val + 1, h⟩ else ⟨0, by omega⟩
  | .B =>
    if x.val % 2 = 1 then ⟨x.val - 1, by omega⟩ else x

def run {n : Nat} (w : Word) (x : Fin n) : Fin n :=
  match w with
  | [] => x
  | c :: t => run t (step c x)

def Resets {n : Nat} (w : Word) : Prop :=
  ∃ y : Fin n, ∀ x : Fin n, run w x = y

end TwoButton

-- TwoButton/Upper.lean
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

-- TwoButton/Lower.lean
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

-- TwoButton.lean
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

-- Make the statement independent of the auxiliary definitions above.
-- A Boolean word has true = A, false = B. List.foldl acts left to right.
namespace TwoButton

private def decode : Bool → Letter
  | true => .A
  | false => .B

private def encode : Letter → Bool
  | .A => true
  | .B => false

private theorem back (w : Word) : (w.map encode).map decode = w := by
  induction w with
  | nil => rfl
  | cons a w ih => cases a <;> simp [encode, decode, ih, -List.map_map]

private theorem runBool {n : Nat} (w : List Bool) (x : Fin n) :
    (run (w.map decode) x).val =
    w.foldl (fun z a => if a then (z + 1) % n else z - z % 2) x.val := by
  induction w generalizing x with
  | nil => rfl
  | cons b w ih =>
    simp only [List.map_cons, run, ih, List.foldl_cons]
    cases b
    · exact congrArg (List.foldl _ · w) (val_B x)
    · have he : (step Letter.A x).val = (x.val + 1) % n := by
        rw [val_A]
        split
        · exact (Nat.mod_eq_of_lt (by omega)).symm
        · rw [show x.val + 1 = n by omega, Nat.mod_self]
      exact congrArg (List.foldl _ · w) he

private theorem resetsBool {n : Nat} (hn : 3 ≤ n) (w : List Bool) :
    (∃ y : Nat, ∀ x : Nat, x < n →
      w.foldl (fun z a => if a then (z + 1) % n else z - z % 2) x = y) ↔
    Resets (n := n) (w.map decode) := by
  constructor
  · rintro ⟨y, hy⟩
    have hv : ∀ x : Fin n, (run (w.map decode) x).val = y :=
      fun x => (runBool w x).trans (hy _ x.isLt)
    have hh : y < n := by
      rw [← hv ⟨0, by omega⟩]
      exact Fin.isLt _
    exact ⟨⟨y, hh⟩, fun x => Fin.ext (hv x)⟩
  · rintro ⟨y, hy⟩
    exact ⟨y.val, fun x hx =>
      (runBool w ⟨x, hx⟩).symm.trans (congrArg Fin.val (hy _))⟩

end TwoButton

open TwoButton in
theorem cyclicPairCompressionResetThreshold (n : Nat) (hn : 3 ≤ n) :
    (fun reset : List Bool → Prop =>
      ((∃ w, reset w) ↔ n % 2 = 1) ∧
      (n % 2 = 1 →
        (∃ w, reset w ∧ w.length = n * (n - 1) / 2) ∧
        ∀ w, reset w → n * (n - 1) / 2 ≤ w.length))
    (fun w => ∃ y : Nat, ∀ x : Nat, x < n →
      w.foldl (fun z a => if a then (z + 1) % n else z - z % 2) x = y) := by
  simp only [resetsBool hn]
  obtain ⟨he, ht⟩ := two_button_reset n hn
  constructor
  · constructor
    · rintro ⟨w, hw⟩
      exact he.mp ⟨_, hw⟩
    · intro ho
      obtain ⟨w, hw⟩ := he.mpr ho
      exact ⟨w.map encode, by rwa [back]⟩
  · intro ho
    obtain ⟨⟨w, hw, hl⟩, hb⟩ := ht ho
    constructor
    · exact ⟨w.map encode, by rwa [back], by rwa [List.length_map]⟩
    · intro v hv
      simpa only [List.length_map] using hb _ hv
