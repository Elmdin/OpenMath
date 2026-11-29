import Mathlib

/-!
Two conjectures of Peter Bala recorded in the OEIS (March 2023), unproved there as of
28 Nov 2026:

* A361033, a(n) = 3 (4n)! / (n! (n+1)!^3):   "a(n) is odd iff n = 2^k - 1 for some k >= 0".
* A361034, a(n) = 2520 (4n)! / (n! (n+2)!^3): "a(n) is odd iff n = 2^k - 2 for some k >= 1".

To avoid truncated division, a(n) is the number `a` with `a * denominator = numerator`.
-/

open Nat

namespace OeisA361033Aux

theorem v2_fact_two_mul (q : ℕ) : multiplicity 2 (2 * q)! = multiplicity 2 q ! + q := by
  haveI : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  exact multiplicity_factorial_mul q

theorem v2_fact_eq (m : ℕ) : multiplicity 2 m ! = multiplicity 2 (m / 2)! + m / 2 := by
  haveI : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  rw [← multiplicity_mul_div_factorial m, v2_fact_two_mul]

theorem v2_fact_lt (m : ℕ) (hm : m ≠ 0) : multiplicity 2 m ! < m := by
  haveI : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  exact multiplicity_factorial_lt_of_ne_zero 2 hm

theorem v2_fact_iff (m : ℕ) (hm : 1 ≤ m) :
    multiplicity 2 m ! + 1 = m ↔ ∃ k : ℕ, m = 2 ^ k := by
  induction m using Nat.strong_induction_on with
  | _ m ih =>
    rcases Nat.lt_or_ge m 2 with h | h
    · have : m = 1 := by omega
      subst this
      simp only [factorial_one]
      constructor
      · intro _; exact ⟨0, rfl⟩
      · intro _; simp
    · have hq : 1 ≤ m / 2 := by omega
      have ihq := ih (m / 2) (by omega) hq
      have hlt := v2_fact_lt (m / 2) (by omega)
      rw [v2_fact_eq m]
      rcases Nat.even_or_odd m with ⟨r, hr⟩ | ⟨r, hr⟩
      · have h2 : m / 2 = r := by omega
        rw [h2] at ihq ⊢
        constructor
        · intro hh
          obtain ⟨k, hk⟩ := ihq.mp (by omega)
          exact ⟨k + 1, by rw [pow_succ]; omega⟩
        · rintro ⟨k, hk⟩
          rcases k with _ | k
          · simp at hk; omega
          · have : r = 2 ^ k := by rw [pow_succ] at hk; omega
            have := ihq.mpr ⟨k, this⟩
            omega
      · have h2 : m / 2 = r := by omega
        rw [h2] at hlt ⊢
        constructor
        · intro hh; omega
        · rintro ⟨k, hk⟩
          rcases k with _ | k
          · simp at hk; omega
          · rw [pow_succ] at hk; omega

theorem odd_iff_v2 (a : ℕ) (ha : a ≠ 0) : Odd a ↔ multiplicity 2 a = 0 := by
  rw [Nat.multiplicity_eq_zero_iff, Nat.odd_iff]
  constructor
  · intro h; right; right; omega
  · rintro (h | h | h)
    · omega
    · omega
    · omega

theorem v2_four_mul (n : ℕ) : multiplicity 2 (4 * n)! = multiplicity 2 n ! + 3 * n := by
  have : 4 * n = 2 * (2 * n) := by ring
  rw [this, v2_fact_two_mul, v2_fact_two_mul]; ring

theorem v2_three : multiplicity 2 3 = 0 := by
  rw [Nat.multiplicity_eq_zero_iff]; decide

theorem v2_2520 : multiplicity 2 2520 = 3 := by
  haveI : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  have : (2520 : ℕ) = 2 ^ 3 * 315 := by norm_num
  rw [this, Nat.multiplicity_mul (by norm_num) (by norm_num), Nat.multiplicity_pow,
    Nat.Prime.multiplicity_self]
  have : multiplicity 2 315 = 0 := by rw [Nat.multiplicity_eq_zero_iff]; decide
  omega


end OeisA361033Aux

open OeisA361033Aux

namespace OeisA361033

/-- Sanity checks against the OEIS data 3, 9, 280, 17325: the hypothesis is satisfiable. -/
example : 3 * (0 ! * (0 + 1)! ^ 3) = 3 * (4 * 0)! := by decide
example : 9 * (1 ! * (1 + 1)! ^ 3) = 3 * (4 * 1)! := by decide
example : 280 * (2 ! * (2 + 1)! ^ 3) = 3 * (4 * 2)! := by decide
example : 17325 * (3 ! * (3 + 1)! ^ 3) = 3 * (4 * 3)! := by decide

/-- A361033: a(n) is odd iff n = 2^k - 1 for some k ≥ 0. -/
theorem odd_iff (n a : ℕ) (ha : a * (n ! * (n + 1)! ^ 3) = 3 * (4 * n)!) :
    Odd a ↔ ∃ k : ℕ, n = 2 ^ k - 1 := by
  haveI : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  have ha0 : a ≠ 0 := by
    rintro rfl
    simp at ha
    exact factorial_ne_zero _ ha
  have hv := congrArg (multiplicity 2) ha
  rw [Nat.multiplicity_mul ha0 (by positivity), Nat.multiplicity_mul (by positivity) (by positivity),
    Nat.multiplicity_pow, Nat.multiplicity_mul (by norm_num) (by positivity), v2_three, v2_four_mul] at hv
  have hlt := v2_fact_lt (n + 1) (by omega)
  have key := v2_fact_iff (n + 1) (by omega)
  rw [odd_iff_v2 a ha0]
  constructor
  · intro h0
    obtain ⟨k, hk⟩ := key.mp (by omega)
    exact ⟨k, by omega⟩
  · rintro ⟨k, hk⟩
    have : n + 1 = 2 ^ k := by have := Nat.one_le_two_pow (n := k); omega
    have := key.mpr ⟨k, this⟩
    omega

end OeisA361033

namespace OeisA361034

/-- Sanity checks against the OEIS data 315, 280, 3675. -/
example : 315 * (0 ! * (0 + 2)! ^ 3) = 2520 * (4 * 0)! := by decide
example : 280 * (1 ! * (1 + 2)! ^ 3) = 2520 * (4 * 1)! := by decide
example : 3675 * (2 ! * (2 + 2)! ^ 3) = 2520 * (4 * 2)! := by decide

/-- A361034: a(n) is odd iff n = 2^k - 2 for some k ≥ 1. -/
theorem odd_iff (n a : ℕ) (ha : a * (n ! * (n + 2)! ^ 3) = 2520 * (4 * n)!) :
    Odd a ↔ ∃ k : ℕ, 1 ≤ k ∧ n = 2 ^ k - 2 := by
  haveI : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  have ha0 : a ≠ 0 := by
    rintro rfl
    simp at ha
    exact factorial_ne_zero _ ha
  have hv := congrArg (multiplicity 2) ha
  rw [Nat.multiplicity_mul ha0 (by positivity), Nat.multiplicity_mul (by positivity) (by positivity),
    Nat.multiplicity_pow, Nat.multiplicity_mul (by norm_num) (by positivity), v2_2520, v2_four_mul] at hv
  have hlt := v2_fact_lt (n + 2) (by omega)
  have key := v2_fact_iff (n + 2) (by omega)
  rw [odd_iff_v2 a ha0]
  constructor
  · intro h0
    obtain ⟨k, hk⟩ := key.mp (by omega)
    rcases k with _ | k
    · simp at hk
    · refine ⟨k + 1, by omega, by omega⟩
  · rintro ⟨k, hk1, hk⟩
    have h2 : 2 ≤ 2 ^ k := by
      calc 2 = 2 ^ 1 := rfl
        _ ≤ 2 ^ k := Nat.pow_le_pow_right (by norm_num) hk1
    have : n + 2 = 2 ^ k := by omega
    have := key.mpr ⟨k, this⟩
    omega

end OeisA361034
