"""Independent small-instance and regression checks using only the standard library."""

import heapq
import itertools
import unittest

from solvers import backward_bfs, forward_bfs, inverse_edges, replay, weighted_bfs


def direct_oracle(n, paid):
    """Forward lexicographic Dijkstra on tuples retaining one image per input."""
    initial = tuple(range(n))
    queue = [(0, 0, initial)]
    visited = set()
    while queue:
        cost, length, images = heapq.heappop(queue)
        if images in visited:
            continue
        visited.add(images)
        if len(set(images)) == 1:
            return cost, length
        for letter in 'AB':
            child = tuple((i+1) % n if letter == 'A' else i & ~1 for i in images)
            heapq.heappush(queue, (cost + int(letter == paid), length + 1, child))
    return None, None


class Searches(unittest.TestCase):
    def test_inverse_masks(self):
        for n in range(3, 11):
            full = (1 << n) - 1
            evens = sum(1 << i for i in range(0, n, 2))
            for mask in range(full + 1):
                for letter, image in inverse_edges(mask, n, full, evens):
                    for i in range(n):
                        target = (i+1) % n if letter == 'A' else i - i % 2
                        self.assertEqual((image >> i) & 1, (mask >> target) & 1)

    def test_enumerate_words(self):
        for n, stop in ((3, 3), (4, 10), (5, 10)):
            winners = []
            for length in range(stop + 1):
                for word in itertools.product('AB', repeat=length):
                    images = list(range(n))
                    for letter in word:
                        if letter == 'A':
                            images = [(i+1) % n for i in images]
                        else:
                            images = [i & ~1 for i in images]
                    if len(set(images)) == 1:
                        winners.append(''.join(word))
                if winners:
                    break
            for solver in (forward_bfs, backward_bfs):
                result = solver(n)
                self.assertEqual(result.shortest_count, len(winners))
                if winners:
                    self.assertIn(result.word, winners)
                    self.assertEqual(result.cost, len(winners[0]))
                else:
                    self.assertIsNone(result.word)

    def test_weighted_vs_forward_dijkstra(self):
        for n in range(3, 12):
            for paid in 'AB':
                result = weighted_bfs(n, paid)
                actual = result.cost, len(result.word) if result.word else None
                self.assertEqual(actual, direct_oracle(n, paid))
                if result.word:
                    replay(n, result.word)

    def test_forward_backward_counts(self):
        for n in range(3, 16):
            fw, bw = forward_bfs(n), backward_bfs(n)
            self.assertEqual((fw.cost, fw.shortest_count), (bw.cost, bw.shortest_count))
            if fw.word:
                replay(n, fw.word)
                replay(n, bw.word)
        self.assertEqual(backward_bfs(7).shortest_count, 4)
        self.assertEqual(backward_bfs(9).shortest_count, 36)

    def test_replay(self):
        self.assertEqual(replay(3, 'BAB'), 0)
        self.assertEqual(replay(3, 'BABA'), 1)
        with self.assertRaises(ValueError):
            replay(5, 'BAB')
        with self.assertRaises(ValueError):
            replay(5, 'C')


if __name__ == '__main__':
    unittest.main()
