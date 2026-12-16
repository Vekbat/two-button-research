"""Exact searches for the two-letter automaton. No conjectured bounds are used."""

from collections import deque
from dataclasses import dataclass


@dataclass(frozen=True)
class Search:
    cost: int | None
    word: str | None
    popped: int
    discovered: int
    shortest_count: int
    tie_popped: int | None = None
    tie_discovered: int | None = None


def trace(parent, node, *, forward=False):
    """An inverse search records the first letter of a suffix, in reading order."""
    letters = []
    while parent[node] is not None:
        node, letter = parent[node]
        letters.append(letter)
    if forward:
        letters.reverse()
    return ''.join(letters)


def forward_bfs(n):
    """Direct images of frozensets. Count paths to all minimum-depth singletons."""
    initial = frozenset(range(n))
    queue = deque([initial])
    parent = {initial: None}
    depth = {initial: 0}
    ways = {initial: 1}
    optimum = witness = None
    popped = count = 0
    while queue:
        states = queue.popleft()
        popped += 1
        d = depth[states]
        if len(states) == 1:
            if optimum is None:
                optimum = d
                witness = trace(parent, states, forward=True)
            count += ways[states]
        if optimum is None:
            a = frozenset((i + 1) % n for i in states)
            b = frozenset(i - i % 2 for i in states)
            for letter, child in (('A', a), ('B', b)):
                if child not in parent:
                    queue.append(child)
                    parent[child] = states, letter
                    depth[child] = d + 1
                    ways[child] = ways[states]
                elif depth[child] == d + 1:
                    ways[child] += ways[states]
        if optimum is not None and (not queue or depth[queue[0]] > optimum):
            break
    return Search(optimum, witness, popped, len(parent), count)


def inverse_edges(mask, n, full, evens):
    a = (mask >> 1) | ((mask & 1) << (n - 1))
    fixed = mask & evens
    b = fixed | ((fixed << 1) & full)
    return (('A', a), ('B', b))


def backward_bfs(n):
    """Bit-mask inverse images from every singleton, including odd targets."""
    full = (1 << n) - 1
    evens = sum(1 << i for i in range(0, n, 2))
    queue = deque(1 << i for i in range(n))
    parent = {state: None for state in queue}
    depth = {state: 0 for state in queue}
    ways = {state: 1 for state in queue}
    popped = 0
    while queue:
        state = queue.popleft()
        popped += 1
        if state == full:
            return Search(depth[state], trace(parent, state), popped, len(parent), ways[state])
        for letter, child in inverse_edges(state, n, full, evens):
            d = depth[state] + 1
            if child not in parent:
                queue.append(child)
                parent[child] = state, letter
                depth[child] = d
                ways[child] = ways[state]
            elif depth[child] == d:
                ways[child] += ways[state]
    return Search(None, None, popped, len(parent), 0)


def weighted_bfs(n, paid):
    """Minimize uses of paid by 0-1 BFS, then minimize length on tight edges."""
    if paid not in ('A', 'B'):
        raise ValueError(paid)
    full = frozenset(range(n))
    # Explicit function tables, independent of inverse_edges.
    tables = {'A': [*range(1, n), 0], 'B': [2 * (i // 2) for i in range(n)]}
    roots = [frozenset([i]) for i in range(n)]
    dist = dict.fromkeys(roots, 0)
    queue = deque(roots)
    graph = {}
    while queue:
        state = queue.popleft()
        if state in graph:  # already settled
            continue
        graph[state] = []
        for letter, table in tables.items():
            child = frozenset(i for i, image in enumerate(table) if image in state)
            weight = int(letter == paid)
            graph[state].append((child, letter, weight))
            candidate = dist[state] + weight
            if child not in dist or candidate < dist[child]:
                dist[child] = candidate
                if weight:
                    queue.append(child)
                else:
                    queue.appendleft(child)
    if full not in dist:
        return Search(None, None, len(graph), len(dist), 0)

    queue = deque(roots)
    parent = dict.fromkeys(roots)
    length = dict.fromkeys(roots, 0)
    ways = dict.fromkeys(roots, 1)
    tie_popped = 0
    while queue:
        state = queue.popleft()
        tie_popped += 1
        if state == full:
            return Search(dist[full], trace(parent, full), len(graph), len(dist),
                          ways[full], tie_popped, len(parent))
        for child, letter, weight in graph[state]:
            if dist[child] != dist[state] + weight:
                continue
            if child not in parent:
                queue.append(child)
                parent[child] = state, letter
                length[child] = length[state] + 1
                ways[child] = ways[state]
            elif length[child] == length[state] + 1:
                ways[child] += ways[state]
    raise AssertionError("finite optimum without a tight path")


def replay(n, word):
    """Scalar simulation from every input, independent of the search algorithms."""
    targets = set()
    for start in range(n):
        state = start
        for letter in word:
            if letter == 'A':
                state += 1
                if state == n:
                    state = 0
            elif letter == 'B':
                if state & 1:
                    state -= 1
            else:
                raise ValueError(letter)
        targets.add(state)
    if len(targets) != 1:
        raise ValueError(f"n={n}, witness reaches multiple targets: {targets}")
    return targets.pop()
