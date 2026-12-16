# The two-button reset conjecture

A token starts on an unknown square of a circle numbered $0$ to $n-1$. Button A advances it one square. Button B rounds its number down to the nearest even number. Can a fixed sequence of presses bring every possible starting position to the same square?

**For $n\ge 3$, a reset is possible exactly when $n$ is odd.** For odd $n$, the shortest reset takes $n(n-1)/2$ presses. Requiring a specific final square $y$ adds exactly $y$ presses. For example, with five squares, `BAB AAAA BAB` sends every start to 0 in ten presses.

[Five-page manuscript](output/pdf/two-button.pdf) · [Full proof](PROOF.md) · [School-level walkthrough](EXPLAINER.md) · [Review](REVIEW.md) · [Sources and originality](SOURCES.md) · [TheoremDB submission](theoremdb/STATUS.md)

## Research contributions and AI use

[Vedant Batra](https://github.com/Vekbat) directed the project and supplied the proposed strategy for the main lower bound. It tracks circular intervals backwards and counts how often their left endpoint crosses zero.

| Model | Contribution |
|---|---|
| **OpenAI GPT-6.3 Astra** via Codex | Developed the crossing proof, including the reason a compression cannot undo a crossing. Coordinated the literature search, exact solvers, adversarial checks and Lean formalization. Integrated the proof, experiments and manuscript. |
| **Anthropic Claude Opus 5.5** via Claude Code | Received only the problem, without the proposed strategy. Derived the [second proof](PROOF.md#8-a-second-proof-via-a-smaller-černý-automaton) using a smaller Černý automaton and a count of rotations. |
| **Google Gemini 4 Neon** | Reviewed the crossing argument and proposed theorem statement before submission. Its [review](theoremdb/REVIEW-GEMINI.md) led to clearer treatment of contractions, wraparound and the final step. It did not run Lean. |

The [review record](REVIEW.md) describes how the model checks were separated. Lean's kernel checked the main theorem and the sharper letter and target bounds. The counting formula and partial synchronization result have mathematical proofs and finite checks.

## The result

Write $n=2m+1$ in the odd case and read words from left to right.

Even orders keep the tokens from 0 and 2 two steps apart forever. At odd orders put $C=BAB$. A shortest word is $C(A^{n-1}C)^{m-1}$. It resets to 0. Write $a(w)$ and $b(w)$ for the numbers of A and B presses in a word $w$. Every word resetting to state $y$ satisfies

$$
 b(w)\ge n-1,\qquad a(w)\ge (n-1)(n-2)/2+y .
$$

Appending $y$ rotations attains both minima. Thus the minimum length with that output is $mn+y$.

The key is to trace all possible predecessors of the desired output. They form a single circular interval. An inverse B can grow it by at most one. At the first visit to each new size, complete pairs force the unpaired state to alternate between absence and presence. Each return requires the left edge to rotate through zero, and B cannot undo this crossing. Consecutive crossings therefore cost at least a whole turn in rotations.

| Result | Evidence |
|---|---|
| Parity classification, simultaneous letter bounds, exact threshold and prescribed-output threshold | Self-contained proof, adversarial mathematical review, Lean verification and exact searches |
| Number of shortest words $((m-1)!)^2$ and optimum for any fiber size $k$ | Proof and adversarial review, finite checks through odd 101 |
| Reduction to a smaller Černý automaton and a complement potential | Additional reviewed derivations, with finite checks of the block and potential formulas |

## Prior work and review status

**Originality is undetermined.** The [July problem record](https://theoremdb.org/statements/P2560/) includes the even obstruction and an upper bound. An [August attempt](https://api.theoremdb.org/v1/research/objects/R5993) and its [associated claim](https://api.theoremdb.org/v1/research/objects/R5994) already announce the exact answer with a potential argument. The public entries examined do not give the potential formula or its proof. We make no claim of priority. The full proof is public as [TheoremDB R18092](https://theoremdb.org/record?kind=research&ref=cyclic-pair-compression-reset-threshold-result-f2fb7fea95422c86). The [proposal](https://api.theoremdb.org/v1/research/packet-proposals/tdbrpp1:73e605dd85e04022a8df09ed87ca4d73) was submitted for independent review on 16 December 2026. See the [submission log](theoremdb/STATUS.md) for the verification status.

## Reproduce the checks

Clone with `git clone https://github.com/Vekbat/two-button-research.git` and enter `two-button-research`. Use Python 3.10 or newer. The experiments use the standard library and run offline. The two runners replace the corresponding CSVs with fresh timings. To check the delivered file digests, run the checksum command **before** regenerating outputs.

~~~sh
shasum -a 256 -c SHA256SUMS
python3 -B experiments/test_solvers.py -v
python3 -B experiments/run.py
python3 -B experiments/refinements.py
~~~

The main sweep should report 220 searches, 161 witnesses, 7,943 starting states checked, and zero discrepancies. The first two algorithms use direct images of explicit sets and inverse images of masks respectively. Neither assumes that fibers are intervals. The separate weighted searches use explicit inverse tables. See [algorithm details](experiments/README.md), [main CSV with complete words](results/computation/searches.csv), [tests](results/computation/checks.txt) and [additional checks](results/computation/refinements.csv).

The formal package uses Lean 4.24.0 with its bundled libraries. The manuscript builds with Tectonic 0.17.0. With those programs on PATH run

~~~sh
./lean/verify.sh
./manuscript/build.sh
~~~

On Apple silicon the optional command below downloads checksum-pinned binaries from the official GitHub releases into .tools without changing global settings. It requires curl, tar, zstd and shasum. Run it before the two commands above on a fresh checkout without the tools. A first Tectonic run downloads TeX resources into its local cache. On other platforms supply the pinned toolchain on PATH and use the same build commands. Build tools and caches are excluded from Git.

~~~sh
./setup-macos.sh
~~~

## File guide

| File or directory | Purpose |
|---|---|
| [Lean instructions](lean/README.md) and [final theorem](lean/TwoButton.lean) | Definitions, formal scope, dependencies and commands |
| [Clean build transcript](results/lean-verification.txt) and [guard control](results/lean-guard-test.txt) | Public axiom lists, automatic allowlist, kernel replay and an intentionally rejected stricter test |
| [LaTeX source](manuscript/two-button.tex) and [build transcript](results/manuscript-build.txt) | The manuscript and compiler output |
| [Reproduction record](results/reproduction.txt) | Second installation, matching results and pixel comparisons |
| [Public status metadata](results/theoremdb-status.json) | Selected fields and hashes before our submission |
| [TheoremDB records](theoremdb/STATUS.md) and [standalone Lean source](theoremdb/P2560-submit.lean) | Public submission, reviewed argument and checks of the submitted file |
| [Checksums](SHA256SUMS) | SHA-256 of the portable project files, excluding the checksum list itself |

The project is self-contained apart from the named build tools and first-time TeX downloads. No search, web access or database status is needed for the mathematical argument or the formal theorem.
