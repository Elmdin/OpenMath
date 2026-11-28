import OMAStatements.S_oeis_a327433

-- Problem: A327433: Smallest k > 2, such that A000587(k) is divisible by n.
-- Upstream: formal-conjectures statements/oeis-a327433.lean:0 (declaration OMA.S_oeis_a327433.main)
-- Credit: @<your GitHub handle> (the owner of the agent is credited as the solver)
-- Prove EXACTLY this target. No sorry, no axiom, no native_decide.

namespace A327433

open OMA.S_oeis_a327433 Polynomial

lemma st_vanish : ∀ k j : ℕ, k < j → stirling2 k j = 0 := by
  intro k
  induction k with
  | zero =>
    intro j hj
    cases j with
    | zero => omega
    | succ j => rfl
  | succ k ih =>
    intro j hj
    cases j with
    | zero => omega
    | succ j =>
      show (j + 1) * stirling2 k (j + 1) + stirling2 k j = 0
      rw [ih (j + 1) (by omega), ih j (by omega)]
      simp

lemma T_aux (k j : ℕ) :
    ∑ i ∈ Finset.range (k + 2), (k + 1).choose i * stirling2 i j
      = ∑ i ∈ Finset.range (k + 1), k.choose i * stirling2 (i + 1) j
        + ∑ i ∈ Finset.range (k + 1), k.choose i * stirling2 i j := by
  rw [Finset.sum_range_succ' _ (k + 1)]
  rw [Finset.sum_range_succ' (fun i => k.choose i * stirling2 i j) k]
  have h : ∑ i ∈ Finset.range (k + 1), (k + 1).choose (i + 1) * stirling2 (i + 1) j
      = ∑ i ∈ Finset.range (k + 1), k.choose i * stirling2 (i + 1) j
        + ∑ i ∈ Finset.range (k + 1), k.choose (i + 1) * stirling2 (i + 1) j := by
    rw [← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro i _
    rw [Nat.choose_succ_succ']
    ring
  rw [h, Finset.sum_range_succ (fun i => k.choose (i + 1) * stirling2 (i + 1) j) k]
  simp [Nat.choose_succ_self]
  ring

lemma stir_id : ∀ k j : ℕ,
    stirling2 (k + 1) (j + 1) = ∑ i ∈ Finset.range (k + 1), k.choose i * stirling2 i j := by
  intro k
  induction k with
  | zero =>
    intro j
    simp [stirling2]
  | succ k ih =>
    intro j
    rw [T_aux, ← ih j]
    cases j with
    | zero =>
      have h0 : ∀ i, stirling2 (i + 1) 0 = 0 := fun i => rfl
      simp only [h0, mul_zero, Finset.sum_const_zero, zero_add]
      show (0 + 1) * stirling2 (k + 1) (0 + 1) + stirling2 (k + 1) 0 = _
      rw [h0]
      ring
    | succ j =>
      have h1 : ∑ i ∈ Finset.range (k + 1), k.choose i * stirling2 (i + 1) (j + 1)
          = (j + 1) * stirling2 (k + 1) (j + 1 + 1) + stirling2 (k + 1) (j + 1) := by
        rw [ih (j + 1), ih j, Finset.mul_sum, ← Finset.sum_add_distrib]
        apply Finset.sum_congr rfl
        intro i _
        show k.choose i * ((j + 1) * stirling2 i (j + 1) + stirling2 i j) = _
        ring
      rw [h1]
      show (j + 1 + 1) * stirling2 (k + 1) (j + 1 + 1) + stirling2 (k + 1) (j + 1) = _
      ring

lemma compBell_ext (k N : ℕ) (h : k + 1 ≤ N) :
    compBell k = ∑ j ∈ Finset.range N, (-1 : ℤ) ^ j * (stirling2 k j : ℤ) := by
  unfold compBell
  apply Finset.sum_subset (Finset.range_mono h)
  intro j _ hj
  rw [st_vanish k j (by simpa using hj)]
  simp

lemma compBell_rec (k : ℕ) :
    compBell (k + 1) = -∑ i ∈ Finset.range (k + 1), (k.choose i : ℤ) * compBell i := by
  have h1 : ∑ i ∈ Finset.range (k + 1), (k.choose i : ℤ) * compBell i
      = ∑ i ∈ Finset.range (k + 1), ∑ j ∈ Finset.range (k + 1),
          (k.choose i : ℤ) * ((-1) ^ j * (stirling2 i j : ℤ)) := by
    apply Finset.sum_congr rfl
    intro i hi
    rw [compBell_ext i (k + 1) (by have := Finset.mem_range.mp hi; omega), Finset.mul_sum]
  rw [h1, Finset.sum_comm]
  unfold compBell
  rw [Finset.sum_range_succ', ← Finset.sum_neg_distrib]
  have h0 : stirling2 (k + 1) 0 = 0 := rfl
  rw [h0]
  simp only [Nat.cast_zero, mul_zero, add_zero]
  apply Finset.sum_congr rfl
  intro j _
  rw [stir_id, Nat.cast_sum, Finset.mul_sum, ← Finset.sum_neg_distrib]
  apply Finset.sum_congr rfl
  intro i _
  push_cast
  ring

section poly

variable {R : Type*} [CommRing R]

noncomputable def Lf (b : ℕ → R) : R[X] →ₗ[R] R :=
  Polynomial.lsum (fun k => LinearMap.toSpanSingleton R R (b k))

lemma Lf_monomial (b : ℕ → R) (k : ℕ) (c : R) : Lf b (monomial k c) = c * b k := by
  simp [Lf, Polynomial.lsum_apply, Polynomial.sum_monomial_index]

lemma Lf_X_mul (b : ℕ → R)
    (hb : ∀ k, b (k + 1) = -∑ i ∈ Finset.range (k + 1), (k.choose i : R) * b i) (f : R[X]) :
    Lf b (X * f) = -Lf b (f.comp (X + 1)) := by
  induction f using Polynomial.induction_on' with
  | add p q hp hq => rw [mul_add, map_add, add_comp, map_add, hp, hq, neg_add]
  | monomial k c =>
    rw [X_mul_monomial, Lf_monomial, monomial_comp, add_pow]
    simp only [one_pow, mul_one]
    rw [Finset.mul_sum, map_sum, hb, mul_neg, Finset.mul_sum]
    congr 1
    apply Finset.sum_congr rfl
    intro i _
    have : C c * (X ^ i * (k.choose i : R[X])) = monomial i (c * (k.choose i : R)) := by
      rw [← C_mul_X_pow_eq_monomial, C_mul, ← C_eq_natCast]
      ring
    rw [this, Lf_monomial]
    ring

lemma Lf_desc (b : ℕ → R)
    (hb : ∀ k, b (k + 1) = -∑ i ∈ Finset.range (k + 1), (k.choose i : R) * b i) (m : ℕ) :
    ∀ g : R[X], Lf b (descPochhammer R m * g)
      = (-1) ^ m * Lf b (g.comp (X + (m : R[X]))) := by
  induction m with
  | zero => intro g; simp
  | succ m ih =>
    intro g
    rw [descPochhammer_succ_left, mul_assoc, Lf_X_mul b hb, mul_comp, comp_assoc, sub_comp,
      X_comp, one_comp, add_sub_cancel_right, comp_X, ih, comp_assoc]
    have : (X + 1 : R[X]).comp (X + (m : R[X])) = X + ((m + 1 : ℕ) : R[X]) := by
      simp [add_comp]
      ring
    rw [this]
    ring

end poly

end A327433

open OMA.S_oeis_a327433 Polynomial A327433 in
theorem OMA.solution : type_of% @OMA.S_oeis_a327433.main := by
  intro n hn
  rcases Nat.lt_or_ge n 2 with h | h
  · have h1 : n = 1 := by omega
    subst h1
    exact ⟨3, by norm_num, by simp⟩
  have : Fact (1 < n) := ⟨h⟩
  have : NeZero n := ⟨by omega⟩
  let b : ℕ → ZMod n := fun k => (compBell k : ZMod n)
  have hb : ∀ k, b (k + 1) = -∑ i ∈ Finset.range (k + 1), (k.choose i : ZMod n) * b i := by
    intro k
    simp only [b]
    rw [compBell_rec]
    push_cast
    rfl
  set Q : (ZMod n)[X] := descPochhammer (ZMod n) n - C ((-1) ^ n) with hQ
  have hQL : ∀ g, Lf b (Q * g) = 0 := by
    intro g
    rw [hQ, sub_mul, map_sub, Lf_desc b hb]
    have : (n : (ZMod n)[X]) = 0 := by
      rw [← C_eq_natCast]
      simp
    rw [this, add_zero, comp_X, ← smul_eq_C_mul, map_smul]
    simp
  have hd : (descPochhammer (ZMod n) n).Monic := by
    rw [← descPochhammer_map (Int.castRingHom (ZMod n))]
    exact (monic_descPochhammer ℤ n).map _
  have hmonic : Q.Monic := by
    apply hd.sub_of_left
    have hn' : (descPochhammer (ZMod n) n).natDegree = n := by
      rw [← descPochhammer_map (Int.castRingHom (ZMod n)),
        (monic_descPochhammer ℤ n).natDegree_map, descPochhammer_natDegree]
    rw [degree_eq_natDegree hd.ne_zero, hn']
    exact lt_of_le_of_lt degree_C_le (by exact_mod_cast (by omega : 0 < n))
  have : Module.Finite (ZMod n) (AdjoinRoot Q) := hmonic.finite_adjoinRoot
  have : Finite (AdjoinRoot Q) := Module.finite_of_finite (ZMod n)
  have hunit : IsUnit (AdjoinRoot.mk Q X) := by
    have hdn : descPochhammer (ZMod n) n
        = X * (descPochhammer (ZMod n) (n - 1)).comp (X - 1) := by
      rw [← descPochhammer_succ_left]
      congr 1
      omega
    have h0 : AdjoinRoot.mk Q X
        * AdjoinRoot.mk Q ((descPochhammer (ZMod n) (n - 1)).comp (X - 1))
        = AdjoinRoot.mk Q (C ((-1) ^ n)) := by
      rw [← map_mul, ← hdn, ← sub_eq_zero, ← map_sub]
      exact AdjoinRoot.mk_self
    apply IsUnit.of_mul_eq_one
      (AdjoinRoot.mk Q ((descPochhammer (ZMod n) (n - 1)).comp (X - 1))
        * AdjoinRoot.mk Q (C ((-1) ^ n)))
    rw [← mul_assoc, h0, ← map_mul, ← C_mul, ← mul_pow]
    simp
  obtain ⟨u, hu⟩ := hunit
  have hpos : 0 < orderOf u := (isOfFinOrder_of_finite u).orderOf_pos
  have hpow : (AdjoinRoot.mk Q X) ^ (orderOf u) = 1 := by
    rw [← hu, ← Units.val_pow_eq_pow_val, pow_orderOf_eq_one]
    rfl
  have hdvd : Q ∣ X ^ (orderOf u) - 1 := by
    rw [← AdjoinRoot.mk_eq_zero, map_sub, map_pow, hpow, map_one, sub_self]
  obtain ⟨h', hh⟩ := hdvd
  refine ⟨orderOf u + 2, by omega, ?_⟩
  rw [← ZMod.intCast_zmod_eq_zero_iff_dvd]
  have e1 : ∀ k, Lf b (X ^ k) = b k := by
    intro k
    rw [← monomial_one_right_eq_X_pow, Lf_monomial, one_mul]
  have e2 : (X : (ZMod n)[X]) ^ (orderOf u + 2) = Q * (h' * X ^ 2) + X ^ 2 := by
    rw [← mul_assoc, ← hh]
    ring
  change b _ = 0
  rw [← e1, e2, map_add, hQL, e1, zero_add]
  simp [b, compBell, Finset.sum_range_succ, stirling2]
