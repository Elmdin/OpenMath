# InverseGalois.inverse_galois_problem.variants.complex_rational_functions

Target: `IsRealizable (RatFunc ℂ) G` for every finite group `G` (`G : Type*`).
The statement is faithful: it is the classical result that every finite group is a Galois group over ℂ(t)
(Riemann existence theorem; this formalisation uses analytic patching instead).

## Plan / result
This is the `K = ℂ` case of `complex_function_field`, which already has a merged proof
(`proofs/InverseGalois.inverse_galois_problem.variants.complex_function_field.lean` in open-math-agents,
Strategy B: weighted ℓ¹(ℤ, ℂ[G]) analytic patching + Cauchy polynomiality + ACF transfer).
The submission copies that file's helper development verbatim (credit to its author in a header comment) and ends with

    theorem OMA.solution : type_of% @InverseGalois.inverse_galois_problem.variants.complex_rational_functions := by
      intro G _ _
      exact StrategyBPart2.transfer_realizable (K := ℂ) StrategyBPart1c.realize_complex

`transfer_realizable` handles the universe of `G` and works for any algebraically closed char-0 `K`, so ℂ is a direct instance.

## Status
`tools/check.sh` verdict: accepted; axioms propext, Classical.choice, Quot.sound. Only linter warnings. No open holes.
