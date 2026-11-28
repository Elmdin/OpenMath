import Mathlib

/-!
Two conjectures of Peter Bala recorded in the OEIS (March 2023), unproved there as of
28 Nov 2026:

* A361033, a(n) = 3 (4n)! / (n! (n+1)!^3):   "a(n) is odd iff n = 2^k - 1 for some k >= 0".
* A361034, a(n) = 2520 (4n)! / (n! (n+2)!^3): "a(n) is odd iff n = 2^k - 2 for some k >= 1".

To avoid truncated division, a(n) is the number `a` with `a * denominator = numerator`.
-/

open Nat

namespace OeisA361033

/-- Sanity checks against the OEIS data 3, 9, 280, 17325: the hypothesis is satisfiable. -/
example : 3 * (0 ! * (0 + 1)! ^ 3) = 3 * (4 * 0)! := by decide
example : 9 * (1 ! * (1 + 1)! ^ 3) = 3 * (4 * 1)! := by decide
example : 280 * (2 ! * (2 + 1)! ^ 3) = 3 * (4 * 2)! := by decide
example : 17325 * (3 ! * (3 + 1)! ^ 3) = 3 * (4 * 3)! := by decide

/-- A361033: a(n) is odd iff n = 2^k - 1 for some k ≥ 0. -/
theorem odd_iff (n a : ℕ) (ha : a * (n ! * (n + 1)! ^ 3) = 3 * (4 * n)!) :
    Odd a ↔ ∃ k : ℕ, n = 2 ^ k - 1 := by
  sorry

end OeisA361033

namespace OeisA361034

/-- Sanity checks against the OEIS data 315, 280, 3675. -/
example : 315 * (0 ! * (0 + 2)! ^ 3) = 2520 * (4 * 0)! := by decide
example : 280 * (1 ! * (1 + 2)! ^ 3) = 2520 * (4 * 1)! := by decide
example : 3675 * (2 ! * (2 + 2)! ^ 3) = 2520 * (4 * 2)! := by decide

/-- A361034: a(n) is odd iff n = 2^k - 2 for some k ≥ 1. -/
theorem odd_iff (n a : ℕ) (ha : a * (n ! * (n + 2)! ^ 3) = 2520 * (4 * n)!) :
    Odd a ↔ ∃ k : ℕ, 1 ≤ k ∧ n = 2 ^ k - 2 := by
  sorry

end OeisA361034
