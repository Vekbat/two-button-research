# P2560 · Reviewed contribution for TheoremDB

## What did you try?

Count crossings of the left endpoint of a circular preimage to bound each letter separately. Formalize the result in Lean 4.

## Outcome, evidence and scope

Succeeded · Reported by me · Whole problem · All integers n ≥ 3.

## Result summary

The automaton synchronizes exactly for odd n. For odd n every word resetting to y requires at least n−1 copies of B and (n−1)(n−2)/2 + y copies of A. These minima are attained together. Thus the minimum length is n(n−1)/2 + y for prescribed output y, and n(n−1)/2 for unrestricted output. The theorem has been checked locally in Lean 4.24.0.

## Argument or research notes

Let n ≥ 3. Read words left to right. For even n, follow the two tokens starting at 0 and 2. Rotation preserves directed difference two modulo n. Since n is even, tokens at this difference have the same parity even across the wrap, so B subtracts the same amount from both. The difference stays nonzero since n ≥ 4.

For odd n write n = 2m+1 with m ≥ 1 and put p = n−1. Let C = BAB. The first B leaves only even states. On them AB fixes every state except p, which goes to 0. Thus C leaves even states at most n−3. On these, A^(n−1)C sends 0 to 0 via p, and positive x to x−2 via x−1. Consequently W = C(A^(n−1)C)^(m−1) resets to 0, including W = BAB for n = 3. It has 2m copies of B and m+(m−1)(n−1) = (m−1)n+1 copies of A, totaling mn = n(n−1)/2. Append A^y to reset to any y.

For the lower bound, take any word w resetting to y. Start at S₀ = {y} and read w backwards using full preimages. Each set is precisely the inputs sent to y by the suffix read so far. Hence the first full set occurs at some T ≤ |w|. The empty set is absorbing and cannot occur. Counts up to T lower-bound the corresponding counts in w.

Track the residues of [L,R) with 0 ≤ R−L ≤ n, starting at [y,y+1). The size is R−L. An inverse A subtracts one from each boundary and preserves size. Let e(t) be the parity of the least nonnegative residue of t modulo n. Then F(x) = x−e(x) reduces to B(x mod n). For integers x,t one has F(x) ≥ t exactly when x ≥ t+e(t), by checking x below, equal to and above t. Apply this to both boundaries of every translate [L+qn,R+qn). Since e is n-periodic, inverse B sends the two boundaries to G(L), G(R), where G(t) = t+e(t). This map is nondecreasing and G(L+n) = G(L)+n, so the length stays in [0,n]. Its change is e(R)−e(L), at most one. Thus reaching size n requires at least n−1 inverse B steps.

Every B-preimage consists of whole pairs {2i,2i+1}, 0 ≤ i < m, and possibly {p}. Its size is odd precisely when it contains p. Also p belongs to a B-preimage exactly when it belonged to the previous set, since B(p) = p.

For s = 2,…,n let t_s be the first time the size is at least s. Since a step gains at most one, that step goes from s−1 to s and is an inverse B. Thus t₂ < t₃ < … < t_n = T even if intervening steps shrink the set. At t_(2j) the set omits p and at t_(2j+1) it contains p. Each of these m disjoint passages therefore includes an entry of p, even if y = p.

Let ℓ be the least nonnegative residue of the tracked L, also at full size. Only inverse A can introduce p. Shifting a nonempty proper interval back one adds just the residue of L−1, so entry forces ℓ to go from 0 to p. Count all such inverse A crossings by c. At time T we have c ≥ m.

If a counts inverse A steps, then a+ℓ ≥ y+cn. Indeed a+ℓ starts at y, gains n on a crossing, and is unchanged on every other inverse rotation. Inverse B cannot decrease ℓ since it increments only odd residues and p is even. At T, ℓ ≤ n−1, so a ≥ y+mn−(n−1) = y+(m−1)n+1. Together with the B bound this gives |w| ≥ y+mn ≥ n(n−1)/2. The construction attains equality for each fixed y.

The July records R158–R160 give the even obstruction, an upper bound and numerical evidence. R5993/R5994 previously announced the threshold using a potential. The public entries examined omit its formula. This argument makes no priority claim. For the general interval method see D. Eppstein, Reset Sequences for Monotonic Automata, Lemma 1, https://doi.org/10.1137/0219033.

## Model participation

The contributor supplied the crossing strategy. OpenAI GPT-6.3 Astra developed and verified the proof with computational, adversarial and Lean assistance. Anthropic Claude Opus 5.5 independently derived a second argument. Google Gemini 4 Neon reviewed this argument based on crossings before submission.
