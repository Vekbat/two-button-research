# Lean 4 verification

The target is Lean **4.24.0**, release commit **797c613eb9b6d4ec95db23e3e00af9ac6657f24b**. There are no Lake package dependencies. The proof imports only the bundled standard library. The auditing utilities also import Lean's bundled metaprogramming and replay libraries.

## Running it

From the project root, run the following command with that toolchain installed.

~~~sh
./lean/verify.sh
~~~

On Apple silicon, the optional root helper installs the exact toolchain into the project's ignored .tools directory. The verification script uses it automatically. Elsewhere, place Lean and Lake on PATH or use elan with the pin in lean-toolchain. The equivalent commands from this folder are

~~~sh
lean --version
lake --version
lake clean
lake build
lake env lean Audit.lean
lake env lean --run Replay.lean
~~~

The script also checks replay diagnostics and requires the success message. The complete successful transcript is in [lean-verification.txt](../results/lean-verification.txt).

## What was proved

* [Basic.lean](TwoButton/Basic.lean) uses Fin n for the state set and exactly two letters. The successor wraps at n, B subtracts 1 on odd states, and the recursive evaluator executes the head before the tail. Resets asks for a single output independent of the input.
* [Upper.lean](TwoButton/Upper.lean) proves the even obstruction by a preserved two-step separation and proves the odd witness, length and both counts. The subtraction in the proof of each block is truncated at zero.
* [Lower.lean](TwoButton/Lower.lean) proves a certificate for **every word and every output**, including impossible outputs with empty fibers. Arc tests both representatives x and x+n in the half-open interval [l,r). The right endpoint lies at most one circumference ahead of l. The boundary rule uses the parity of the reduced endpoint. In the induction on a word c::t, the induction hypothesis describes the suffix t and the next step takes the full preimage under c. For a full fiber, full_arc forces r=l+n by testing the predecessor of l. The certificate then yields target_bounds and letter_bounds. This file imports Upper to keep the import order linear for replay. Its inequalities use no construction or optimality premise.
* [TwoButton.lean](TwoButton.lean) proves synchronizing_iff, lower_bound, exact_threshold and two_button_reset. HasThreshold n d means both existence of a reset word of length d and a lower bound d for every reset word. The impossibility of any reset represents the infinite case. The additional theorem target_threshold fixes an arbitrary y and proves the minimum is n(n−1)/2 + y, including attainment.

The principal statement in ordinary Lean syntax is

~~~lean
theorem two_button_reset (n : Nat) (hn : 3 ≤ n) :
    ((∃ w : Word, Resets (n := n) w) ↔ n % 2 = 1) ∧
    (n % 2 = 1 → HasThreshold n (n*(n-1)/2))
~~~

## Audit and trust boundary

[Audit.lean](Audit.lean) prints the definitions and signatures, prints the axioms of all 22 public theorems and checks the transitive dependencies of all 174 project theorem declarations, including generated lemmas. Only propext, Classical.choice and Quot.sound are allowed. The final theorem uses these three standard Lean principles. There are no local axioms or proof gaps. As a negative control, deleting Quot.sound from the **allowlist only** in a temporary copy of Audit.lean produced the expected [rejection](../results/lean-guard-test.txt). No proof was altered.

[Replay.lean](Replay.lean) loads the compiled project, selects declarations by their module of origin, rejects project axioms, then passes the safe declarations through Lean.Environment.replay into a separate environment initialized from Std. It checks presence afterwards, including the main theorem. Replay succeeded on 218 declarations, including all 174 theorems. The two exclusions are compiler-generated executable recursion helpers for run and blocks. Their safe logical definitions were replayed. This is a second pass using Lean's own kernel, not an independently implemented kernel.

All obligations for the requested conjecture, the separate bounds and the fixed-target theorem are complete. The enumeration, partial-fiber formula, second proof and explicit potential in PROOF.md are outside this formalization. No finite search result enters the Lean proof.
