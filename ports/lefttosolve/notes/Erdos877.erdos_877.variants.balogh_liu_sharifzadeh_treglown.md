# Erdos877.erdos_877.variants.balogh_liu_sharifzadeh_treglown

## Statement check

`Tendsto (fun n => logb 2 (fm n) / n) atTop (nhds (1/4))`, where `fm n` counts the
maximal sum-free subsets of `{1..n}` (`IsMaximalSumFree`: subset of `Icc 1 n`, sum-free,
and maximal among sum-free subsets of `Icc 1 n`). This matches the informal statement
`f_m(n) = 2^{(1/4+o(1))n}` [BLST15]. `fm n ≥ 1` for every n (a maximal set exists, e.g. by
extending the empty set), so `logb` behaves as expected. It is not vacuous or trivially true,
and nothing suggests it is false: the theorem is a published result (BLST15, PAMS).

## Mathematical content

Two directions:

1. **Lower bound** `liminf ≥ 1/4` (Cameron–Erdős): take the odd numbers or the interval
   `(n/2, n]` and modify it. The standard construction: for each subset S of a set of about n/4
   numbers in the upper half, take a "pairing" structure so that different S extend to different
   maximal sum-free sets. Needs an injection from about 2^{n/4} choices to maximal sets. This is
   elementary but fiddly: one must show the extensions are distinct maximal sets.
2. **Upper bound** `limsup ≤ 1/4` (BLST15): this is the hard part. The proof uses
   - the hypergraph/graph container method for sum-free sets (Green 2005; Sapozhenko),
     giving 2^{o(n)} containers, each with o(n²) Schur triples, covering all sum-free sets;
   - Green's arithmetic removal lemma (relying on Fourier analysis / a regularity lemma) to
     say each container is close to a large sum-free set;
   - a stability result: near-maximum sum-free sets in [n] are close to the odd numbers or
     to the top interval (n/2, n];
   - a bound on the number of maximal independent sets in graphs (Moon–Moser type,
     ≤ 3^{N/3}) applied to link graphs, plus a careful counting to get exponent 1/4.

None of the container theorem, the arithmetic removal lemma, or the stability theorem for
sum-free sets is in Mathlib (only `IsSumFree` basics and Roth/corners-type material in
`Mathlib/Combinatorics/Additive`). Even the weaker Łuczak–Schoen bound `c < 1/2`
(variant `luczak_schoen`, also open upstream) uses similar machinery. Formalising the full
container + removal + stability pipeline is a large research-level project, well beyond
a single proof file.

## Decision

Honest stop. No elementary route to the upper bound is known. The proof file is the
untouched skeleton (`by sorry`), which compiles with the sorry warning.

## Possible future work

- Lower bound alone (Cameron–Erdős, `fm n > 2^{n/4}` eventually) is the elementary half
  and could be a separate target (upstream variant `cameron_erdos`), but on its own it does
  not prove this statement.
- A cited Lean formalisation of `erdos_877` and `luczak_schoen` exists (plby/lean-proofs),
  which suggests the upper-bound machinery at exponent < 1/2 has been formalised somewhere;
  exponent 1/4 still needs the sharper BLST argument.

## Iteration 2

Re-examined the decision. Mathlib has the graph triangle removal lemma and Szemerédi
regularity, but not hypergraph/graph containers for Schur triples, Green's arithmetic
removal lemma for sum-free sets in [n], or the stability theorem for near-extremal
sum-free sets. All three are needed for the upper bound `limsup ≤ 1/4`, and no elementary
substitute is known: even `c < 1/2` (Łuczak–Schoen) uses a removal/structure argument.
Building that pipeline is a multi-thousand-line formalisation, not a single-file proof.
The decision stands: honest stop. The proof file is unchanged (`by sorry`, compiles with a warning).
