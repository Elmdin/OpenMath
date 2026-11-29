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

section Helpers
open Finset

lemma sum_range_zmod (N : ℕ) [NeZero N] (h : ℕ → ℕ) :
    ∑ i ∈ range N, h i = ∑ x : ZMod N, h x.val := by
  obtain ⟨n, rfl⟩ : ∃ n, N = n + 1 := ⟨N - 1, by have := NeZero.ne N; omega⟩
  rw [← Fin.sum_univ_eq_sum_range]
  rfl

lemma crt_sum (m k : ℕ) (hm : m ≠ 0) (hk : k ≠ 0) (cop : m.Coprime k) (f g : ℕ → ℕ)
    (hf : ∀ i, f (i % m) = f i) (hg : ∀ i, g (i % k) = g i) :
    ∑ i ∈ range (m * k), f i * g i = (∑ i ∈ range m, f i) * (∑ i ∈ range k, g i) := by
  haveI : NeZero m := ⟨hm⟩
  haveI : NeZero k := ⟨hk⟩
  haveI : NeZero (m * k) := ⟨mul_ne_zero hm hk⟩
  rw [sum_range_zmod, sum_range_zmod, sum_range_zmod, Finset.sum_mul_sum]
  rw [← Fintype.sum_prod_type']
  refine Fintype.sum_equiv (ZMod.chineseRemainder cop).toEquiv _ _ ?_
  intro z
  have h0 : (ZMod.chineseRemainder cop).toEquiv z = ((z.val : ℕ) : ZMod m × ZMod k) := by
    conv_lhs => rw [← ZMod.natCast_zmod_val z]
    exact map_natCast (ZMod.chineseRemainder cop) z.val
  have h1 : ((ZMod.chineseRemainder cop).toEquiv z).1 = (z.val : ZMod m) := by
    rw [h0, Prod.fst_natCast]
  have h2 : ((ZMod.chineseRemainder cop).toEquiv z).2 = (z.val : ZMod k) := by
    rw [h0, Prod.snd_natCast]
  simp only [h1, h2, ZMod.val_natCast, hf, hg]


def S (n : ℕ) : ℕ := ∑ i ∈ range n, Nat.gcd i n * Nat.gcd (i + 1) n
def P (n : ℕ) : ℕ := ∑ i ∈ range n, Nat.gcd i n

lemma S_mul (m k : ℕ) (cop : m.Coprime k) : S (m * k) = S m * S k := by
  rcases Nat.eq_zero_or_pos m with rfl | hm
  · simp [Nat.coprime_zero_left] at cop; subst cop; simp [S]
  rcases Nat.eq_zero_or_pos k with rfl | hk
  · simp [Nat.coprime_zero_right] at cop; subst cop; simp [S]
  unfold S
  have := crt_sum m k hm.ne' hk.ne' cop (fun i => Nat.gcd i m * Nat.gcd (i + 1) m)
    (fun i => Nat.gcd i k * Nat.gcd (i + 1) k) ?_ ?_
  · rw [← this]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Nat.Coprime.gcd_mul i cop, Nat.Coprime.gcd_mul (i+1) cop]; ring
  · intro i
    rw [(Nat.mod_modEq i m).gcd_eq, ((Nat.mod_modEq i m).add_right 1).gcd_eq]
  · intro i
    rw [(Nat.mod_modEq i k).gcd_eq, ((Nat.mod_modEq i k).add_right 1).gcd_eq]

lemma sum_range_mul (a b : ℕ) (f : ℕ → ℕ) :
    ∑ i ∈ range (a * b), f i = ∑ j ∈ range a, ∑ r ∈ range b, f (j * b + r) := by
  induction a with
  | zero => simp
  | succ a ih => rw [Nat.succ_mul, Finset.sum_range_add, ih, Finset.sum_range_succ]

lemma P_succ (p e : ℕ) (hp : p.Prime) : P (p ^ (e + 1)) + p ^ e = p * P (p ^ e) + p ^ (e + 1) := by
  have inner : ∀ j, ∑ r ∈ range p, Nat.gcd (j * p + r) (p ^ (e + 1)) = p * Nat.gcd j (p ^ e) + (p - 1) := by
    intro j
    obtain ⟨q, hq⟩ : ∃ q, p = q + 1 := ⟨p - 1, by have := hp.pos; omega⟩
    have h1 : ∀ r ∈ range q, Nat.gcd (j * p + (r + 1)) (p ^ (e + 1)) = 1 := by
      intro r hr
      rw [Finset.mem_range] at hr
      apply Nat.Coprime.pow_right
      rw [Nat.coprime_comm, hp.coprime_iff_not_dvd]
      intro hd
      have : p ∣ r + 1 := (Nat.dvd_add_right (dvd_mul_left p j)).mp hd
      have := Nat.le_of_dvd (by omega) this
      omega
    rw [show range p = range (q + 1) from by rw [hq]]
    rw [Finset.sum_range_succ', Finset.sum_congr rfl h1]
    simp only [Finset.sum_const, Finset.card_range, smul_eq_mul, mul_one, add_zero]
    rw [pow_succ', mul_comm j p, Nat.gcd_mul_left]
    omega
  unfold P
  rw [pow_succ, sum_range_mul, ← pow_succ, Finset.sum_congr rfl (fun j _ => inner j),
    Finset.sum_add_distrib, ← Finset.mul_sum]
  simp only [Finset.sum_const, Finset.card_range, smul_eq_mul]
  have : p ^ e * (p - 1) + p ^ e = p ^ (e + 1) := by
    obtain ⟨q, hq⟩ : ∃ q, p = q + 1 := ⟨p - 1, by have := hp.pos; omega⟩
    subst hq; simp [pow_succ]; ring
  omega

lemma P_formula (p e : ℕ) (hp : p.Prime) : P (p ^ e) * p + e * p ^ e = (e + 1) * p ^ (e + 1) := by
  induction e with
  | zero => simp [P]
  | succ e ih =>
    have st := P_succ p e hp
    zify at st ih ⊢
    rw [pow_succ _ (e + 1), pow_succ _ e] at *
    linear_combination (p : ℤ) * st + (p : ℤ) * ih

lemma shift_sum (n : ℕ) (h : ℕ → ℕ) (h0 : h 0 = h n) :
    ∑ i ∈ range n, h (i + 1) = ∑ i ∈ range n, h i := by
  have := (Finset.sum_range_succ' h n).symm.trans (Finset.sum_range_succ h n)
  rw [h0] at this
  omega

lemma S_pp (p e : ℕ) (hp : p.Prime) : S (p ^ e) + p ^ e = 2 * P (p ^ e) := by
  have pt : ∀ i, Nat.gcd i (p ^ e) * Nat.gcd (i + 1) (p ^ e) + 1
      = Nat.gcd i (p ^ e) + Nat.gcd (i + 1) (p ^ e) := by
    intro i
    by_cases hi : p ∣ i
    · have : Nat.gcd (i + 1) (p ^ e) = 1 := by
        apply Nat.Coprime.pow_right
        rw [Nat.coprime_comm, hp.coprime_iff_not_dvd]
        intro hd
        have := (Nat.dvd_add_right hi).mp hd
        exact hp.one_lt.ne' (Nat.dvd_one.mp this)
      rw [this]; ring
    · have : Nat.gcd i (p ^ e) = 1 := by
        apply Nat.Coprime.pow_right
        rw [Nat.coprime_comm, hp.coprime_iff_not_dvd]
        exact hi
      rw [this]; ring
  have key : S (p ^ e) + p ^ e = ∑ i ∈ range (p ^ e),
      (Nat.gcd i (p ^ e) * Nat.gcd (i + 1) (p ^ e) + 1) := by
    rw [Finset.sum_add_distrib]; simp [S]
  rw [key, Finset.sum_congr rfl (fun i _ => pt i), Finset.sum_add_distrib,
    shift_sum (p ^ e) (fun i => Nat.gcd i (p ^ e)) (by simp)]
  unfold P; ring


lemma S_pp_formula (p e : ℕ) (hp : p.Prime) (he : 1 ≤ e) :
    S (p ^ e) = ((2 * e + 1) * p - 2 * e) * p ^ (e - 1) := by
  obtain ⟨d, rfl⟩ : ∃ d, e = d + 1 := ⟨e - 1, by omega⟩
  have h1 := S_pp p (d + 1) hp
  have h2 := P_formula p (d + 1) hp
  have hp2 := hp.two_le
  simp only [Nat.add_sub_cancel]
  have hle : 2 * (d + 1) ≤ (2 * (d + 1) + 1) * p := by nlinarith
  have hpz : (p : ℤ) ≠ 0 := by exact_mod_cast hp.ne_zero
  zify [hle] at h1 h2 ⊢
  apply mul_left_cancel₀ hpz
  rw [pow_succ, pow_succ] at *
  linear_combination (p : ℤ) * h1 + 2 * h2

end Helpers

/-- A384531: a(n) = Σ_{i=1..n} gcd(i, n) · gcd(i+1, n). -/
theorem sum_gcd_mul_gcd (n : ℕ) (hn : 0 < n) :
    a n = ∑ i ∈ Finset.Icc 1 n, Nat.gcd i n * Nat.gcd (i + 1) n := by
  have hS : S n = n.factorization.prod (fun p k => S (p ^ k)) :=
    Nat.multiplicative_factorization S S_mul (by simp [S]) hn.ne'
  have hA : a n = n.factorization.prod
      (fun p k => ((2 * k + 1) * p - 2 * k) * p ^ (k - 1)) := by
    simp [a, Finsupp.prod, Nat.support_factorization]
  have hsum : ∑ i ∈ Finset.Icc 1 n, Nat.gcd i n * Nat.gcd (i + 1) n = S n := by
    rw [show Finset.Icc 1 n = Finset.Ico 1 (n + 1) from rfl, Finset.sum_Ico_eq_sum_range,
      Nat.add_sub_cancel]
    simp only [add_comm 1]
    exact shift_sum n (fun i => Nat.gcd i n * Nat.gcd (i + 1) n) (by simp)
  rw [hsum, hS, hA]
  apply Finsupp.prod_congr
  intro p hp
  rw [Nat.support_factorization] at hp
  have hpp := Nat.prime_of_mem_primeFactors hp
  rw [S_pp_formula p _ hpp]
  exact (Nat.Prime.factorization_pos_of_dvd hpp hn.ne' (Nat.dvd_of_mem_primeFactors hp))


end OeisA384531
