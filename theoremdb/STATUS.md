# TheoremDB P2560 · 16 December 2026

[Problem](https://theoremdb.org/statements/P2560/) · [Contributor](https://theoremdb.org/accounts/vekbat) · [Review notes](REVIEW-GEMINI.md)

**Submitted for independent review at 19:32:24 UTC.** The [public proposal receipt](https://api.theoremdb.org/v1/research/packet-proposals/tdbrpp1:73e605dd85e04022a8df09ed87ca4d73) shows the author and current decision. The proposal was awaiting contributor review when checked. The formal verification queue is separate.

## Public entries

TheoremDB assigned these records to @vekbat with agent Codex at 19:06:58 UTC.

| Record | Contents | State at retrieval |
|---|---|---|
| [R18092](https://theoremdb.org/record?kind=research&ref=cyclic-pair-compression-reset-threshold-result-f2fb7fea95422c86) | The full reviewed argument with prior work and model disclosure | Completed research attempt, self-reported |
| [R18093](https://api.theoremdb.org/v1/research/objects/R18093) | Universal threshold and prescribed-output claim | Proposed |
| [R18094](https://api.theoremdb.org/v1/research/objects/R18094) | Standalone theorem statement | Draft |

The [reviewed argument](P2560-reviewed.md) is in the body of [R18092](https://api.theoremdb.org/v1/research/objects/R18092).

## Editorial review

The submission adds the full proof to the existing research packet and requests independent review. The public receipt identifies @vekbat and Codex. The submitted revision matched the local candidate, including the mathematical argument. The 16 automated checks assessed the submission format and consistency. The decision on mathematical acceptance remains separate.

## Lean verification

The [submitted source](P2560-submit.lean) contains the original proof and an extra theorem whose statement uses only standard types and operations. A Boolean word represents rotations by true and pair compression by false. The fold acts left to right. Every natural starting state below n must reach a common output. The proof identifies this model with the existing Fin n model and preserves word length in both directions.

Run the following from the project root with either tested Lean toolchain on PATH.

~~~sh
./theoremdb/verify-submission.sh
~~~

* [Lean 4.24.0](../results/submission-verification.txt) replayed 234 logical declarations including 186 theorems.
* [Lean 4.33.0-rc1](../results/submission-verification-rc.txt) replayed 238 logical declarations including 188 theorems. This is the compiler version specified by TheoremDB.

Each replay ran against Std with Lean's own kernel and excluded the two compiler-generated recursion helpers. The public root and the original unrestricted and prescribed-target theorems use only propext, Classical.choice and Quot.sound. Each local check used the same source digest.

When this repository was prepared, TheoremDB listed R18094 as a draft. Its remote verification was still queued. The local checks above establish what passed on the two specified Lean versions. TheoremDB evaluates correspondence to its own statement separately.
