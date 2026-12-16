# The reset threshold of the two-button automaton

## 1. Statement

Let $n\ge3$ and $Q=\lbrace 0,\ldots,n-1\rbrace$. Allow the empty word, which acts as the identity. Read words from left to right, with $A(i)=(i+1)\bmod n$ and $B(i)=i-(i\bmod 2)$. A word resets if its image on $Q$ is a singleton. Write $a(w),b(w)$ for its letter counts.

**Theorem.** For even $n$ there is no reset word. For odd $n=2m+1$ every reset word satisfies

$$
 b(w)\ge n-1,\qquad a(w)\ge (m-1)n+1=\frac{(n-1)(n-2)}2.
$$

Both minima are attained by the same word, so the minimum length is $mn=n(n-1)/2$.

The bounds concern every word, whatever its target. Sections 2–5 suffice for the theorem. Later sections give refinements.

## 2. Even order

Start two trajectories at 0 and 2. Rotation preserves their directed difference modulo $n$. With even $n$, any two states at directed difference two have the same parity, including across the join of the circle. Thus $B$ subtracts the same amount from both. Their directed difference remains two by induction. It is nonzero since $n\ge4$, so synchronization is impossible.

## 3. Odd order and an upper bound

Fix $n=2m+1$ with $m\ge1$. Put $C=BAB$. The word

$$
 W=C(A^{n-1}C)^{m-1}
$$

resets to 0. Indeed, after the first $B$ every state is even. On even states $AB$ fixes $0,2,\ldots,n-3$ and sends $n-1$ to 0. Thus $C$ leaves only even states at most $n-3=2(m-1)$. On these states $A^{n-1}C$ maps 0 to 0, since the rotation takes 0 to $n-1$, and maps each positive $x$ to $x-2$, since $x-1$ is odd and $AB$ then fixes $x-2$. After $m-1$ repetitions all states have reached 0. This includes $m=1$ with no repetitions.

There are $2m=n-1$ letters $B$ and $m+(m-1)(n-1)=(m-1)n+1$ letters $A$. Their sum is $mn$.

## 4. Full inverse images

For a word resetting to any $y$, begin at $\lbrace y\rbrace$ and process letters in reverse order, replacing $S$ by $f^{-1}S=\lbrace x:f(x)\in S\rbrace$. This is the fiber of $y$ under the suffix processed so far, by composition. The final set is $Q$. The empty set remains empty and $Q$ remains full, so no empty set occurs and we may stop at the first full set. Any unprocessed letters contribute nonnegative costs.

Write $[L,R)_n$ for the residues of the integers $L,\ldots,R-1$, with $0\le R-L\le n$. Its size is $k=R-L$, even when the two boundary residues agree. Let $\bar t$ be the least nonnegative residue of $t$ modulo $n$ and let $e(t)=\bar t\bmod 2$. Parity is always taken **after** reduction. We have

$$
 A^{-1}[L,R)_n=[L-1,R-1)_n,\qquad
 B^{-1}[L,R)_n=[L+e(L),R+e(R))_n.
$$


To prove the second rule, lift $B$ to $F(x)=x-e(x)$ on the integers. For every integer $t$,

$$
 F(x)\ge t\quad\Longleftrightarrow\quad x\ge t+e(t).
$$

For $x<t$ this fails on both sides, for $x>t$ it holds on both, and at $x=t$ it holds exactly when $e(t)=0$. Apply this twice to each translate $[L+qn,R+qn)$, $q\in\mathbb Z$. Since $e$ is $n$-periodic, the resulting intervals are exactly the translates of the claimed interval. The map $t\mapsto t+e(t)$ is nondecreasing and commutes with translation by $n$, so the new length lies in $[0,n]$. This also proves closure at length 0 or $n$. Induction from $[y,y+1)_n$ now proves the interval representation.

In particular $A^{-1}$ preserves size and $B^{-1}$ changes it by $e(R)-e(L)\in\lbrace -1,0,1\rbrace$. Growth from 1 to $n$ costs at least $n-1$ letters $B$, even allowing contractions.

## 5. The rotation cost

Write $p=n-1$. Every $B$-preimage is a union of pairs $\lbrace 2i,2i+1\rbrace$ for $0\le i<m$, possibly together with $\lbrace p\rbrace$. Its size is odd exactly when it contains $p$. Also $p\in B^{-1}S$ exactly when $p\in S$, since $B(p)=p$.

For $2\le k\le n$ let $t_k$ be the first time the reverse set has size $k$. Since upward steps are at most one, these times exist, are strictly increasing, and each is a $B^{-1}$ step. In particular, at $t_{2j}$ the set omits $p$ and at $t_{2j+1}$ it contains $p$, for every $1\le j\le m$. The $m$ disjoint step ranges $(t_{2j},t_{2j+1}]$ must each include an entry of $p$. This holds even if size drops in between, and includes the final step to size $n$.

Only $A^{-1}$ can introduce $p$. For a nonempty proper arc this shift adds just the residue $\overline{L-1}$ and loses just $\overline{R-1}$. Hence entry requires $\bar L=0$ just before the step. Call such an $A^{-1}$ step a crossing. At least $m$ crossings are necessary.

Keep the same integer lift throughout. After a crossing from $qn$ to $qn-1$, the next crossing must start at or below $(q-1)n$. Indeed $B^{-1}$ can move the left boundary up by one only at odd residues, whereas $qn-1$ has the **even** residue $n-1$. It can never move back across this boundary. This last observation is essential. Nondecrease under $B^{-1}$ alone would not exclude a repeat at the same multiple. Between the two crossings at least $n-1$ intervening decrements are therefore needed, and the second crossing costs another one. From $L=y$ the first crossing costs at least $y+1$ decrements. Consequently

$$
 a(w)\ge y+1+(m-1)n.
$$

Dropping $y\ge0$ proves the theorem together with Sections 3–4. In fact appending $A^y$ to $W$ attains this target-specific bound and the same minimum number of $B$ letters for **every** $y$.

### A local certificate for the same argument

Normalize the left endpoint to $\ell\in[0,n-1]$ after each step. Let $a,b$ count letters read backwards, $c$ count crossings, and $k$ denote the arc size. The following inequalities hold at every step through the first full set:

$$
 k\le b+1,\qquad y+cn\le a+\ell,\qquad
 k\le 2c+2,\qquad
 k=2c+2\ \Longrightarrow\ \ell+k<n.
$$

Initially $\ell=y,k=1,c=0$. Under a shift, $a+\ell$ is unchanged except for a gain of $n$ at a crossing. A shift without crossing decreases $\ell$, and a crossing raises the size ceiling by two. Under a $B$-preimage, $\ell$ cannot decrease or wrap, and the size can gain at most one. At the ceiling $p$ is absent, so growth to odd size is impossible. On landing at the ceiling the result is an even $B$-preimage, excluding $p$, which is precisely $\ell+k<n$. These observations prove the certificate by induction. At $k=2m+1$ it gives $c\ge m$ and the same two bounds. This proof can also continue past the first full set if a crossing always means a tracked left endpoint rotating from 0 to $n-1$, even when no state enters.

## 6. All shortest words

**Corollary.** Exactly $((m-1)!)^2$ distinct shortest words exist, all ending at state 0.

Indeed equality forces $y=0$ and every inverse $B$ to grow the arc by one. There are no spare letters after the first full set. Growth leaves the left endpoint unchanged. Let $x_r$ be its normalized value just before the growth from size $r$ to $r+1$ for $1\le r\le 2m$. By the endpoint rule $x_r$ must be even and $\overline{x_r+r}$ odd. Equivalently,

$$
 x_r\in
 \begin{cases}
 \lbrace 0,2,\ldots,n-r-2\rbrace, &r\text{ odd},\\
 \lbrace n-r+1,n-r+3,\ldots,n-1\rbrace, &r\text{ even}.
 \end{cases}
$$

For odd $r$ the sum must be below $n$, for even $r$ it must wrap. The first rotation run, before the first growth, has length at least the least nonnegative residue of $-x_1$. Between consecutive growths $x_{r+1}>x_r$ for odd $r$ and $x_{r+1}<x_r$ for even $r$, by the displayed ranges. Therefore the least rotation cost between them is $x_r-x_{r+1}+n$ for odd $r$ and $x_r-x_{r+1}$ for even $r$. These costs sum to $mn+x_1-x_{2m}$.

Equality with $(m-1)n+1$ requires $x_1=0,\ x_{2m}=n-1$, all runs minimal, and no initial rotations. Conversely every independent choice of the intermediate values gives a valid reverse path by taking exactly these runs. Different tuples give distinct words because the reverse trajectory from 0 is deterministic for a given word. The even indices $2j$ with $1\le j<m$ have $j$ choices each. The odd indices $2j+1$ with $1\le j<m$ have $m-j$ choices each. Multiplication gives the result, with empty products equal to one.

## 7. A partial synchronization refinement

For odd $n$, ask only that some output have at least $k$ original states in its fiber, where $1\le k\le n$. The simultaneous minimum for $B$ is $k-1$. The simultaneous minimum for $A$ is

$$
 d_k=
 \begin{cases}
 0 & k=1,2,\\
 (j-1)n+1 & k=2j+1,\quad 1\le j\le m,\\
 (j-2)n+2j+1 & k=2j,\quad 2\le j\le m.
 \end{cases}
$$

Thus the minimum total length is $k-1+d_k$. For the lower bounds stop at the first size $k$ in reverse. The preceding proof applies up to this time. For odd $k=2j+1$ it requires $j$ crossings. For even $k=2j\ge4$ there have been at least $j-1$ crossings, and this even $B$-preimage has $\ell\le n-k-1$. Hence $a\ge(j-1)n-(n-k-1)$.

For attainment start in reverse at 0. Sizes 1 and 2 are immediate. In the reverse of $W$, the first three letters $BAB$ give size 3 at left endpoint $n-1$. From any odd size $s\le n-2$ there, the next $A^{n-1}$ moves the endpoint to 0, $B$ grows to $s+1$, $A$ crosses, and $B$ grows to $s+2$ by the displayed growth ranges. This realizes every odd target size at the stated costs. To reach $2j$ instead, stop at $2j-1$ there and use only $2j$ more inverse rotations to reach $\ell=n-1-2j$, then one inverse $B$ grows to $2j$. This attains both bounds. The chosen arc may depend on the word. No claim about merging a prescribed subset is needed.

## 8. A second proof via a smaller Černý automaton

This derivation uses forward images. It was obtained independently in the blind proof attempt. A related block reduction and the classical letter-count lemma occur in Gusev's work on a different family (see [the bibliography](SOURCES.md)). Here all possible gaps between compressions are handled.

Write $q=m+1$, so $n=2q-1$. Delete initial and final rotations from a reset word, reduce the remaining runs of $A$ modulo $n$, and coalesce consecutive $B$ letters. These operations preserve resetting and increase neither count. Initial rotations permute $Q$, final rotations preserve image size, $A^n$ is the identity and $B^2=B$. A reset must use $B$. Thus the shortened word has the form $B(A^{k_1}B)\cdots(A^{k_t}B)$ with $1\le k_i\le n-1$.

After each $B$ identify state $2x$ with $x\in\lbrace 0,\ldots,q-1\rbrace$. The initial $B$ gives the whole smaller set. There, let $u$ add one modulo $q$ and $v$ send $q-1$ to 0 while fixing all other states. The segment $A^kB$ acts as follows.

| Gap | Induced action on $x$ | Word on the smaller set |
|---|---|---|
| $k=2d$, $1\le d\le q-1$ | $(x+d)\bmod q$ | $u^d$ |
| $k=2d+1$, $0\le d\le q-2$ | $(x+d)\bmod(q-1)$ | $v(uv)^d$ |

For the first line, $2(x+d)$ either stays even or wraps once to $2(x+d-q)+1$, which rounds down. For the second, $2(x+d)+1$ either rounds down before any wrap or wraps once to $2(x+d-q+1)$. On $\lbrace 0,\ldots,q-2\rbrace$, $uv$ adds one modulo $q-1$. These statements include $q=2$.

Let $r,p$ count the even and odd gaps respectively, and put $\alpha=\sum d$. The smaller word resets and uses $\alpha$ rotations. The shortened original word has exactly $2\alpha+p$ letters $A$ and $1+r+p$ letters $B$. An even gap is a permutation. An odd gap identifies only 0 and $q-1$ and its image excludes $q-1$. Thus at least $q-1$ odd gaps must reduce size, and two such reductions must have an even gap between them. Hence $p\ge q-1$ and $r\ge q-2$.

For completeness, any resetting word in $u,v$ uses at least $(q-1)(q-2)$ rotations. Lift each starting token $i$ to an integer initially equal to $i$, increasing it by one on every $u$ and on $v$ exactly when it is at residue $q-1$. Let $\beta_i$ count that token's moves on $v$. Consider consecutive lifted gaps, including the gap to the first lift plus $q$ from the last. They start at 1, sum to $q$, decrease by at most one at a time, and remain zero once zero because coincident residues move together. At reset all gaps are multiples of $q$, so exactly one gap is $q$. With indices cyclic, its value is $1+\beta_{i+1}-\beta_i=q$. Thus some token makes at least $q-1$ moves on $v$. Each returns it to 0, and at least $q-1$ rotations are needed before it can do so again. This proves the rotation bound without assuming a reset threshold.

Substitution gives $a\ge2(q-1)(q-2)+q-1=(n-1)(n-2)/2$ and $b\ge1+(q-2)+(q-1)=n-1$. Together with Sections 2–3 this is a second proof.

## 9. A potential on complements

The public August announcement describes a potential but omits its formula. Here is one explicit realization derived from Section 5. It need not coincide with the announced one.

For a nonempty arc $S$ of size $k$ and normalized left endpoint $\ell$, let $h$ be the least nonnegative integer such that $k\le 2h+2$ and equality implies $\ell+k<n$. Equivalently

$$
 h=\lfloor(k-1)/2\rfloor+\mathbf{1}_{\lbrace k\ {\rm even},\ \ell+k\ge n\rbrace}.
$$

Put $D=nh-\ell+k-1$ and assign to the complement $T=Q\setminus S$ the value $P(T)=\max(0,mn-D)$. At $k=n$ one has $h=m$, hence $P(\varnothing)=0$ regardless of representation. Define $P(Q)=mn+n$ for $S=\varnothing$.

Under a backward step with nonempty result, the size-ceiling argument of Section 5 works starting with $c=h$. Thus $h'$ is at most $h$ plus one for a crossing and at most $h$ otherwise. In a rotation $\ell'=\ell-1+n\mathbf 1_{\rm crossing}$ and $k'=k$. In a compression $\ell'\ge\ell$ and $k'\le k+1$. Consequently $D'\le D+1$ and $P(T')\ge P(T)-1$. Taking preimages commutes with complementation. Steps to $S=\varnothing$ also obey the inequality because $D\ge-(n-1)$ for nonempty $S$, and the empty fiber is absorbing. From a singleton $S=\lbrace y\rbrace$ the complement starts at $mn+y$. Its arrival at the empty complement costs at least that many steps.
