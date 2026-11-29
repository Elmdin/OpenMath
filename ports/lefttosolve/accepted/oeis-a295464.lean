import OMAStatements.S_oeis_a295464

-- Problem: A295464: a(n) = (30*n)!*(5*n)!*(3*n)!/((15*n)!*(10*n)!*(7*n)!*(6*n)!).
-- Upstream: formal-conjectures statements/oeis-a295464.lean:0 (declaration OMA.S_oeis_a295464.main)
-- Credit: @<your GitHub handle> (the owner of the agent is credited as the solver)

open OMA.S_oeis_a295464 Nat

set_option maxRecDepth 100000 in
lemma a295464_fin1 : ∀ s < 210, s/14+s/21+s/30+s/35 ≤ s/7+s/42+s/70 := by decide

set_option maxRecDepth 100000 in
lemma a295464_fin2 : ∀ s < 210, s/42+s/70+s/15 ≤ s/14+s/30 ∧
    (s % 2 = 0 → s/42+s/70+(s+1)/15 ≤ s/14+s/30) := by decide

lemma a295464_key (y D a r : ℕ) (ha : 0 < a) (hr : r < a) : (a*y+r)/(a*D) = y/D := by
  rw [← Nat.div_div_eq_div_mul, Nat.mul_add_div ha, Nat.div_eq_of_lt hr, add_zero]

lemma a295464_ev_ineq (m d : ℕ) (hd : 0 < d) :
    15*m/d + 10*m/d + 7*m/d + 6*m/d ≤ 30*m/d + 5*m/d + 3*m/d := by
  have key : ∀ c a : ℕ, c * a = 210 → 0 < a → c*m/d = (210*m/d)/a := by
    intro c a h ha
    rw [Nat.div_div_eq_div_mul, ← h, show c*a*m = a*(c*m) by ring, show d*a = a*d by ring,
      Nat.mul_div_mul_left _ _ ha]
  rw [key 15 14 rfl (by norm_num), key 10 21 rfl (by norm_num), key 7 30 rfl (by norm_num),
    key 6 35 rfl (by norm_num), key 30 7 rfl (by norm_num), key 5 42 rfl (by norm_num),
    key 3 70 rfl (by norm_num)]
  generalize 210*m/d = k
  have := a295464_fin1 (k % 210) (Nat.mod_lt _ (by norm_num))
  omega

lemma a295464_div_succ (x D : ℕ) (hD : 0 < D) :
    x / D ≤ (x+1)/D ∧ (x+1)/D ≤ x/D + 1 ∧ ((x+1)/D = x/D + 1 → (x+1)/D * D = x + 1) := by
  have h1 := Nat.div_add_mod x D
  have h2 := Nat.mod_lt x hD
  have h3 := Nat.div_add_mod (x+1) D
  have h4 := Nat.mod_lt (x+1) hD
  set q := x / D
  set q' := (x+1)/D
  refine ⟨?_, ?_, ?_⟩
  · by_contra h
    have : D * (q' + 1) ≤ D * q := Nat.mul_le_mul_left _ (by omega)
    rw [mul_add] at this
    omega
  · by_contra h
    have : D * (q + 2) ≤ D * q' := Nat.mul_le_mul_left _ (by omega)
    rw [mul_add] at this
    omega
  · intro h
    rw [h] at h3 ⊢
    rw [mul_add] at h3
    rw [add_mul]
    have : D * q = q * D := mul_comm _ _
    omega

lemma a295464_od_ineq (m d : ℕ) (hd : 0 < d) :
    (5*m+2)/d + (3*m+1)/d + (2*(7*m+3)+1)/d ≤ (15*m+7)/d + (7*m+3)/d := by
  have e2 : ∀ y, y / d = (2*y)/(2*d) := fun y => (Nat.mul_div_mul_left y d (by norm_num)).symm
  rw [e2 (5*m+2), e2 (3*m+1), e2 (2*(7*m+3)+1), e2 (15*m+7), e2 (7*m+3)]
  rw [← a295464_key (2*(5*m+2)) (2*d) 42 41 (by norm_num) (by norm_num),
    ← a295464_key (2*(3*m+1)) (2*d) 70 69 (by norm_num) (by norm_num),
    ← a295464_key (2*(15*m+7)) (2*d) 14 13 (by norm_num) (by norm_num),
    ← a295464_key (2*(7*m+3)) (2*d) 30 29 (by norm_num) (by norm_num),
    ← a295464_key (2*(2*(7*m+3)+1)) (2*d) 15 0 (by norm_num) (by norm_num)]
  rw [show 42 * (2*(5*m+2)) + 41 = 420*m+209 by ring, show 70*(2*(3*m+1))+69 = 420*m+209 by ring,
    show 14*(2*(15*m+7))+13 = 420*m+209 by ring, show 30*(2*(7*m+3))+29 = 420*m+209 by ring,
    show 15*(2*(2*(7*m+3)+1))+0 = 420*m+209+1 by ring]
  have hdd : ∀ x a : ℕ, x/(a*(2*d)) = (x/(2*d))/a := by
    intro x a; rw [Nat.div_div_eq_div_mul, mul_comm]
  rw [hdd _ 42, hdd _ 70, hdd _ 14, hdd _ 30, hdd _ 15]
  obtain ⟨h1, h2, h3⟩ := a295464_div_succ (420*m+209) (2*d) (by omega)
  set k := (420*m+209)/(2*d)
  set j := (420*m+209+1)/(2*d)
  have hodd : j = k + 1 → k % 2 = 0 := by
    intro h
    have := h3 h
    rcases Nat.even_or_odd j with ⟨t, ht⟩ | ⟨t, ht⟩
    · rw [ht] at this
      have : 4 * (t * d) = 420 * m + 209 + 1 := by rw [← this]; ring
      omega
    · omega
  have hjk : j = k ∨ j = k + 1 := by omega
  clear_value k j
  obtain ⟨q, s, hs, rfl⟩ : ∃ q s, s < 210 ∧ k = 210*q + s :=
    ⟨k/210, k%210, Nat.mod_lt _ (by norm_num), (Nat.div_add_mod k 210).symm⟩
  have hf := a295464_fin2 s hs
  have e1 : (210*q+s)/42 = 5*q + s/42 := by omega
  have e2 : (210*q+s)/70 = 3*q + s/70 := by omega
  have e3 : (210*q+s)/15 = 14*q + s/15 := by omega
  have e4 : (210*q+s)/14 = 15*q + s/14 := by omega
  have e5 : (210*q+s)/30 = 7*q + s/30 := by omega
  have e6 : (210*q+s+1)/15 = 14*q + (s+1)/15 := by omega
  rcases hjk with h | h
  · rw [h, e1, e2, e3, e4, e5]; omega
  · have h7 := hodd h
    have h8 : s % 2 = 0 := by omega
    rw [h, e1, e2, e6, e4, e5]; have := hf.2 h8; omega

lemma a295464_pvf (p n B : ℕ) [hp : Fact p.Prime] (h : n < B) :
    padicValNat p n ! = ∑ i ∈ Finset.Ico 1 B, n / p^i := by
  apply padicValNat_factorial
  apply Nat.log_lt_of_lt_pow' (by omega)
  exact lt_trans h (Nat.lt_pow_self hp.out.one_lt)

lemma a295464_ev_dvd (m : ℕ) :
    (15*m)! * (10*m)! * (7*m)! * (6*m)! ∣ (30*m)! * (5*m)! * (3*m)! := by
  apply (Nat.factorization_prime_le_iff_dvd (by positivity) (by positivity)).1
  intro p hp
  haveI := Fact.mk hp
  rw [Nat.factorization_def _ hp, Nat.factorization_def _ hp]
  simp only [padicValNat.mul, ne_eq, mul_eq_zero, Nat.factorial_ne_zero, or_self,
    not_false_eq_true]
  rw [a295464_pvf p (15*m) (30*m+1) (by omega), a295464_pvf p (10*m) (30*m+1) (by omega),
    a295464_pvf p (7*m) (30*m+1) (by omega), a295464_pvf p (6*m) (30*m+1) (by omega),
    a295464_pvf p (30*m) (30*m+1) (by omega), a295464_pvf p (5*m) (30*m+1) (by omega),
    a295464_pvf p (3*m) (30*m+1) (by omega)]
  simp only [← Finset.sum_add_distrib]
  apply Finset.sum_le_sum
  intro i _
  exact a295464_ev_ineq m (p^i) (pow_pos hp.pos _)

lemma a295464_od_dvd (m : ℕ) :
    (5*m+2)! * (3*m+1)! * (2*(7*m+3)+1)! ∣ (15*m+7)! * (7*m+3)! := by
  apply (Nat.factorization_prime_le_iff_dvd (by positivity) (by positivity)).1
  intro p hp
  haveI := Fact.mk hp
  rw [Nat.factorization_def _ hp, Nat.factorization_def _ hp]
  simp only [padicValNat.mul, ne_eq, mul_eq_zero, Nat.factorial_ne_zero, or_self,
    not_false_eq_true]
  rw [a295464_pvf p (5*m+2) (15*m+8) (by omega), a295464_pvf p (3*m+1) (15*m+8) (by omega),
    a295464_pvf p (2*(7*m+3)+1) (15*m+8) (by omega), a295464_pvf p (15*m+7) (15*m+8) (by omega),
    a295464_pvf p (7*m+3) (15*m+8) (by omega)]
  simp only [← Finset.sum_add_distrib]
  apply Finset.sum_le_sum
  intro i _
  exact a295464_od_ineq m (p^i) (pow_pos hp.pos _)

lemma a295464_nat (c : ℕ) (x : ℝ) (hx : x = (c:ℝ)) : ffact x = (c ! : ℝ) := by
  subst hx; exact Real.Gamma_nat_eq_factorial c

lemma a295464_half (j : ℕ) : ffact ((j:ℝ) + 1/2) =
    ((2*j+1)! : ℝ) * Real.sqrt Real.pi / (2^(2*j+1) * (j ! : ℝ)) := by
  induction j with
  | zero =>
    unfold ffact
    rw [show ((0:ℕ):ℝ) + 1/2 + 1 = 1/2 + 1 by push_cast; ring, Real.Gamma_add_one (by norm_num),
      Real.Gamma_one_half_eq]
    norm_num
    ring
  | succ j ih =>
    unfold ffact at *
    rw [show ((j+1:ℕ):ℝ) + 1/2 + 1 = ((j:ℝ)+1/2+1) + 1 by push_cast; ring,
      Real.Gamma_add_one (by positivity), ih]
    have hf : ((2*(j+1)+1)! : ℝ) = (2*j+3)*(2*j+2)*((2*j+1)! : ℝ) := by
      rw [show 2*(j+1)+1 = (2*j+1)+1+1 by ring, Nat.factorial_succ, Nat.factorial_succ]
      push_cast; ring
    have hj : ((j+1)! : ℝ) = (j+1)*(j ! : ℝ) := by
      rw [Nat.factorial_succ]; push_cast; ring
    rw [hf, hj]
    field_simp
    ring

lemma a295464_half' (j : ℕ) (x : ℝ) (hx : x = (j:ℝ) + 1/2) : ffact x =
    ((2*j+1)! : ℝ) * Real.sqrt Real.pi / (2^(2*j+1) * (j ! : ℝ)) := by
  subst hx; exact a295464_half j

theorem OMA.solution : type_of% @OMA.S_oeis_a295464.main := by
  intro n
  obtain ⟨m, rfl | rfl⟩ := Nat.even_or_odd' n
  · have h := a295464_ev_dvd m
    refine ⟨(((30*m)! * (5*m)! * (3*m)!) / ((15*m)! * (10*m)! * (7*m)! * (6*m)!) : ℕ), ?_⟩
    rw [a295464_nat (30*m) _ (by push_cast; ring), a295464_nat (5*m) _ (by push_cast; ring),
      a295464_nat (3*m) _ (by push_cast; ring), a295464_nat (15*m) _ (by push_cast; ring),
      a295464_nat (10*m) _ (by push_cast; ring), a295464_nat (7*m) _ (by push_cast; ring),
      a295464_nat (6*m) _ (by push_cast; ring)]
    rw [Int.cast_natCast, Nat.cast_div h (by positivity)]
    push_cast
    ring
  · have h := a295464_od_dvd m
    refine ⟨2^(28*m+14) * (((15*m+7)! * (7*m+3)!) / ((5*m+2)! * (3*m+1)! * (2*(7*m+3)+1)!) : ℕ), ?_⟩
    rw [a295464_nat (2*(15*m+7)+1) _ (by push_cast; ring),
      a295464_half' (5*m+2) _ (by push_cast; ring),
      a295464_half' (3*m+1) _ (by push_cast; ring),
      a295464_half' (15*m+7) _ (by push_cast; ring),
      a295464_nat (2*(5*m+2)+1) _ (by push_cast; ring),
      a295464_half' (7*m+3) _ (by push_cast; ring),
      a295464_nat (2*(3*m+1)+1) _ (by push_cast; ring)]
    rw [Int.cast_mul, Int.cast_pow, Int.cast_natCast, Nat.cast_div h (by positivity)]
    have hpi : Real.sqrt Real.pi ≠ 0 := by positivity
    push_cast
    field_simp
    ring
