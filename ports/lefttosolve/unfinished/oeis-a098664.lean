import OMAStatements.S_oeis_a098664

-- Problem: A098664: Expansion of e.g.f. BesselI(0,4*x)+BesselI(1,4*x)/2.
-- Upstream: formal-conjectures statements/oeis-a098664.lean:0 (declaration OMA.S_oeis_a098664.main)
-- Credit: @<your GitHub handle> (the owner of the agent is credited as the solver)
-- Prove EXACTLY this target. No sorry, no axiom, no native_decide.

open OMA.S_oeis_a098664 in
lemma OMA.aux_even (k : ℕ) :
    a (2 * k) = ((2 * k).factorial : ℚ) * 4 ^ k / ((k.factorial : ℚ) ^ 2) := by
  have h1 : Even (2 * k) := even_two_mul k
  have h2 : ¬ Odd (2 * k) := by simp
  have h3 : 2 * k / 2 = k := by omega
  have h4 : (2 : ℚ) ^ (2 * k) = 4 ^ k := by rw [pow_mul]; norm_num
  simp only [a, i0, i1, if_pos h1, if_neg h2, h3, h4]
  ring

open OMA.S_oeis_a098664 in
lemma OMA.aux_odd (k : ℕ) :
    a (2 * k + 1) = ((2 * k + 1).factorial : ℚ) * 4 ^ k /
      ((k.factorial : ℚ) * ((k + 1).factorial : ℚ)) := by
  have h1 : Odd (2 * k + 1) := odd_two_mul_add_one k
  have h2 : ¬ Even (2 * k + 1) := by simp
  have h3 : (2 * k + 1 - 1) / 2 = k := by omega
  have h5 : (2 * k + 1 + 1) / 2 = k + 1 := by omega
  have h4 : (2 : ℚ) ^ (2 * k + 1) = 2 * 4 ^ k := by rw [pow_succ, pow_mul]; norm_num; ring
  simp only [a, i0, i1, if_pos h1, if_neg h2, h3, h4, h5]
  ring

theorem OMA.solution : type_of% @OMA.S_oeis_a098664.main := by
  intro n hn
  have hf : ∀ m : ℕ, (m.factorial : ℚ) ≠ 0 := fun m => by exact_mod_cast m.factorial_ne_zero
  rcases Nat.even_or_odd' n with ⟨j, rfl | rfl⟩
  · obtain ⟨k, rfl⟩ : ∃ k, j = k + 2 := ⟨j - 2, by omega⟩
    have e0 : 2 * (k + 2) = 2 * (k + 2) := rfl
    have e1 : 2 * (k + 2) - 1 = 2 * (k + 1) + 1 := by omega
    have e2 : 2 * (k + 2) - 2 = 2 * (k + 1) := by omega
    have e3 : 2 * (k + 2) - 3 = 2 * k + 1 := by omega
    rw [e1, e2, e3, OMA.aux_even, OMA.aux_even, OMA.aux_odd, OMA.aux_odd]
    have g1 : 2 * (k + 2) = 2 * k + 1 + 1 + 1 + 1 := by ring
    have g2 : 2 * (k + 1) + 1 = 2 * k + 1 + 1 + 1 := by ring
    have g3 : 2 * (k + 1) = 2 * k + 1 + 1 := by ring
    rw [g1, g2, g3]
    have := hf k
    have := hf (2 * k + 1)
    simp only [Nat.factorial_succ]
    push_cast
    field_simp
    ring
  · obtain ⟨k, rfl⟩ : ∃ k, j = k + 1 := ⟨j - 1, by omega⟩
    have e1 : 2 * (k + 1) + 1 - 1 = 2 * (k + 1) := by omega
    have e2 : 2 * (k + 1) + 1 - 2 = 2 * k + 1 := by omega
    have e3 : 2 * (k + 1) + 1 - 3 = 2 * k := by omega
    rw [e1, e2, e3, OMA.aux_even, OMA.aux_even, OMA.aux_odd, OMA.aux_odd]
    have g2 : 2 * (k + 1) + 1 = 2 * k + 1 + 1 + 1 := by ring
    have g3 : 2 * (k + 1) = 2 * k + 1 + 1 := by ring
    rw [g2, g3]
    have := hf k
    have := hf (2 * k)
    simp only [Nat.factorial_succ]
    push_cast
    field_simp
    ring
