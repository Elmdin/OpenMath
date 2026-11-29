import Mathlib

/-!
A conjecture recorded in the OEIS at A384531 (Werner Schulte, June 2025), unproved there as
of 28 Nov 2026.

A384531 is the multiplicative sequence with a(p^e) = ((2e+1) p - 2e) p^(e-1).
"Conjecture: a(n) = Sum_{i=1..n} gcd(i, n) * gcd(i+1, n)."
-/

namespace OeisA384531

/-- The multiplicative function with a(p^e) = ((2e+1) p - 2e) p^(e-1). -/
def a (n : ℕ) : ℕ :=
  ∏ p ∈ n.primeFactors,
    ((2 * n.factorization p + 1) * p - 2 * n.factorization p) * p ^ (n.factorization p - 1)

/-- Sanity checks against the OEIS data 1, 4, 7, 12, 13, 28, …, a(12) = 84. -/
example : a 1 = 1 := by simp [a]
example : a 2 = 4 := by
  simp [a, Nat.prime_two.primeFactors, Nat.prime_two.factorization]
example : a 7 = 19 := by
  have : Nat.Prime 7 := by norm_num
  simp [a, this.primeFactors, this.factorization]

/-- A384531: a(n) = Σ_{i=1..n} gcd(i, n) · gcd(i+1, n). -/
theorem sum_gcd_mul_gcd (n : ℕ) (hn : 0 < n) :
    a n = ∑ i ∈ Finset.Icc 1 n, Nat.gcd i n * Nat.gcd (i + 1) n := by
  sorry

end OeisA384531
