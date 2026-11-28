# OeisA361033: working notes

## Plan
Write v(m) for the 2-adic valuation `multiplicity 2 m` (in this Mathlib, `multiplicity` on ℕ is ℕ-valued).
- v((2q)!) = v(q!) + q, so v((4n)!) = v(n!) + 3n.
- A361033: v(a) + v(n!) + 3 v((n+1)!) = 0 + v(n!) + 3n. That gives v(a) = 3(n - v((n+1)!)).
- A361034: v(2520) = 3, so v(a) = 3(n + 1 - v((n+2)!)).
- v(m!) < m for m ≥ 1, and v(m!) + 1 = m ↔ m is a power of 2. Proved by strong induction
  using v(m!) = v((m/2)!) + m/2 and splitting on the parity of m.
- For a ≠ 0, Odd a ↔ v(a) = 0.

## Proved so far
Both theorems are proved in Solution.lean: it compiles with no sorry, and `prover judge` printed ACCEPTED.
The helpers are in the namespace `OeisA361033Aux`.

## Dead ends
None. The only snag was that `multiplicity_mul` is ambiguous, so the proof uses `Nat.multiplicity_mul`.

## Open holes
None.
