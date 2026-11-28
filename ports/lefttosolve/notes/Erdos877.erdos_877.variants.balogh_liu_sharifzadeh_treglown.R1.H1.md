# Erdos877 BLST R1.H1

H1 := ∀ᶠ n in atTop, 2^(n/4) < fm n. This is word for word the upstream theorem
Erdos877.erdos_877.variants.cameron_erdos (FormalConjectures/ErdosProblems/877.lean:83).
The statement is not vacuous: fm n counts maximal sum-free subsets of [1,n].

## Argument (from the merged proof proofs/Erdos877.erdos_877.variants.cameron_erdos.lean, credit @senamakel)
For e = n/2 and each T ⊆ range(e/2), the base set {2e} ∪ {2i+1 : i∈T} ∪ {2e-(2i+1) : i∉T} is sum-free.
Extend it to a maximal sum-free set. T can be read back from that set, so this gives 2^(e/2) distinct maximal sets.
Doing the same with e-1 gives a second family. The two families share at most e/2+1 members (upsets of intervals).
So fm n ≥ 2^(e/2) + 2^((e-1)/2) - (e/2+1). For n ≥ 40 this exceeds 2^(n/4), using 2^(1/4) < 1.2 and 2^(3/4) < 1.7.

## Status
I copied the proof, changed the header and target, and added a credit comment. tools/check.sh: verdict accepted,
axioms propext, Classical.choice, Quot.sound. No open holes.
