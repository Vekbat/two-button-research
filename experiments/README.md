# Exact searches for the two-button automaton

From the `two-button-research` directory, use Python 3.10 or newer. Only the standard library is needed.

```sh
python3 -B experiments/test_solvers.py -v
python3 -B experiments/run.py
```

The runner replaces [searches.csv](../results/computation/searches.csv). Timings vary. The other fields are deterministic. Five test groups passed on Python 3.10.1. The run took about four seconds and printed

```text
220 searches, 161 witnesses, 7943 individual starts checked
Discrepancies: []
```

## Results

For every odd n from 3 through 101, the shortest length was n(n−1)/2. Independent cost searches obtained minima (n−1)(n−2)/2 for A and n−1 for B, even when the other letter was free. Their sum equals the shortest length, so every shortest word at each tested odd n must attain both minima. All 49 even sizes through 100 exhausted the backward search without reaching the full set. Every overlapping result agreed. The forward and backward witnesses need not coincide.

| n | Shortest length | Minimum A | Minimum B | Number of shortest words | Backward BFS discoveries |
|---:|---:|---:|---:|---:|---:|
| 3 | 3 | 1 | 2 | 1 | 8 |
| 4 | unreachable | — | — | 0 | 9 |
| 5 | 10 | 6 | 4 | 1 | 21 |
| 7 | 21 | 15 | 6 | 4 | 41 |
| 9 | 36 | 28 | 8 | 36 | 69 |
| 23 | 253 | 231 | 22 | 13,168,189,440,000 | 489 |
| 100 | unreachable | — | — | 0 | 201 |
| 101 | 5,050 | 4,950 | 100 | (49!)² | 10,005 |

An additional pattern emerged in the counts. For n = 2m+1 the number of shortest words matched ((m−1)!)² throughout the tested range. The complete backward graphs explored by the weighted searches had n(n−1)+2 vertices for all tested odd n. Exhausted backward graphs had 2n+1 vertices for all tested even n. These computations alone establish results only for the sizes searched.

## What the searches certify

All states are numbered from 0 to n−1. A advances by one modulo n. B fixes evens and subtracts one from odds. Words are executed left to right. None of the searches uses interval structure, conjectured lengths, a preselected target, or heuristic pruning.

* **Forward BFS, n = 3 through 23.** From the full frozenset, take direct images under both letters. A singleton represents a reset. Finish counting all singleton paths in the first successful layer. If none occurs, exhaust the queue.
* **Backward BFS, n = 3 through 101.** Start with all n singleton masks. The inverse image under A is a one-bit cyclic right rotation. For B, keep even bits and also include each kept bit's odd successor if it exists. Include the empty image. A reversed path reaches the full set exactly when the corresponding word resets to its initial singleton. The parent chain reads in execution order.
* **Two 0–1 BFS runs per odd n through 101.** Each run rebuilds the inverse graph by tabulating both maps and testing every input for membership in a frozenset's preimage. Charge one for the chosen letter and zero for the other. Put improved zero-cost neighbors at the front and unit-cost neighbors at the back. Exhaust the graph. A second ordinary BFS keeps only edges whose weight equals the increase in minimum cost. Every minimum-cost path consists of such edges by optimality of each prefix, and their weights telescope along any retained path from a source. This gives the shortest witness among all words minimizing the chosen cost, even in the presence of free cycles.
* **Counting and verification.** Sum the numbers of ways along all edges reaching the next BFS layer, including ties. Distinct letter paths from one source give distinct words by determinism. A reset word has only one target, so different inverse sources cannot double-count it. A separate scalar simulator executes each recorded word from each input and requires a common target. Only after each group of searches finishes does the runner compare costs, counts and predictions.

The tests check inverse images on every subset through n = 10, compare with direct word enumeration on tiny instances, compare forward and backward path counts through n = 15, and check both weighted searches against a forward lexicographic Dijkstra search on tuples of individual state images through n = 11. They also exercise failed and successful replays, including a nonzero target.

## Reading the CSV

Each row reports the objective, reachability, optimum cost, witness length, both letter counts, final target, shortest-word count, exploration totals, elapsed search seconds, number of starts replayed and the complete witness. Unreachable cases have blank costs and words. The weighted count includes only minimum-length words at minimum cost. Very large counts are exact decimal integers, so read them as text or Python integers to preserve precision.

`popped` counts distinct dequeued states, including a goal if reached. `discovered` counts distinct queued states including sources. In weighted rows these refer to the complete 0–1 search, excluding duplicate pops. The `tie_` fields report the subsequent shortest-length search. Timings exclude replay and CSV writing.

`comparison` checks the returned lengths, letter counts, path counts, reachability and objective-specific costs against backward BFS. Even n above 23 have only one search. `matches_costs` and `matches_count` compare with the formulas above. The runner exits unsuccessfully on any disagreement.

## Additional finite checks

Run the additional tests with

~~~sh
python3 -B experiments/refinements.py
~~~

The script builds the raw inverse graph before testing interval properties. For each odd n through 101 it uses three Dijkstra cost choices (A only, B only, both). On the transpose, distances from the full set give each fixed target's minimum. On the original graph, the cheapest vertex of size at least k reachable from any singleton gives the partial-fiber minimum. Both families yield 7,800 comparisons each. These are cost checks without returning more shortest-path witnesses.

Every possible starting endpoint and arc size, including zero and n, is checked against both raw mask transitions. This checks 358,900 steps, the parity rule for B and the complement potential. The compressed segment formula is checked on 88,400 inputs. The explicit construction is replayed on all 2,600 starting states across these odd orders. For odd n through 13 the script enumerates all 15,018 shortest-word tuples, rejects duplicates and replays each word from every input. Blank tuple counts above 13 mean this enumeration was omitted. The original search CSV still counts shortest paths through n=101.

See [refinements.csv](../results/computation/refinements.csv), [totals](../results/computation/refinements.txt) and [the main rerun transcript](../results/computation/checks.txt). Runtimes vary. The Python tests require no Lean installation.
