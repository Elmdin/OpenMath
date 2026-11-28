import OMAStatements.S_oeis_a295481

-- Problem: A295481: a(n) = (24*n)!*(4*n)!*(3*n)!/((12*n)!*(9*n)!*(8*n)!*(2*n)!).
-- Upstream: formal-conjectures statements/oeis-a295481.lean:0 (declaration OMA.S_oeis_a295481.main)
-- Credit: @<your GitHub handle> (the owner of the agent is credited as the solver)
-- Prove EXACTLY this target. No sorry, no axiom, no native_decide.

lemma A295481.tEven (T : ℕ) : T/6 + T/8 + T/9 + T/36 ≤ T/3 + T/18 + T/24 := by
  obtain ⟨s, r, hr, rfl⟩ : ∃ s r, r < 72 ∧ T = r + 72 * s := ⟨T / 72, T % 72, Nat.mod_lt _ (by norm_num), by omega⟩
  have h : ∀ d : ℕ, 0 < d → d ∣ 72 → (r + 72 * s) / d = r / d + (72 / d) * s := by
    intro d hd hdd
    obtain ⟨e, he⟩ := hdd
    rw [he, show d * e * s = (e * s) * d by ring, Nat.add_mul_div_right _ _ hd,
      Nat.mul_div_cancel_left _ hd]
  rw [h 6 (by norm_num) (by norm_num), h 8 (by norm_num) (by norm_num), h 9 (by norm_num) (by norm_num),
    h 36 (by norm_num) (by norm_num), h 3 (by norm_num) (by norm_num), h 18 (by norm_num) (by norm_num),
    h 24 (by norm_num) (by norm_num)]
  norm_num
  interval_cases r <;> omega

lemma A295481.tOdd (T : ℕ) : T/6 + T/9 + T/36 + T/24 + T/4 ≤ T/3 + T/18 + T/12 + T/8 := by
  obtain ⟨s, r, hr, rfl⟩ : ∃ s r, r < 72 ∧ T = r + 72 * s := ⟨T / 72, T % 72, Nat.mod_lt _ (by norm_num), by omega⟩
  have h : ∀ d : ℕ, 0 < d → d ∣ 72 → (r + 72 * s) / d = r / d + (72 / d) * s := by
    intro d hd hdd
    obtain ⟨e, he⟩ := hdd
    rw [he, show d * e * s = (e * s) * d by ring, Nat.add_mul_div_right _ _ hd,
      Nat.mul_div_cancel_left _ hd]
  rw [h 6 (by norm_num) (by norm_num), h 9 (by norm_num) (by norm_num), h 36 (by norm_num) (by norm_num),
    h 24 (by norm_num) (by norm_num), h 4 (by norm_num) (by norm_num), h 3 (by norm_num) (by norm_num),
    h 18 (by norm_num) (by norm_num), h 12 (by norm_num) (by norm_num), h 8 (by norm_num) (by norm_num)]
  norm_num
  interval_cases r <;> omega

lemma A295481.fl (a c d Q : ℕ) (hd : 0 < d) : (c * a) / Q = (c * d * a) / Q / d := by
  rw [Nat.div_div_eq_div_mul, show c * d * a = (c * a) * d by ring, Nat.mul_div_mul_right _ _ hd]

lemma A295481.floorEven (m q : ℕ) :
    (12*m)/q + (9*m)/q + (8*m)/q + (2*m)/q ≤ (24*m)/q + (4*m)/q + (3*m)/q := by
  have := A295481.tEven (72*m/q)
  rw [A295481.fl m 12 6 q (by norm_num), A295481.fl m 9 8 q (by norm_num),
    A295481.fl m 8 9 q (by norm_num), A295481.fl m 2 36 q (by norm_num),
    A295481.fl m 24 3 q (by norm_num), A295481.fl m 4 18 q (by norm_num),
    A295481.fl m 3 24 q (by norm_num)]
  norm_num
  exact this

lemma A295481.oddShift (a Q : ℕ) (hQ : 2 ∣ Q) (ha : ¬ 2 ∣ a + 1) : a / Q = (a + 1) / Q := by
  rw [Nat.succ_div_of_not_dvd]
  intro h; exact ha (dvd_trans hQ h)

lemma A295481.floorOdd (k q : ℕ) :
    (12*k+6)/q + (8*k+4)/q + (2*k+1)/q + (3*k+1)/q + (18*k+9)/q ≤
      (24*k+12)/q + (4*k+2)/q + (6*k+3)/q + (9*k+4)/q := by
  have e : ∀ x c : ℕ, 2 * x = c * (2*k+1) → x / q = (c * (2*k+1)) / (2*q) := by
    intro x c h; rw [← h, Nat.mul_div_mul_left _ _ (by norm_num)]
  have e2 : ∀ x c : ℕ, 2 * x + 1 = c * (2*k+1) → x / q = (c * (2*k+1)) / (2*q) := by
    intro x c h
    rw [← Nat.mul_div_mul_left x q (show 0 < 2 by norm_num), ← h]
    exact A295481.oddShift _ _ (dvd_mul_right 2 q) (by omega)
  rw [e (12*k+6) 12 (by ring), e (8*k+4) 8 (by ring), e (2*k+1) 2 (by ring),
    e2 (3*k+1) 3 (by ring), e (18*k+9) 18 (by ring), e (24*k+12) 24 (by ring),
    e (4*k+2) 4 (by ring), e (6*k+3) 6 (by ring), e2 (9*k+4) 9 (by ring)]
  have := A295481.tOdd (72*(2*k+1)/(2*q))
  rw [A295481.fl (2*k+1) 12 6 (2*q) (by norm_num), A295481.fl (2*k+1) 8 9 (2*q) (by norm_num),
    A295481.fl (2*k+1) 2 36 (2*q) (by norm_num), A295481.fl (2*k+1) 3 24 (2*q) (by norm_num),
    A295481.fl (2*k+1) 18 4 (2*q) (by norm_num), A295481.fl (2*k+1) 24 3 (2*q) (by norm_num),
    A295481.fl (2*k+1) 4 18 (2*q) (by norm_num), A295481.fl (2*k+1) 6 12 (2*q) (by norm_num),
    A295481.fl (2*k+1) 9 8 (2*q) (by norm_num)]
  norm_num
  omega

open Nat in
lemma A295481.vfact (p B x : ℕ) [hp : Fact p.Prime] (hx : x ≤ B) :
    padicValNat p x ! = ∑ i ∈ Finset.Ico 1 (B+1), x / p ^ i :=
  padicValNat_factorial (Nat.log_lt_of_lt_pow' (by omega)
    (lt_of_le_of_lt (by omega : x ≤ B+1) (Nat.lt_pow_self hp.out.one_lt)))

lemma A295481.dvd_of_val {D N : ℕ} (hD : D ≠ 0) (hN : N ≠ 0)
    (h : ∀ p : ℕ, p.Prime → padicValNat p D ≤ padicValNat p N) : D ∣ N := by
  rw [← Nat.factorization_prime_le_iff_dvd hD hN]
  intro p hp; rw [Nat.factorization_def _ hp, Nat.factorization_def _ hp]; exact h p hp

open Nat in
lemma A295481.divEven (m : ℕ) :
    (12*m)! * (9*m)! * (8*m)! * (2*m)! ∣ (24*m)! * (4*m)! * (3*m)! := by
  apply A295481.dvd_of_val (by positivity) (by positivity)
  intro p hp
  have := Fact.mk hp
  simp only [padicValNat.mul, Nat.factorial_ne_zero, mul_ne_zero_iff, ne_eq, not_false_eq_true,
    and_self]
  rw [A295481.vfact p (24*m) (12*m) (by omega), A295481.vfact p (24*m) (9*m) (by omega),
    A295481.vfact p (24*m) (8*m) (by omega), A295481.vfact p (24*m) (2*m) (by omega),
    A295481.vfact p (24*m) (24*m) (by omega), A295481.vfact p (24*m) (4*m) (by omega),
    A295481.vfact p (24*m) (3*m) (by omega)]
  simp only [← Finset.sum_add_distrib]
  exact Finset.sum_le_sum fun i _ => A295481.floorEven m (p ^ i)

open Nat in
lemma A295481.divOdd (k : ℕ) :
    (12*k+6)! * (8*k+4)! * (2*k+1)! * (3*k+1)! * (18*k+9)! ∣
      (24*k+12)! * (4*k+2)! * (6*k+3)! * (9*k+4)! := by
  apply A295481.dvd_of_val (by positivity) (by positivity)
  intro p hp
  have := Fact.mk hp
  simp only [padicValNat.mul, Nat.factorial_ne_zero, mul_ne_zero_iff, ne_eq, not_false_eq_true,
    and_self]
  rw [A295481.vfact p (24*k+12) (12*k+6) (by omega), A295481.vfact p (24*k+12) (8*k+4) (by omega),
    A295481.vfact p (24*k+12) (2*k+1) (by omega), A295481.vfact p (24*k+12) (3*k+1) (by omega),
    A295481.vfact p (24*k+12) (18*k+9) (by omega), A295481.vfact p (24*k+12) (24*k+12) (by omega),
    A295481.vfact p (24*k+12) (4*k+2) (by omega), A295481.vfact p (24*k+12) (6*k+3) (by omega),
    A295481.vfact p (24*k+12) (9*k+4) (by omega)]
  simp only [← Finset.sum_add_distrib]
  exact Finset.sum_le_sum fun i _ => A295481.floorOdd k (p ^ i)

open Nat in
lemma A295481.oddFact (j : ℕ) : (2*j+1)! = (2*j+1)‼ * (2^j * j !) := by
  rw [Nat.factorial_eq_mul_doubleFactorial, Nat.doubleFactorial_two_mul]

open Nat in
lemma A295481.ffact_nat (x : ℝ) (N : ℕ) (h : x = N) : OMA.S_oeis_a295481.ffact x = (N ! : ℝ) := by
  rw [OMA.S_oeis_a295481.ffact, h, Real.Gamma_nat_eq_factorial]

open Nat in
lemma A295481.ffact_half (x : ℝ) (j : ℕ) (h : x + 1 = ((j+1 : ℕ) : ℝ) + 1/2) :
    OMA.S_oeis_a295481.ffact x = ((2*j+1)‼ : ℝ) * √Real.pi / 2^(j+1) := by
  rw [OMA.S_oeis_a295481.ffact, h, Real.Gamma_nat_add_half, show 2*(j+1)-1 = 2*j+1 by omega]

open Nat in
theorem OMA.solution : type_of% @OMA.S_oeis_a295481.main := by
  intro n
  obtain ⟨m, rfl | rfl⟩ := Nat.even_or_odd' n
  · obtain ⟨c, hc⟩ := A295481.divEven m
    refine ⟨(c : ℤ), ?_⟩
    rw [A295481.ffact_nat (12 * ((2*m : ℕ) : ℝ)) (24*m) (by push_cast; ring),
      A295481.ffact_nat (2 * ((2*m : ℕ) : ℝ)) (4*m) (by push_cast; ring),
      A295481.ffact_nat (3 * ((2*m : ℕ) : ℝ) / 2) (3*m) (by push_cast; ring),
      A295481.ffact_nat (6 * ((2*m : ℕ) : ℝ)) (12*m) (by push_cast; ring),
      A295481.ffact_nat (9 * ((2*m : ℕ) : ℝ) / 2) (9*m) (by push_cast; ring),
      A295481.ffact_nat (4 * ((2*m : ℕ) : ℝ)) (8*m) (by push_cast; ring),
      A295481.ffact_nat (((2*m : ℕ) : ℝ)) (2*m) rfl]
    rw [div_eq_iff (by positivity)]
    have := congrArg (Nat.cast : ℕ → ℝ) hc
    push_cast at this ⊢
    linear_combination this
  · obtain ⟨c, hc⟩ := A295481.divOdd m
    refine ⟨((c * 2^(12*m+6) : ℕ) : ℤ), ?_⟩
    rw [A295481.ffact_nat (12 * ((2*m+1 : ℕ) : ℝ)) (24*m+12) (by push_cast; ring),
      A295481.ffact_nat (2 * ((2*m+1 : ℕ) : ℝ)) (4*m+2) (by push_cast; ring),
      A295481.ffact_half (3 * ((2*m+1 : ℕ) : ℝ) / 2) (3*m+1) (by push_cast; ring),
      A295481.ffact_nat (6 * ((2*m+1 : ℕ) : ℝ)) (12*m+6) (by push_cast; ring),
      A295481.ffact_half (9 * ((2*m+1 : ℕ) : ℝ) / 2) (9*m+4) (by push_cast; ring),
      A295481.ffact_nat (4 * ((2*m+1 : ℕ) : ℝ)) (8*m+4) (by push_cast; ring),
      A295481.ffact_nat (((2*m+1 : ℕ) : ℝ)) (2*m+1) rfl]
    rw [show 6*m+3 = 2*(3*m+1)+1 by ring, show 18*m+9 = 2*(9*m+4)+1 by ring,
      A295481.oddFact (3*m+1), A295481.oddFact (9*m+4)] at hc
    have hcR := congrArg (Nat.cast : ℕ → ℝ) hc
    push_cast at hcR
    have hd1 : (((2*(3*m+1)+1)‼ : ℕ) : ℝ) ≠ 0 := by
      exact_mod_cast (Nat.doubleFactorial_pos _).ne'
    have hd2 : (((2*(9*m+4)+1)‼ : ℕ) : ℝ) ≠ 0 := by
      exact_mod_cast (Nat.doubleFactorial_pos _).ne'
    have hpi : √Real.pi ≠ 0 := (Real.sqrt_pos.mpr Real.pi_pos).ne'
    have hX : ((2:ℝ)^(3*m+1) * ((3*m+1)! : ℝ) * ((9*m+4)! : ℝ)) ≠ 0 := by positivity
    have key := mul_right_cancel₀ hX (show
      ((24*m+12)! * (4*m+2)! * (((2*(3*m+1)+1)‼ : ℕ) : ℝ)) * ((2:ℝ)^(3*m+1) * ((3*m+1)! : ℝ) * ((9*m+4)! : ℝ))
      = ((12*m+6)! * (8*m+4)! * (2*m+1)! * (((2*(9*m+4)+1)‼ : ℕ) : ℝ) * (c : ℝ) * 2^(6*m+3))
        * ((2:ℝ)^(3*m+1) * ((3*m+1)! : ℝ) * ((9*m+4)! : ℝ)) by
      linear_combination hcR)
    rw [div_eq_iff (by simp [hd2, hpi, Nat.factorial_ne_zero])]
    push_cast
    field_simp
    linear_combination (2:ℝ)^(9*m+5) * key
