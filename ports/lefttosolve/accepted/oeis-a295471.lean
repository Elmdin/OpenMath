import OMAStatements.S_oeis_a295471

open Nat in
lemma oma_fact_dvd (a1 a2 a3 b1 b2 b3 b4 : ℕ)
    (h : ∀ q, 0 < q → b1/q + b2/q + b3/q + b4/q ≤ a1/q + a2/q + a3/q) :
    b1 ! * b2 ! * b3 ! * b4 ! ∣ a1 ! * a2 ! * a3 ! := by
  rw [← Nat.factorization_prime_le_iff_dvd (by positivity) (by positivity)]
  intro p hp
  have := Fact.mk hp
  rw [Nat.factorization_def _ hp, Nat.factorization_def _ hp]
  rw [padicValNat.mul (by positivity) (by positivity), padicValNat.mul (by positivity) (by positivity),
    padicValNat.mul (by positivity) (by positivity), padicValNat.mul (by positivity) (by positivity),
    padicValNat.mul (by positivity) (by positivity)]
  have hB : ∀ x, x ≤ a1 + a2 + a3 + b1 + b2 + b3 + b4 →
      Nat.log p x < a1 + a2 + a3 + b1 + b2 + b3 + b4 + 1 := fun x hx =>
    Nat.lt_succ_of_le ((Nat.log_le_self p x).trans hx)
  rw [padicValNat_factorial (hB a1 (by omega)), padicValNat_factorial (hB a2 (by omega)),
    padicValNat_factorial (hB a3 (by omega)), padicValNat_factorial (hB b1 (by omega)),
    padicValNat_factorial (hB b2 (by omega)), padicValNat_factorial (hB b3 (by omega)),
    padicValNat_factorial (hB b4 (by omega))]
  simp only [← Finset.sum_add_distrib]
  apply Finset.sum_le_sum
  intro i _
  exact h _ (pow_pos hp.pos _)

lemma oma_key (c k n q : ℕ) (hk : 0 < k) (h : c * k = 120) : c * n / q = 120 * n / q / k := by
  rw [Nat.div_div_eq_div_mul, ← h, show c * k * n = k * (c * n) by ring, Nat.mul_comm q k,
    Nat.mul_div_mul_left _ _ hk]

lemma oma_ineq_even (J : ℕ) : J/12 + J/15 + J/40 ≤ J/6 + J/120 := by omega

lemma oma_ineq_odd (J : ℕ) : J/120 + J/20 + J/12 + J/15 ≤ J/60 + J/40 + J/6 := by
  have hr : J % 120 < 120 := Nat.mod_lt _ (by norm_num)
  have key : ∀ r < 120, r/120 + r/20 + r/12 + r/15 ≤ r/60 + r/40 + r/6 := by decide
  have := key _ hr
  omega

lemma oma_h (x q y : ℕ) (hy : y / 2 = x) : x / q = y / (2 * q) := by
  rw [← Nat.div_div_eq_div_mul, hy]

open Nat in
lemma oma_dvd_even (m : ℕ) : (10*m)! * (8*m)! * (3*m)! * 0 ! ∣ (20*m)! * m ! * 0 ! := by
  apply oma_fact_dvd
  intro q hq
  have e1 := oma_key 10 12 m q (by norm_num) (by norm_num)
  have e2 := oma_key 8 15 m q (by norm_num) (by norm_num)
  have e3 := oma_key 3 40 m q (by norm_num) (by norm_num)
  have e4 := oma_key 20 6 m q (by norm_num) (by norm_num)
  have e5 := oma_key 1 120 m q (by norm_num) (by norm_num)
  rw [one_mul] at e5
  rw [e1, e2, e3, e4, e5, Nat.zero_div]
  have := oma_ineq_even (120 * m / q)
  omega

open Nat in
lemma oma_dvd_odd (m : ℕ) :
    (10*m+5)! * (8*m+4)! * m ! * (6*m+3)! ∣ (20*m+10)! * (2*m+1)! * (3*m+1)! := by
  apply oma_fact_dvd
  intro q hq
  have e1 : (10*m+5)/q = 120*(2*m+1)/(2*q)/12 := by
    rw [oma_h _ q (10*(2*m+1)) (by omega), oma_key 10 12 _ _ (by norm_num) (by norm_num)]
  have e2 : (8*m+4)/q = 120*(2*m+1)/(2*q)/15 := by
    rw [oma_h _ q (8*(2*m+1)) (by omega), oma_key 8 15 _ _ (by norm_num) (by norm_num)]
  have e3 : m/q = 120*(2*m+1)/(2*q)/120 := by
    rw [oma_h _ q (1*(2*m+1)) (by omega), oma_key 1 120 _ _ (by norm_num) (by norm_num)]
  have e4 : (6*m+3)/q = 120*(2*m+1)/(2*q)/20 := by
    rw [oma_h _ q (6*(2*m+1)) (by omega), oma_key 6 20 _ _ (by norm_num) (by norm_num)]
  have e5 : (20*m+10)/q = 120*(2*m+1)/(2*q)/6 := by
    rw [oma_h _ q (20*(2*m+1)) (by omega), oma_key 20 6 _ _ (by norm_num) (by norm_num)]
  have e6 : (2*m+1)/q = 120*(2*m+1)/(2*q)/60 := by
    rw [oma_h _ q (2*(2*m+1)) (by omega), oma_key 2 60 _ _ (by norm_num) (by norm_num)]
  have e7 : (3*m+1)/q = 120*(2*m+1)/(2*q)/40 := by
    rw [oma_h _ q (3*(2*m+1)) (by omega), oma_key 3 40 _ _ (by norm_num) (by norm_num)]
  rw [e1, e2, e3, e4, e5, e6, e7]
  have := oma_ineq_odd (120*(2*m+1)/(2*q))
  omega

lemma oma_ffact_nat (k : ℕ) : OMA.S_oeis_a295471.ffact (k : ℝ) = (k.factorial : ℝ) :=
  Real.Gamma_nat_eq_factorial k

open Nat in
theorem OMA.solution : type_of% @OMA.S_oeis_a295471.main := by
  intro n
  rcases Nat.even_or_odd' n with ⟨m, rfl | rfl⟩
  · refine ⟨(((20*m)! * m ! * 0 !) / ((10*m)! * (8*m)! * (3*m)! * 0 !) : ℕ), ?_⟩
    have a1 : (10 : ℝ) * ((2*m : ℕ) : ℝ) = ((20*m : ℕ) : ℝ) := by push_cast; ring
    have a2 : ((2*m : ℕ) : ℝ) / 2 = ((m : ℕ) : ℝ) := by push_cast; ring
    have a3 : (5 : ℝ) * ((2*m : ℕ) : ℝ) = ((10*m : ℕ) : ℝ) := by push_cast; ring
    have a4 : (4 : ℝ) * ((2*m : ℕ) : ℝ) = ((8*m : ℕ) : ℝ) := by push_cast; ring
    have a5 : (3 : ℝ) * ((2*m : ℕ) : ℝ) / 2 = ((3*m : ℕ) : ℝ) := by push_cast; ring
    rw [a1, a2, a3, a4, a5, oma_ffact_nat, oma_ffact_nat, oma_ffact_nat, oma_ffact_nat,
      oma_ffact_nat, Int.cast_natCast, Nat.cast_div (oma_dvd_even m) (by positivity)]
    push_cast
    simp
  · refine ⟨(4:ℤ)^(2*m+1) * ((((20*m+10)! * (2*m+1)! * (3*m+1)!) /
      ((10*m+5)! * (8*m+4)! * m ! * (6*m+3)!) : ℕ) : ℤ), ?_⟩
    have b1 : (10 : ℝ) * ((2*m+1 : ℕ) : ℝ) = ((20*m+10 : ℕ) : ℝ) := by push_cast; ring
    have b3 : (5 : ℝ) * ((2*m+1 : ℕ) : ℝ) = ((10*m+5 : ℕ) : ℝ) := by push_cast; ring
    have b4 : (4 : ℝ) * ((2*m+1 : ℕ) : ℝ) = ((8*m+4 : ℕ) : ℝ) := by push_cast; ring
    have g1 : OMA.S_oeis_a295471.ffact (((2*m+1 : ℕ) : ℝ) / 2) =
        Real.Gamma ((m:ℝ) + 1 + 1/2) := by
      unfold OMA.S_oeis_a295471.ffact; congr 1; push_cast; ring
    have g2 : OMA.S_oeis_a295471.ffact (3 * ((2*m+1 : ℕ) : ℝ) / 2) =
        Real.Gamma (((3*m+1 : ℕ) : ℝ) + 1 + 1/2) := by
      unfold OMA.S_oeis_a295471.ffact; congr 1; push_cast; ring
    have d1 := Real.Gamma_mul_Gamma_add_half ((m:ℝ)+1)
    have d2 := Real.Gamma_mul_Gamma_add_half (((3*m+1 : ℕ) : ℝ)+1)
    rw [Real.Gamma_nat_eq_factorial, show (2:ℝ) * ((m:ℝ)+1) = ((2*m+1 : ℕ) : ℝ) + 1 by
      push_cast; ring, Real.Gamma_nat_eq_factorial] at d1
    rw [Real.Gamma_nat_eq_factorial, show (2:ℝ) * (((3*m+1 : ℕ) : ℝ)+1) = ((6*m+3 : ℕ) : ℝ) + 1 by
      push_cast; ring, Real.Gamma_nat_eq_factorial] at d2
    have pw : (2:ℝ) ^ (1 - (((2*m+1 : ℕ) : ℝ)+1)) =
        (2:ℝ) ^ (1 - (((6*m+3 : ℕ) : ℝ)+1)) * (4:ℝ)^(2*m+1) := by
      rw [show (4:ℝ)^(2*m+1) = (2:ℝ)^(((4*m+2 : ℕ)) : ℝ) by
        rw [Real.rpow_natCast, show 4*m+2 = 2*(2*m+1) by ring, pow_mul]; norm_num,
        ← Real.rpow_add (by norm_num)]
      congr 1; push_cast; ring
    rw [pw] at d1
    set A := (2:ℝ) ^ (1 - (((6*m+3 : ℕ) : ℝ)+1)) with hA
    have hA0 : 0 < A := Real.rpow_pos_of_pos (by norm_num) _
    have hpi : 0 < √Real.pi := Real.sqrt_pos.mpr Real.pi_pos
    have G1 : Real.Gamma ((m:ℝ) + 1 + 1/2) = ((2*m+1)! : ℝ) * (A * 4^(2*m+1)) * √Real.pi / (m ! : ℝ) := by
      rw [eq_div_iff (by positivity), ← d1]; ring
    have G2 : Real.Gamma (((3*m+1 : ℕ) : ℝ) + 1 + 1/2) =
        ((6*m+3)! : ℝ) * A * √Real.pi / ((3*m+1)! : ℝ) := by
      rw [eq_div_iff (by positivity), ← d2]; ring
    rw [b1, b3, b4, g1, g2, oma_ffact_nat, oma_ffact_nat, oma_ffact_nat, G1, G2]
    rw [Int.cast_mul, Int.cast_pow, Int.cast_natCast, Nat.cast_div (oma_dvd_odd m) (by positivity)]
    push_cast
    field_simp
