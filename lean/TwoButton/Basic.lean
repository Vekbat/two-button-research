import Std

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
