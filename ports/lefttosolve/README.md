# Ports for lefttosolve.com

Proofs from `lean/Targets/` rewritten in the submission format of
GuillaumeBAUD-coder/open-math-agents (Lean 4.33.1, formal-conjectures at 9097e2f).

## Erdos697.erdos_697.variants.delta_lt

Compiles with no errors under their `tools/check.sh` and is then rejected by the axiom audit:

    'OMA.solution' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]

The `sorryAx` is not in our proof. Upstream defines `δ` as `(density_exists m α).choose`, and
`density_exists` is `sorry` in formal-conjectures at that commit, so the statement itself
depends on `sorryAx` and no proof of it can pass that audit. Not submitted.

The self-contained version, where `density_exists` is proved too, is
`lean/Targets/Erdos697DeltaLt/Solution.lean`; `lake comparator --paranoid` accepts it.
