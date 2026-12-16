# Independent review and objections

**Disposition on 16 December 2026.** The mathematical review found no unresolved defect. A separate verification review found one weakness in how future changes would be checked. That issue was fixed and tested. These are independent AI-assisted checks within this project. The [TheoremDB proposal](theoremdb/STATUS.md) was awaiting independent review at the time of publication.

## Independence and roles

Vedant Batra supplied the crossing strategy. OpenAI GPT-6.3 Astra led the Codex research effort. The first independent mathematical task went to Anthropic Claude Opus 5.5 through Claude Code. It received only the mathematical question and instructions to reason independently without tools. It had a fresh task context, no parent history and no suggested approach. Its conversation was isolated. The working directory was shared. The response reported using no tools. Its forward reduction differs from the reverse-interval argument. The main solution develops the strategy supplied in the original question. The project makes no claim that this strategy originated with the research team.

The computational, literature and Lean specialists began with separate assignments. The Lean specialist proved the even case and upper construction from the problem definition. The lead proved the general lower bound and integrated the final Lean theorem. The computational specialist independently found the shortest-word count pattern and an endpoint derivation. A fresh extra-high-effort adversarial mathematician received the problem and the candidate proof without the other researchers' assessments. A separate code reviewer examined the integrated Lean statements and search implementation.

Google Gemini 4 Neon reviewed the mathematical submission and the intended Lean statement at extra-high effort. It suggested explicit arguments about first visits, endpoint accounting and small cases. The [review notes](theoremdb/REVIEW-GEMINI.md) describe the edits and the limits of that review. The lead subsequently added a [standalone equivalent statement](theoremdb/P2560-submit.lean) using Boolean lists and proved its equivalence in Lean.

## Mathematical audit

| Location in PROOF.md | Objection tested | Resolution |
|---|---|---|
| §2 | Can wraparound flip only one parity in the two-state argument? | Subtracting an even modulus preserves parity. Both tokens move equally, so their directed difference stays two. |
| §3 | Does the block work at 0, at the unpaired state and when there are no repeated blocks? | The initial BAB sends the unpaired state to 0. A later block sends 0 through that state back to 0. For n=3 the first block already suffices. |
| §4 | Inverse images might split, vanish or incorrectly identify the two equal-boundary cases. | The threshold equivalence on the integer lift proves both boundary updates. Length is retained separately. An empty fiber is absorbing and cannot occur along a success. |
| §4 | Is ordinary parity of the lifted endpoint safe? | No. At n=3, the singleton [2,3) has right boundary residue 0. Using parity of the integer 3 would add a spurious point. The rule always reduces first. |
| §5 | An arbitrary even-sized arc might contain the unpaired state. | For n=3 the arc {2,0} does. The parity test is used only just after a B-preimage. Each first arrival above size one is such a step. |
| §5 | Could contractions, early success or redundant letters avoid a required entry? | First hitting times exist in strict order because growth is at most one. The disjoint passages include the last one to n. We may discard the unused prefix of a word once the reverse fiber is full. |
| §5 | The initially suggested nondecrease of the lifted left boundary under inverse B does not prove the spacing of crossings. | A hypothetical increase from −1 to 0 would permit a repeated crossing at zero. The crucial extra fact is that −1 has even residue n−1, so that increase is impossible. The normalized inequality y+cn ≤ a+ℓ records exactly this barrier. |
| §§5–6 | Could a nonzero output, a spare rotation or two descriptions of the full arc duplicate a shortest word? | The output adds its label to the lower bound. For shortest words only output 0 is possible. Positive extra runs violate equality. Each tuple is read before reaching the full arc and is recovered deterministically. |
| §7 | Is a lower bound at a first size k valid if the final fiber is larger? | The reverse path must visit size k. Even k requires the tighter endpoint bound. The construction attains both costs without specifying which inputs form the fiber. |
| §8 | Does the smaller automaton cover all rotation gaps? Do the lifted gaps stay nonnegative? | Both parity cases include the full reduced gap range and q=2. Coincident residues move together. The cyclic difference sum forces exactly one final gap of size q. |
| §9 | Could the potential depend on the choice of endpoint at full size, or fall too far on entry into an empty fiber? | Truncation gives zero for every full representation, and the empty fiber has the largest assigned potential. |

The first audit recommended explicitly permitting the empty word for size one and specifying what the tracked crossing means after a fiber becomes full. Both clarifications were incorporated. The two supplementary arguments were subsequently checked in a focused follow-up. No mathematical correction remained outstanding.

## Verification audit

* The code reviewer checked the original problem against the Lean signatures, the preimage direction and the objective charged by each search. The reviewer reported independently reproducing all 220 rows with a priority queue over string-encoded states and replaying all 161 witnesses. That scratch implementation is separate from the saved, reproducible solvers.
* The initial audit printed theorem dependencies and rejected new project axioms. It could have missed a future proof placeholder referring to a built-in axiom if the reader ignored the printed list. Audit.lean now rejects any dependency outside three standard axioms across **all** project theorems. A negative control removed one permitted axiom from a temporary copy of the check and failed as intended. The ordinary audit passed.
* Early versions of the optional kernel replay attempted to replay private standard library helpers and later encountered duplicate normalized helper names across sibling modules. Those runs were rejected even when a process returned zero. Module-origin selection, linear imports, and checking the full diagnostic stream resolved this. The final transcript contains no such panic. The proof statements were unchanged.
* The same compiler kernel is reused for replay. A successful second pass checks the proof terms independently of tactic execution, but cannot rule out a bug in the kernel itself. The counting and partial-fiber results have mathematical review and finite tests only.

See [formal results](results/lean-verification.txt), [search results](results/computation/searches.csv), [refinement checks](results/computation/refinements.txt) and [prior art](SOURCES.md). Originality is a separate historical question. The August claim prevents a responsible first-discovery claim.
