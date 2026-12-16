"""Reproduce the CSV. Mismatches are written before exiting with nonzero status."""

import csv
import math
from pathlib import Path
from time import perf_counter

from solvers import backward_bfs, forward_bfs, replay, weighted_bfs

OUTPUT = Path(__file__).resolve().parents[1] / 'results' / 'computation' / 'searches.csv'


def measure(n, name, solver, paid=None):
    start = perf_counter()
    result = solver(n) if paid is None else solver(n, paid)
    elapsed = perf_counter() - start
    word = result.word
    target = length = a = b = None
    verified = 0
    if word is not None:
        target = replay(n, word)
        verified = n
        length, a, b = len(word), word.count('A'), word.count('B')
        if result.cost != (length if paid is None else word.count(paid)):
            raise AssertionError((n, name, 'incorrect witness cost'))
    elif result.cost is not None or result.shortest_count:
        raise AssertionError((n, name, 'missing witness'))
    return dict(n=n, search=name, minimize=paid or 'length', reachable=word is not None,
                cost=result.cost, length=length, A=a, B=b, target=target,
                shortest_count=result.shortest_count, popped=result.popped,
                discovered=result.discovered, tie_popped=result.tie_popped,
                tie_discovered=result.tie_discovered, seconds=f'{elapsed:.8f}',
                verified_starts=verified, word=word)


def compare(rows):
    n = rows[0]['n']
    baseline = rows[0]
    same = all(all(r[k] == baseline[k] for k in
                   ('reachable', 'length', 'A', 'B', 'shortest_count')) and
               r['cost'] == baseline[r['minimize']] for r in rows)
    predictions = (n * (n - 1) // 2, (n - 1) * (n - 2) // 2, n - 1) if n % 2 else (None,) * 3
    count = math.factorial((n - 3) // 2) ** 2 if n % 2 else 0
    for r in rows:
        r['comparison'] = ('agree' if same else 'disagree') if len(rows) > 1 else 'single search'
        r['matches_costs'] = (r['length'], r['A'], r['B']) == predictions
        r['matches_count'] = r['shortest_count'] == count


def main():
    rows = []
    for n in range(3, 102):
        group = [measure(n, 'backward', backward_bfs)]
        if n <= 23:
            group.append(measure(n, 'forward', forward_bfs))
        if n % 2:
            for paid in ('A', 'B'):
                group.append(measure(n, 'weighted_' + paid, weighted_bfs, paid))
        compare(group)
        rows.extend(group)
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    with OUTPUT.open('w', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0]), lineterminator='\n')
        writer.writeheader()
        writer.writerows(rows)
    failed = [(r['n'], r['search']) for r in rows
              if r['comparison'] == 'disagree' or not r['matches_costs'] or not r['matches_count']]
    print(f"{len(rows)} searches, {sum(r['reachable'] for r in rows)} witnesses, "
          f"{sum(r['verified_starts'] for r in rows)} individual starts checked")
    print(f"Discrepancies: {failed}")
    if failed:
        raise SystemExit(1)


if __name__ == '__main__':
    main()
