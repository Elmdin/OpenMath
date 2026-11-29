import OMAStatements.S_oeis_a061164

-- Problem: A061164: a(n) = (20*n)!*n!/((10*n)!*(7*n)!*(4*n)!).
-- Upstream: formal-conjectures statements/oeis-a061164.lean:0 (declaration OMA.S_oeis_a061164.main)
-- Credit: @<your GitHub handle> (the owner of the agent is credited as the solver)
-- Prove EXACTLY this target. No sorry, no axiom, no native_decide.

open Finset

lemma A_fz (p : ℕ) (hp : p.Prime) (b : ℕ) : ∀ A : List ℕ, (∀ a ∈ A, a < b) →
    (A.map Nat.factorial).prod.factorization p
      = ∑ i ∈ Finset.Ico 1 b, (A.map (fun a => a / p ^ i)).sum
  | [], _ => by simp
  | a :: A, h => by
    have hA : (A.map Nat.factorial).prod ≠ 0 := by
      exact List.prod_ne_zero (by simp [Nat.factorial_ne_zero])
    simp only [List.map_cons, List.prod_cons, List.sum_cons]
    rw [Nat.factorization_mul (Nat.factorial_ne_zero a) hA, Finsupp.add_apply,
      Nat.factorization_factorial hp (lt_of_le_of_lt (Nat.log_le_self p a) (h a (by simp))),
      A_fz p hp b A (fun x hx => h x (by simp [hx])), Finset.sum_add_distrib]

lemma A_dvd (A B : List ℕ)
    (h : ∀ q, 0 < q → (B.map (· / q)).sum ≤ (A.map (· / q)).sum) :
    (B.map Nat.factorial).prod ∣ (A.map Nat.factorial).prod := by
  have hA : (A.map Nat.factorial).prod ≠ 0 := by
    exact List.prod_ne_zero (by simp [Nat.factorial_ne_zero])
  have hB : (B.map Nat.factorial).prod ≠ 0 := by
    exact List.prod_ne_zero (by simp [Nat.factorial_ne_zero])
  rw [← Nat.factorization_le_iff_dvd hB hA, Finsupp.le_def]
  intro p
  by_cases hp : p.Prime
  · rw [A_fz p hp (A.sum + B.sum + 1) A, A_fz p hp (A.sum + B.sum + 1) B]
    · exact Finset.sum_le_sum fun i _ => h _ (pow_pos hp.pos _)
    · intro x hx; have := List.le_sum_of_mem hx; omega
    · intro x hx; have := List.le_sum_of_mem hx; omega
  · simp [Nat.factorization_eq_zero_of_not_prime _ hp]

lemma A_140 (c d u Q : ℕ) (h : c * d = 140) : c * u / Q = (140 * u / Q) / d := by
  have hd : 0 < d := by rcases Nat.eq_zero_or_pos d with h0 | h0 <;> [simp [h0] at h; exact h0]
  rw [Nat.div_div_eq_div_mul, ← h, show c * d * u = c * u * d by ring, Nat.mul_div_mul_right _ _ hd]

lemma A_split (d e a r : ℕ) (h : d * e = 140) : (140 * a + r) / d = e * a + r / d := by
  have hd : 0 < d := by rcases Nat.eq_zero_or_pos d with h0 | h0 <;> [simp [h0] at h; exact h0]
  rw [← h, show d * e * a + r = d * (e * a) + r by ring, Nat.mul_add_div hd]

lemma A_even (m : ℕ) : (10 * m).factorial * (4 * m).factorial * (7 * m).factorial ∣
    (20 * m).factorial * m.factorial := by
  have := A_dvd [20 * m, m] [10 * m, 4 * m, 7 * m] (by
    intro q hq
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil]
    rw [A_140 20 7 m q (by norm_num), A_140 10 14 m q (by norm_num), A_140 4 35 m q (by norm_num),
      A_140 7 20 m q (by norm_num), show m / q = 1 * m / q by simp, A_140 1 140 m q (by norm_num)]
    generalize 140 * m / q = k
    have key : ∀ r < 140, r / 14 + r / 35 + r / 20 ≤ r / 7 + r / 140 := by decide
    rw [← Nat.div_add_mod k 140]
    have hr := Nat.mod_lt k (show 140 > 0 by norm_num)
    have := key _ hr
    rw [A_split 7 20 _ _ (by norm_num), A_split 14 10 _ _ (by norm_num), A_split 35 4 _ _ (by norm_num),
      A_split 20 7 _ _ (by norm_num), A_split 140 1 _ _ (by norm_num)]
    omega)
  simpa [mul_assoc] using this

lemma A_half (t q : ℕ) (_hq : 0 < q) : 2 * t / (2 * q) = (2 * t + 1) / (2 * q) := by
  rw [Nat.succ_div]
  have : ¬ (2 * q ∣ 2 * t + 1) := by
    rintro ⟨k, hk⟩; rw [mul_assoc] at hk; omega
  simp [this]

lemma A_odd (m : ℕ) : (5 * (2 * m + 1)).factorial * (2 * (2 * m + 1)).factorial *
    (7 * (2 * m + 1)).factorial * m.factorial ∣
    (10 * (2 * m + 1)).factorial * (2 * m + 1).factorial * (7 * m + 3).factorial := by
  have := A_dvd [10 * (2 * m + 1), 2 * m + 1, 7 * m + 3]
    [5 * (2 * m + 1), 2 * (2 * m + 1), 7 * (2 * m + 1), m] (by
    intro q hq
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil]
    have e : ∀ x, x / q = 2 * x / (2 * q) := fun x => (Nat.mul_div_mul_left x q (by norm_num)).symm
    rw [e (10 * (2 * m + 1)), e (2 * m + 1), e (7 * m + 3), e (5 * (2 * m + 1)),
      e (2 * (2 * m + 1)), e (7 * (2 * m + 1)), e m,
      show 2 * (7 * m + 3) = 2 * (7 * m + 3) by rfl, A_half (7 * m + 3) q hq, A_half m q hq]
    set u := 2 * m + 1 with hu
    rw [show 2 * (10 * u) = 20 * u by ring, show 2 * u = 2 * u by rfl,
      show 2 * (7 * m + 3) + 1 = 7 * u by omega, show 2 * (5 * u) = 10 * u by ring,
      show 2 * (2 * u) = 4 * u by ring, show 2 * (7 * u) = 14 * u by ring]
    generalize 2 * q = Q
    rw [A_140 20 7 u Q (by norm_num), A_140 2 70 u Q (by norm_num), A_140 7 20 u Q (by norm_num),
      A_140 10 14 u Q (by norm_num), A_140 4 35 u Q (by norm_num), A_140 14 10 u Q (by norm_num),
      show u / Q = 1 * u / Q by simp, A_140 1 140 u Q (by norm_num)]
    generalize 140 * u / Q = k
    have key : ∀ r < 140, r / 14 + r / 35 + r / 10 + r / 140 ≤ r / 7 + r / 70 + r / 20 := by decide
    rw [← Nat.div_add_mod k 140]
    have hr := Nat.mod_lt k (show 140 > 0 by norm_num)
    have := key _ hr
    rw [A_split 7 20 _ _ (by norm_num), A_split 14 10 _ _ (by norm_num), A_split 35 4 _ _ (by norm_num),
      A_split 20 7 _ _ (by norm_num), A_split 140 1 _ _ (by norm_num), A_split 70 2 _ _ (by norm_num),
      A_split 10 14 _ _ (by norm_num)]
    omega)
  simpa [mul_assoc] using this

lemma B_asc (m : ℕ) : ∀ k, m.factorial * ∏ j ∈ range k, (m + 1 + j) = (m + k).factorial
  | 0 => by simp
  | k + 1 => by
    rw [prod_range_succ, ← mul_assoc, B_asc m k, show m + (k + 1) = (m + k) + 1 by ring,
      Nat.factorial_succ]; ring

lemma B_even (m : ℕ) : m.factorial * ∏ j ∈ range (3 * (2 * m)), (2 * m + 2 + 2 * j)
    = 2 ^ (6 * m) * (7 * m).factorial := by
  have : ∏ j ∈ range (3 * (2 * m)), (2 * m + 2 + 2 * j)
      = ∏ j ∈ range (3 * (2 * m)), (2 * (m + 1 + j)) := prod_congr rfl fun j _ => by ring
  rw [this, prod_mul_distrib, prod_const, card_range, mul_left_comm, B_asc,
    show 3 * (2 * m) = 6 * m by ring, show m + 6 * m = 7 * m by ring]

lemma B_odd (m : ℕ) : ∀ k, (2 * m + 1).factorial * 2 ^ k * (m + k).factorial *
    ∏ j ∈ range k, (2 * m + 3 + 2 * j) = (2 * (m + k) + 1).factorial * m.factorial
  | 0 => by simp
  | k + 1 => by
    have ih := B_odd m k
    rw [prod_range_succ, show m + (k + 1) = (m + k) + 1 by ring, Nat.factorial_succ (m + k),
      show 2 * (m + k + 1) + 1 = (2 * (m + k) + 1 + 1) + 1 by ring,
      Nat.factorial_succ (2 * (m + k) + 1 + 1), Nat.factorial_succ (2 * (m + k) + 1), mul_assoc _ _ m.factorial,
      mul_assoc _ _ m.factorial, ← ih, pow_succ]
    ring

lemma B_gamma (x : ℝ) (hx : 0 < x) : ∀ k : ℕ,
    Real.Gamma (x + k) = Real.Gamma x * ∏ j ∈ range k, (x + j)
  | 0 => by simp
  | k + 1 => by
    rw [prod_range_succ, Nat.cast_succ, ← add_assoc, Real.Gamma_add_one (by positivity),
      B_gamma x hx k]; ring

lemma C_key (n : ℕ) : ∃ Z : ℕ, (5 * n).factorial * (2 * n).factorial *
    (∏ j ∈ range (3 * n), (n + 2 + 2 * j)) * Z = 2 ^ (3 * n) * (10 * n).factorial := by
  rcases Nat.even_or_odd' n with ⟨m, rfl | rfl⟩
  · obtain ⟨c, hc⟩ := A_even m
    refine ⟨c, Nat.eq_of_mul_eq_mul_left (Nat.factorial_pos m) ?_⟩
    have e := B_even m
    set P := ∏ j ∈ range (3 * (2 * m)), (2 * m + 2 + 2 * j) with hP
    rw [show 5 * (2 * m) = 10 * m by ring, show 2 * (2 * m) = 4 * m by ring,
      show 10 * (2 * m) = 20 * m by ring]
    calc m.factorial * ((10 * m).factorial * (4 * m).factorial * P * c)
        = (m.factorial * P) * ((10 * m).factorial * (4 * m).factorial * c) := by ring
      _ = 2 ^ (6 * m) * ((10 * m).factorial * (4 * m).factorial * (7 * m).factorial * c) := by
          rw [e]; ring
      _ = m.factorial * (2 ^ (3 * (2 * m)) * (20 * m).factorial) := by
          rw [← hc, show 3 * (2 * m) = 6 * m by ring]; ring
  · obtain ⟨c, hc⟩ := A_odd m
    refine ⟨2 ^ (6 * (2 * m + 1)) * c, ?_⟩
    have e := B_odd m (3 * (2 * m + 1))
    have hPP : ∏ j ∈ range (3 * (2 * m + 1)), (2 * m + 1 + 2 + 2 * j)
        = ∏ j ∈ range (3 * (2 * m + 1)), (2 * m + 3 + 2 * j) := prod_congr rfl fun j _ => by ring
    rw [hPP]
    set P := ∏ j ∈ range (3 * (2 * m + 1)), (2 * m + 3 + 2 * j) with hP
    rw [show m + 3 * (2 * m + 1) = 7 * m + 3 by ring,
      show 2 * (7 * m + 3) + 1 = 7 * (2 * m + 1) by ring] at e
    have hK : 0 < (2 * m + 1).factorial * 2 ^ (3 * (2 * m + 1)) * (7 * m + 3).factorial := by
      positivity
    apply Nat.eq_of_mul_eq_mul_left hK
    calc (2 * m + 1).factorial * 2 ^ (3 * (2 * m + 1)) * (7 * m + 3).factorial *
          ((5 * (2 * m + 1)).factorial * (2 * (2 * m + 1)).factorial * P * (2 ^ (6 * (2 * m + 1)) * c))
        = ((2 * m + 1).factorial * 2 ^ (3 * (2 * m + 1)) * (7 * m + 3).factorial * P) *
          ((5 * (2 * m + 1)).factorial * (2 * (2 * m + 1)).factorial * (2 ^ (6 * (2 * m + 1)) * c)) := by
          ring
      _ = 2 ^ (6 * (2 * m + 1)) * ((5 * (2 * m + 1)).factorial * (2 * (2 * m + 1)).factorial *
            (7 * (2 * m + 1)).factorial * m.factorial * c) := by rw [e]; ring
      _ = _ := by rw [← hc, show 6 * (2 * m + 1) = 3 * (2 * m + 1) + 3 * (2 * m + 1) by ring, pow_add]; ring

theorem OMA.solution : type_of% @OMA.S_oeis_a061164.main := by
  intro n
  obtain ⟨Z, hZ⟩ := C_key n
  refine ⟨Z, ?_⟩
  have hZr : ((5 * n).factorial : ℝ) * ((2 * n).factorial : ℝ) *
      ((∏ j ∈ range (3 * n), (n + 2 + 2 * j) : ℕ) : ℝ) * (Z : ℝ)
      = (2 : ℝ) ^ (3 * n) * ((10 * n).factorial : ℝ) := by exact_mod_cast hZ
  unfold OMA.S_oeis_a061164.ffact
  have g : ∀ k : ℕ, Real.Gamma ((k : ℝ) + 1) = (k.factorial : ℝ) := Real.Gamma_nat_eq_factorial
  have g10 := g (10 * n)
  have g5 := g (5 * n)
  have g2 := g (2 * n)
  push_cast at g10 g5 g2
  have g7 := B_gamma ((n : ℝ) / 2 + 1) (by positivity) (3 * n)
  rw [show (n : ℝ) / 2 + 1 + ((3 * n : ℕ) : ℝ) = 7 * (n : ℝ) / 2 + 1 by push_cast; ring] at g7
  have hP : (2 : ℝ) ^ (3 * n) * ∏ j ∈ range (3 * n), ((n : ℝ) / 2 + 1 + j)
      = ((∏ j ∈ range (3 * n), (n + 2 + 2 * j) : ℕ) : ℝ) := by
    have h2 : ∏ _j ∈ range (3 * n), (2 : ℝ) = 2 ^ (3 * n) := by simp
    rw [← h2, ← prod_mul_distrib]
    push_cast
    exact prod_congr rfl fun j _ => by ring
  have hG : 0 < Real.Gamma ((n : ℝ) / 2 + 1) := Real.Gamma_pos_of_pos (by positivity)
  rw [g10, g5, g2, g7]
  set Q := ∏ j ∈ range (3 * n), ((n : ℝ) / 2 + 1 + j)
  set P := ((∏ j ∈ range (3 * n), (n + 2 + 2 * j) : ℕ) : ℝ)
  have hQ : 0 < Q := prod_pos fun j _ => by positivity
  have h5 : (0 : ℝ) < ((5 * n).factorial : ℝ) := by exact_mod_cast Nat.factorial_pos _
  have h2' : (0 : ℝ) < ((2 * n).factorial : ℝ) := by exact_mod_cast Nat.factorial_pos _
  rw [div_eq_iff (by positivity)]
  rw [← hP] at hZr
  have h2p : (0 : ℝ) < 2 ^ (3 * n) := by positivity
  apply mul_left_cancel₀ h2p.ne'
  linear_combination (-(Real.Gamma ((n : ℝ) / 2 + 1))) * hZr
