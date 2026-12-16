"""Finite checks of the extra results in PROOF.md, using only Python 3.10+."""
import csv
import heapq
import itertools
import math
from collections import deque
from pathlib import Path
from time import perf_counter

from solvers import inverse_edges, replay


def require(test, *context):
    if not test:
        raise AssertionError(context)


def distances(graph, roots, prices):
    """Dijkstra on a finite labelled graph. No length or target formula used."""
    costs = {x: 0 for x in roots}
    todo = [(0, x) for x in costs]
    heapq.heapify(todo)
    while todo:
        d, x = heapq.heappop(todo)
        if d != costs[x]:
            continue
        for letter, y in graph[x]:
            candidate = d + prices[letter]
            if y not in costs or candidate < costs[y]:
                costs[y] = candidate
                heapq.heappush(todo, (candidate, y))
    return costs


def raw_graph(n):
    full = (1 << n) - 1
    evens = sum(1 << i for i in range(0, n, 2))
    roots = [1 << i for i in range(n)]
    graph = {}
    q = deque(roots)
    while q:
        x = q.popleft()
        if x not in graph:
            graph[x] = inverse_edges(x, n, full, evens)
            q.extend(y for _, y in graph[x])
    incoming = {x: [] for x in graph}
    for x, edges in graph.items():
        for letter, y in edges:
            incoming[y].append((letter, x))
    return roots, full, graph, incoming


def cost_A(n, k):
    j = k // 2
    if k < 3:
        return 0
    if k % 2:
        return (j - 1) * n + 1
    return (j - 2) * n + k + 1


def check_distances(n, roots, full, graph, incoming):
    m = n // 2
    for pa, pb in [(1, 0), (0, 1), (1, 1)]:
        prices = dict(A=pa, B=pb)
        # From the full vertex in the transpose to each particular singleton.
        fixed = distances(incoming, [full], prices)
        for y, mask in enumerate(roots):
            d = pa * ((m-1)*n + 1 + y) + pb * (n-1)
            require(fixed[mask] == d, 'target', n, y, prices)
        free = distances(graph, roots, prices)
        best = [math.inf] * (n+1)
        for mask, d in free.items():
            k = mask.bit_count()
            best[k] = min(best[k], d)
        for k in range(n, 0, -1):
            if k < n:
                best[k] = min(best[k], best[k+1])
            require(best[k] == pa*cost_A(n, k) + pb*(k-1), 'partial', n, k, prices)


def arc(n, left, k):
    bits = ((1 << k) - 1) << (left % n)
    return (bits & ((1 << n)-1)) | (bits >> n)


def check_intervals(n, graph):
    """Each possible lift representative. One raw check per letter and arc."""
    m = n // 2
    def potential(l, k):
        if not k:
            return m*n + n
        h = (k-1)//2 + int(k % 2 == 0 and l+k >= n)
        return max(0, m*n - (n*h - l + k-1))

    total = 0
    for l in range(n):
        for k in range(n+1):
            mask = arc(n, l, k)
            before = potential(l, k)
            dl, dr = l % 2, ((l+k) % n) % 2
            for letter, image in graph[mask]:
                if letter == 'A':
                    nl, nk = (l-1) % n, k
                else:
                    nl, nk = l+dl, k+dr-dl
                require(0 <= nl < n and 0 <= nk <= n, 'endpoints', n, l, k)
                require(image == arc(n, nl, nk), 'arc', n, l, k, letter)
                require(potential(nl, nk) >= before-1, 'potential', n, l, k, letter)
                if letter == 'B':
                    require((nk % 2) == (image >> (n-1)), 'parity', n, l, k)
                total += 1
    return total


def check_reduction(n):
    q = (n+1)//2
    total = 0
    for k in range(1, n):
        for x in range(q):
            actual = ((2*x + k) % n) // 2
            predicted = (x + k//2) % (q - k % 2)
            require(actual == predicted, 'block', n, x, k)
            total += 1
    return total


def check_tuples(n):
    """Enumerate the count proof's choices for small n and replay every word."""
    m = n//2
    choices = [range(n-r+1, n, 2) if r%2 == 0 else range(0, n-r, 2)
               for r in range(2, n-1)]
    words = set()
    for t in itertools.product(*choices):
        x = (0, *t, n-1)
        reverse = 'B' + ''.join('A'*((i-j) % n) + 'B' for i, j in zip(x, x[1:]))
        w = reverse[::-1]
        require(len(w) == m*n and replay(n, w) == 0, 'tuple', n, t)
        require(w not in words, 'collision', n, t)
        words.add(w)
    require(len(words) == math.factorial(m-1)**2, 'count', n)
    return len(words)


def main():
    out = Path(__file__).resolve().parents[1] / 'results/computation/refinements.csv'
    out.parent.mkdir(parents=True, exist_ok=True)
    rows = []
    for n in range(3, 102, 2):
        start = perf_counter()
        roots, full, graph, incoming = raw_graph(n)
        require(len(graph) == n*(n-1)+2, 'graph', n)
        check_distances(n, roots, full, graph, incoming)
        arcs = check_intervals(n, graph)
        blocks = check_reduction(n)
        tuples = check_tuples(n) if n <= 13 else None
        canonical = 'BAB' + ('A'*(n-1) + 'BAB')*(n//2-1)
        require(replay(n, canonical) == 0, 'construction', n)
        rows.append(dict(n=n, vertices=len(graph), fixed_target_checks=3*n,
                         partial_checks=3*n, arc_transitions=arcs,
                         reduced_block_checks=blocks, tuple_words_replayed=tuples,
                         canonical_starts=n, seconds=f'{perf_counter()-start:.8f}'))
    with out.open('w', newline='') as f:
        csvout = csv.DictWriter(f, fieldnames=list(rows[0]), lineterminator='\n')
        csvout.writeheader()
        csvout.writerows(rows)
    for col in list(rows[0])[2:-1]:
        print(col, sum(row[col] or 0 for row in rows))
    print('All refinement checks passed.')


if __name__ == '__main__':
    main()
