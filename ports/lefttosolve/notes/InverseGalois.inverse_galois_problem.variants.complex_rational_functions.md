# InverseGalois.inverse_galois_problem.variants.complex_rational_functions

## Statement check
`∀ G [Fintype G] [Group G], IsRealizable (RatFunc ℂ) G`, i.e. there is a field `L : Type`
(same universe as `RatFunc ℂ`), with a `RatFunc ℂ`-algebra structure, `IsGalois`, and a group
isomorphism `G ≃* (L ≃ₐ[RatFunc ℂ] L)`.

- Not vacuous: `IsRealizable` is a class wrapping `Nonempty (GaloisRealization ..)`; there is no
  hypothesis that trivialises it. The universe of `G` is free, but the realisation only needs
  a `MulEquiv`, so no universe obstruction.
- Not false: the statement is the classical theorem that every finite group is a Galois group
  over ℂ(t). So no disproof.
- Mild check: `IsGalois` in Mathlib does not require finite-dimensionality, but the intended
  extensions are finite anyway; this gives no shortcut (we still need the group to be `G`).

## Mathematics
The known proofs are all deep:
1. Riemann existence theorem (analytic): the topological fundamental group of P¹(ℂ) minus r
   points is free on r−1 generators; every finite quotient of it gives a finite étale cover,
   which is algebraic (GAGA / Riemann existence), giving a Galois extension of ℂ(t) with
   group G.
2. Algebraic alternatives: Harbater's formal/rigid patching, or Pop's theorem that every
   finite group is regular Galois over K(t) for any large (ample) field K. Also deep.

No elementary route is known. In particular the usual tricks fail:
- Realising S_n over ℂ(t) (e.g. via the generic polynomial, which is elementary-ish over
  ℂ(t₁,…,tₙ) but not over ℂ(t)) and passing to a subgroup H only realises H over the fixed
  field L^H, not over ℂ(t).
- Artin's construction (G acting on a field of rational functions) realises G over *some*
  field, not over ℂ(t).

Mathlib (the pinned version) contains no Riemann existence theorem, no fundamental group of
punctured spheres linked to field extensions, no patching, no ample-field machinery
(grep for "Riemann existence", "patching" in Mathlib: nothing).

## Status
Honest stop: this is a deep research theorem (Riemann existence / patching) with no
elementary proof and nothing in Mathlib to build on. The Lean file is left as the
untouched skeleton (`by sorry`), which compiles but of course does not pass the checker.

Possible partial progress for a future iteration (does not prove the target): realise
cyclic groups over ℂ(t) via Kummer extensions `ℂ(t)(t^{1/n})`, or abelian groups via
compositums of Kummer extensions `t − a_i`. Solvable groups by iterated Kummer would still
not give every solvable group over ℂ(t) directly (embedding problems), so even that does
not lead to the general case.

## Iteration 2
Re-checked the formalisation for loopholes; none found:
- `IsGalois` without finite-dimensionality: if `L/K` is Galois and `Aut(L/K) ≅ G` is finite,
  then the fixed field of `Aut` is `K`, so by Artin `[L:K] = |G|`. That is the genuine
  finite problem again.
- The `Algebra (RatFunc ℂ) L` instance is arbitrary, so it need not be ℂ-linear or standard.
  But any such realisation is still a Galois extension of a field abstractly isomorphic to
  ℂ(t), so the problem stays the same. Exotic abstract isomorphisms do not help either,
  e.g. ℂ ≅ the algebraic closure of ℂ(s₁..sₙ), so ℂ(t) ≅ that closure adjoined t: the
  base field is still the rational function field over an algebraically closed char-0 field,
  and that is exactly the hard case (Riemann existence / patching).
- Artin's construction `ℂ(x₁..xₙ)/ℂ(x₁..xₙ)^G` realises G over the fixed field, which
  has transcendence degree n over ℂ. Turning that into a realisation over ℂ(t) would need
  a specialisation argument. ℂ(t) is Hilbertian, but specialising needs the fixed field
  ℂ(t)(x₁..xₙ)^G to be purely transcendental over ℂ(t) (Noether's problem), and that fails
  in general. Mathlib also has no Hilbert irreducibility. It is not a shortcut.

Conclusion unchanged: honest stop. The Lean file is the untouched skeleton
(`theorem OMA.solution ... := by sorry`); it compiles but does not pass.
