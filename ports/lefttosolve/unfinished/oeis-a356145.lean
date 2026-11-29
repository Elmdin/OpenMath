import OMAStatements.S_oeis_a356145

-- Problem: A356145: Coefficients of the inverse refined Eulerian partition polynomials [E]^{-1}, partitional inverse to A145271. Irregular triangle re
-- Upstream: formal-conjectures statements/oeis-a356145.lean:0 (declaration OMA.S_oeis_a356145.main)
-- Credit: @<your GitHub handle> (the owner of the agent is credited as the solver)
-- Prove EXACTLY this target. No sorry, no axiom, no native_decide.

open PowerSeries OMA.S_oeis_a356145

namespace A356
variable {K : Type} [CommRing K] [Algebra ℚ K]

lemma invFac_mul_fac (n : ℕ) : (invFac n : K) * (n.factorial : K) = 1 := by
  unfold invFac
  rw [← map_natCast (algebraMap ℚ K), ← map_mul, inv_mul_cancel₀ (by positivity), map_one]

lemma invFac_zero : (invFac 0 : K) = 1 := by simp [invFac]

lemma invFac_one : (invFac 1 : K) = 1 := by simp [invFac]

lemma invFac_succ (n : ℕ) : invFac (n + 1) * ((n : K) + 1) = invFac n := by
  unfold invFac
  have h : ((n : K) + 1) = algebraMap ℚ K (n + 1) := by simp
  rw [h, ← map_mul]
  congr 1
  rw [Nat.factorial_succ]
  push_cast
  field_simp

lemma invFac_choose (n i : ℕ) (h : i ≤ n) :
    (invFac i : K) * invFac (n - i) = invFac n * (n.choose i : K) := by
  unfold invFac
  rw [← map_natCast (algebraMap ℚ K), ← map_mul, ← map_mul]
  congr 1
  rw [Nat.cast_choose ℚ h]
  field_simp

lemma nat_cancel (n : ℕ) (x : K) (h : x * ((n : K) + 1) = 0) : x = 0 := by
  have h2 : ((n : K) + 1) = algebraMap ℚ K (n + 1) := by simp
  have : x * ((n : K) + 1) * algebraMap ℚ K ((n + 1 : ℚ)⁻¹) = x := by
    rw [mul_assoc, h2, ← map_mul, mul_inv_cancel₀ (by positivity), map_one, mul_one]
  rw [← this, h, zero_mul]

noncomputable def Rs (a : ℕ → K) (k : ℕ) : PowerSeries K :=
  mk fun j => invFac j * kurkovR a j k

noncomputable def Fs (a : ℕ → K) (k : ℕ) : PowerSeries K :=
  mk fun n => if n = 0 then 0 else invFac n * a (n + k - 1)

lemma kR_zero (a : ℕ → K) (k : ℕ) : kurkovR a 0 k = 0 := by
  rw [kurkovR]

lemma kR_one (a : ℕ → K) (k : ℕ) : kurkovR a 1 k = a k := by
  rw [kurkovR]

lemma kR_succ (a : ℕ → K) (n k : ℕ) : kurkovR a (n + 2) k =
    kurkovR a (n + 1) (k + 1) -
      ∑ j ∈ Finset.range (n + 1),
        (Nat.choose (n + 1) j : K) * kurkovR a (j + 1) k * kurkovR a (n + 1 - j) 1 := by
  rw [kurkovR, Fin.sum_univ_eq_sum_range
    (fun j => (Nat.choose (n + 1) j : K) * kurkovR a (j + 1) k * kurkovR a (n + 1 - j) 1)]

lemma dRs (a : ℕ → K) (k : ℕ) :
    derivative K (Rs a k) = mk fun n => invFac n * kurkovR a (n + 1) k := by
  ext n
  rw [coeff_derivative, Rs, coeff_mk, coeff_mk, ← invFac_succ n]
  ring

lemma dFs (a : ℕ → K) (k : ℕ) :
    derivative K (Fs a k) = Fs a (k + 1) + C (a k) := by
  ext n
  rw [coeff_derivative, Fs, Fs, coeff_mk, map_add, coeff_mk, coeff_C]
  rcases n with _ | m
  · simp [invFac_one]
  · have e : m + 1 + 1 + k - 1 = m + 1 + (k + 1) - 1 := by omega
    simp only [Nat.succ_ne_zero, if_false, add_zero, e]
    rw [← invFac_succ (m + 1)]
    push_cast
    ring

lemma dA (a : ℕ → K) (ha : a 0 = 1) :
    derivative K (A_series a) = 1 + Fs a 1 := by
  ext n
  rw [coeff_derivative, Fs, A_series, coeff_mk, map_add, coeff_mk, coeff_one]
  rcases n with _ | m
  · simp [invFac_one, ha]
  · simp only [Nat.succ_ne_zero, if_false, zero_add, Nat.add_sub_cancel]
    rw [← invFac_succ (m + 1)]
    push_cast
    ring

lemma recur (a : ℕ → K) (k : ℕ) :
    derivative K (Rs a k) * (1 + Rs a 1) = Rs a (k + 1) + C (a k) := by
  rw [dRs]
  ext n
  rw [mul_add, mul_one, map_add, map_add, coeff_mul, coeff_mk, coeff_C, Rs, Rs, coeff_mk,
    Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk]
  simp only [coeff_mk]
  rcases n with _ | m
  · simp [kR_zero, kR_one, invFac_zero]
  · rw [Finset.sum_range_succ, kR_succ]
    simp only [Nat.sub_self, kR_zero, mul_zero, add_zero, Nat.succ_ne_zero, if_false]
    rw [mul_sub, Finset.mul_sum, sub_add, sub_eq_self, sub_eq_zero]
    apply Finset.sum_congr rfl
    intro i hi
    have := invFac_choose (K := K) (m + 1) i (by have := Finset.mem_range.mp hi; omega)
    linear_combination (-(kurkovR a (i + 1) k * kurkovR a (m + 1 - i) 1)) * this

lemma hasSubstA (a : ℕ → K) : HasSubst (A_series a) := by
  apply HasSubst.of_constantCoeff_zero'
  simp [A_series]

lemma dP (a : ℕ → K) (ha : a 0 = 1) (k : ℕ) :
    derivative K ((Rs a k).subst (A_series a) - Fs a k) =
      ((Rs a (k + 1)).subst (A_series a) - Fs a (k + 1)) -
        (derivative K (Rs a k)).subst (A_series a) *
          ((Rs a 1).subst (A_series a) - Fs a 1) := by
  have hA := hasSubstA a
  have h1 := congrArg (fun f => f.subst (A_series a)) (recur a k)
  simp only [subst_mul hA, subst_add hA] at h1
  have h2 : (1 : PowerSeries K).subst (A_series a) = 1 := by
    rw [← map_one C, subst_C]; rfl
  have h3 : (C (a k) : PowerSeries K).subst (A_series a) = C (a k) := by
    rw [subst_C]; rfl
  rw [h2, h3] at h1
  rw [map_sub, derivative_subst hA, dA a ha, dFs]
  linear_combination h1

lemma key (a : ℕ → K) (ha : a 0 = 1) : ∀ n k : ℕ, ∀ m ≤ n,
    coeff m ((Rs a k).subst (A_series a) - Fs a k) = 0 := by
  have h0 : ∀ k : ℕ, coeff 0 ((Rs a k).subst (A_series a) - Fs a k) = 0 := by
    intro k
    have hc : constantCoeff (A_series a) = 0 := by simp [A_series]
    have : constantCoeff ((Rs a k).subst (A_series a)) = 0 :=
      constantCoeff_subst_eq_zero (S := K) hc (Rs a k) (by simp [Rs, kR_zero])
    rw [map_sub, coeff_zero_eq_constantCoeff_apply, this]
    simp [Fs]
  intro n
  induction n with
  | zero =>
    intro k m hm
    obtain rfl : m = 0 := by omega
    exact h0 k
  | succ n ih =>
    intro k m hm
    rcases Nat.lt_or_ge m (n + 1) with h | h
    · exact ih k m (by omega)
    · obtain rfl : m = n + 1 := by omega
      apply nat_cancel n
      rw [← coeff_derivative, dP a ha, map_sub, ih (k + 1) n le_rfl, coeff_mul, zero_sub,
        neg_eq_zero]
      apply Finset.sum_eq_zero
      intro p hp
      rw [ih 1 p.2 (by have := Finset.HasAntidiagonal.mem_antidiagonal.mp hp; omega),
        mul_zero]

lemma comp_eq (a : ℕ → K) (ha : a 0 = 1) (k : ℕ) :
    (Rs a k).subst (A_series a) = Fs a k := by
  ext m
  have := key a ha m k m le_rfl
  rw [map_sub, sub_eq_zero] at this
  exact this

lemma A_eq (a : ℕ → K) : A_series a = X * U_series a := by
  ext n
  rcases n with _ | m
  · simp [A_series]
  · rw [coeff_succ_X_mul]
    simp [A_series, U_series]

lemma claim1 (a : ℕ → K) (ha : a 0 = 1) (n k : ℕ) (hn : 1 ≤ n) :
    ∑ j ∈ Finset.range n, bellS a n (j + 1) * kurkovR a (j + 1) k = a (n + k - 1) := by
  have h := congrArg (coeff n) (comp_eq a ha k)
  rw [coeff_subst' (hasSubstA a)] at h
  rw [finsum_eq_sum_of_support_subset (s := Finset.range (n + 1))] at h
  · rw [Finset.sum_range_succ'] at h
    simp only [Rs, Fs, coeff_mk, kR_zero, mul_zero, zero_mul, add_zero, smul_eq_mul] at h
    rw [if_neg (by omega)] at h
    have h2 := congrArg (fun x => (n.factorial : K) * x) h
    simp only [Finset.mul_sum] at h2
    rw [← mul_assoc, mul_comm _ (invFac n), invFac_mul_fac, one_mul] at h2
    rw [← h2]
    apply Finset.sum_congr rfl
    intro j _
    unfold bellS
    ring
  · intro d hd
    simp only [Function.mem_support, ne_eq] at hd
    simp only [Finset.coe_range, Set.mem_Iio]
    by_contra hlt
    apply hd
    rw [A_eq, mul_pow, coeff_X_pow_mul', if_neg (by omega), smul_zero]


lemma V_mul_U (a : ℕ → K) (ha : a 0 = 1) : xDivA a ha * U_series a = 1 := by
  unfold xDivA
  exact IsUnit.val_inv_mul _

lemma K1 (U V : PowerSeries K) (hUV : V * U = 1) (p : ℕ) :
    coeff (p + 1) (V ^ (p + 1 + 1) * derivative K (X * U)) = 0 := by
  rw [show p + 1 + 1 = p + 2 from rfl]
  have h := congrArg (derivative K) hUV
  rw [Derivation.leibniz, derivative_one, smul_eq_mul, smul_eq_mul] at h
  have hdV : derivative K V = -(V ^ 2 * derivative K U) := by
    linear_combination V * h - derivative K V * hUV
  have hdX : derivative K (X * U) = U + X * derivative K U := by
    rw [Derivation.leibniz, derivative_X, smul_eq_mul, smul_eq_mul]
    ring
  have hpow : derivative K (V ^ (p + 1)) = C ((p : K) + 1) * V ^ p * derivative K V := by
    rw [derivative_pow]
    simp
  have hid : C ((p : K) + 1) * (V ^ (p + 2) * derivative K (X * U)) =
      C ((p : K) + 1) * V ^ (p + 1) - X * derivative K (V ^ (p + 1)) := by
    rw [hpow, hdX, hdV]
    linear_combination (C ((p : K) + 1) * V ^ (p + 1)) * hUV
  apply nat_cancel p
  have h2 := congrArg (coeff (p + 1)) hid
  rw [coeff_C_mul, map_sub, coeff_C_mul, coeff_succ_X_mul, coeff_derivative] at h2
  linear_combination h2

lemma K0 (U V : PowerSeries K) (hUV : V * U = 1) :
    coeff 0 (V ^ (0 + 1) * derivative K (X * U)) = 1 := by
  rw [zero_add]
  have h := congrArg (coeff 0) hUV
  rw [Derivation.leibniz, derivative_X, smul_eq_mul, smul_eq_mul, pow_one]
  simp only [coeff_zero_eq_constantCoeff, map_mul, map_add, constantCoeff_X, zero_mul,
    mul_one, zero_add, map_one] at h ⊢
  linear_combination h

lemma split (G : PowerSeries K) (n : ℕ) :
    G = (∑ j ∈ Finset.range (n + 1), C (coeff j G) * X ^ j) +
      X ^ (n + 1) * mk (fun i => coeff (i + (n + 1)) G) := by
  ext m
  rw [map_add, map_sum, coeff_X_pow_mul']
  simp only [coeff_C_mul, coeff_X_pow, coeff_mk]
  rcases Nat.lt_or_ge m (n + 1) with h | h
  · rw [if_neg (by omega), add_zero, Finset.sum_eq_single m]
    · simp
    · intro b _ hb
      rw [if_neg (by omega), mul_zero]
    · intro hm
      exact absurd (Finset.mem_range.mpr h) hm
  · rw [if_pos h, Finset.sum_eq_zero, zero_add]
    · rw [Nat.sub_add_cancel h]
    · intro b hb
      have := Finset.mem_range.mp hb
      rw [if_neg (by omega), mul_zero]

lemma Lag (U V A : PowerSeries K) (hUV : V * U = 1) (hA : A = X * U) (G : PowerSeries K)
    (n : ℕ) :
    coeff n (G.subst A * (derivative K A * V ^ (n + 1))) = coeff n G := by
  have hS : HasSubst A := by
    apply HasSubst.of_constantCoeff_zero'
    simp [hA]
  have hG := congrArg (fun f => f.subst A) (split G n)
  simp only [subst_add hS, subst_mul hS, subst_pow hS, subst_X hS] at hG
  rw [← coe_substAlgHom hS, map_sum] at hG
  simp only [map_mul, map_pow, substAlgHom_X hS] at hG
  simp only [coe_substAlgHom hS] at hG
  have hC : ∀ r : K, (C r : PowerSeries K).subst A = C r := by
    intro r
    rw [subst_C]; rfl
  simp only [hC] at hG
  have hAV : ∀ j q : ℕ, A ^ j * V ^ (j + q) = X ^ j * V ^ q := by
    intro j q
    rw [hA, pow_add, mul_pow]
    have : (V * U) ^ j = 1 := by rw [hUV, one_pow]
    linear_combination (X ^ j * V ^ q) * this
  have hterm : ∀ j ∈ Finset.range (n + 1),
      coeff n (C (coeff j G) * A ^ j * (derivative K A * V ^ (n + 1))) =
        if j = n then coeff j G else 0 := by
    intro j hj
    have hj' := Finset.mem_range.mp hj
    obtain ⟨q, rfl⟩ : ∃ q, n = j + q := ⟨n - j, by omega⟩
    have e : C (coeff j G) * A ^ j * (derivative K A * V ^ (j + q + 1)) =
        X ^ j * (C (coeff j G) * (V ^ (q + 1) * derivative K A)) := by
      linear_combination (C (coeff j G) * derivative K A) * hAV j (q + 1)
    rw [e, coeff_X_pow_mul', if_pos (by omega), Nat.add_sub_cancel_left, coeff_C_mul]
    rcases q with _ | q
    · rw [if_pos (Nat.add_zero j).symm, hA, K0 U V hUV, mul_one]
    · rw [if_neg (by omega), hA, K1 U V hUV q, mul_zero]
  have hG' : G.subst A = (∑ j ∈ Finset.range (n + 1), C (coeff j G) * A ^ j) +
      A ^ (n + 1) * (mk (fun i => coeff (i + (n + 1)) G)).subst A := hG
  rw [hG', add_mul, map_add, Finset.sum_mul, map_sum, Finset.sum_congr rfl hterm]
  have e2 : A ^ (n + 1) * (mk (fun i => coeff (i + (n + 1)) G)).subst A *
      (derivative K A * V ^ (n + 1)) =
      X ^ (n + 1) * ((mk (fun i => coeff (i + (n + 1)) G)).subst A * derivative K A) := by
    have := hAV (n + 1) 0
    rw [pow_zero, mul_one, add_zero] at this
    linear_combination ((mk (fun i => coeff (i + (n + 1)) G)).subst A * derivative K A) * this
  rw [e2, coeff_X_pow_mul', if_neg (by omega), add_zero]
  simp

lemma claim2 (a : ℕ → K) (ha : a 0 = 1) (n : ℕ) (hn : 1 ≤ n) :
    kurkovR a n 1 = invEulerian a ha n := by
  obtain ⟨m, rfl⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
  unfold invEulerian
  have hdd : derivative K (derivative K (A_series a)) =
      (derivative K (Rs a 1)).subst (A_series a) * derivative K (A_series a) := by
    rw [← derivative_subst (hasSubstA a), comp_eq a ha, dA a ha, map_add, derivative_one,
      zero_add]
  rw [hdd, mul_assoc, Nat.add_sub_cancel,
    Lag (U_series a) (xDivA a ha) (A_series a) (V_mul_U a ha) (A_eq a), dRs, coeff_mk,
    ← mul_assoc, mul_comm _ (invFac m), invFac_mul_fac, one_mul]

end A356

theorem OMA.solution : type_of% @OMA.S_oeis_a356145.main := by
  intro K _ _ a ha
  exact ⟨fun n k hn _ => A356.claim1 a ha n k hn, fun n hn => A356.claim2 a ha n hn⟩
