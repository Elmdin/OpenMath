import OMAStatements.S_oeis_a281946

namespace OMA.S_oeis_a281946

lemma f_step (j : ℕ) :
    (((j + 2).choose 3 : ℕ) : ℚ) + 3 * (((j + 2).choose 4 : ℕ) : ℚ) =
      (((j + 1).choose 3 : ℕ) : ℚ) + 3 * (((j + 1).choose 4 : ℕ) : ℚ) +
        (j : ℚ) * (((j + 1).choose 2 : ℕ) : ℚ) := by
  rcases j with _ | i
  · simp [Nat.choose]
  · have h1 : (i + 1 + 2).choose 3 = (i + 1 + 1).choose 2 + (i + 1 + 1).choose 3 :=
      Nat.choose_succ_succ' _ _
    have h2 : (i + 1 + 2).choose 4 = (i + 1 + 1).choose 3 + (i + 1 + 1).choose 4 :=
      Nat.choose_succ_succ' _ _
    have h3 : (i + 1 + 1).choose (2 + 1) * (2 + 1) = (i + 1 + 1).choose 2 * (i + 1 + 1 - 2) :=
      Nat.choose_succ_right_eq _ 2
    have h4 : i + 1 + 1 - 2 = i := by omega
    rw [h4] at h3
    rw [h1, h2]
    have h3' : (((i + 1 + 1).choose 3 : ℕ) : ℚ) * 3 = (((i + 1 + 1).choose 2 : ℕ) : ℚ) * i := by
      exact_mod_cast h3
    push_cast
    linarith

lemma stir (j : ℕ) :
    ((Nat.stirlingSecond (j + 2) j : ℕ) : ℚ) =
      (((j + 2).choose 3 : ℕ) : ℚ) + 3 * (((j + 2).choose 4 : ℕ) : ℚ) := by
  induction j with
  | zero => simp [Nat.stirlingSecond, Nat.choose]
  | succ j ih =>
    have e : Nat.stirlingSecond (j + 1 + 2) (j + 1) =
        (j + 1) * Nat.stirlingSecond (j + 2) (j + 1) + Nat.stirlingSecond (j + 2) j :=
      Nat.stirlingSecond_succ_succ _ _
    have e2 : Nat.stirlingSecond (j + 1 + 1) (j + 1) = (j + 1 + 1).choose 2 :=
      Nat.stirlingSecond_succ_self_left _
    rw [e, e2]
    push_cast
    rw [ih, f_step (j + 1)]
    push_cast
    ring

lemma reidx (F : ℕ → ℚ) (c N : ℕ) :
    ∑ k ∈ Finset.Icc c N, F k = ∑ j ∈ Finset.range (N + 1 - c), F (c + j) := by
  rw [← Finset.Ico_add_one_right_eq_Icc, Finset.sum_Ico_eq_sum_range]

lemma a_j (n : ℕ) : a n = (n.factorial : ℚ) * ∑ j ∈ Finset.range n,
    ((((j + 3).choose 3 : ℕ) : ℚ) + 3 * (((j + 3).choose 4 : ℕ) : ℚ)) /
      (((n - (j + 1)).factorial : ℕ) : ℚ) := by
  unfold a
  rw [reidx]
  rw [show n + 2 + 1 - 3 = n by omega]
  congr 1
  refine Finset.sum_congr rfl fun j hj => ?_
  rw [show 3 + j = j + 3 by omega, show n + 2 - (j + 3) = n - (j + 1) by omega]

lemma A_j (n : ℕ) : A 2 n = ((n + 2).factorial : ℚ) / 6 * ∑ j ∈ Finset.range n,
    ((((j + 3).choose 3 : ℕ) : ℚ) + 3 * (((j + 3).choose 4 : ℕ) : ℚ)) /
      (((n - (j + 1)).factorial : ℕ) : ℚ) := by
  unfold A
  rw [Finset.sum_range_succ']
  have h0 : Nat.stirlingSecond (2 + 0) 0 = 0 := rfl
  rw [h0]
  simp only [Nat.cast_zero, mul_zero, zero_div, add_zero]
  rw [show Nat.factorial (2 + 1) = 6 from rfl]
  rw [Finset.mul_sum, Finset.mul_sum]
  refine Finset.sum_congr rfl fun j hj => ?_
  rw [show 2 + (j + 1) = j + 1 + 2 by omega, stir (j + 1), show j + 1 + 2 = j + 3 by omega]
  push_cast
  ring_nf

lemma part1 (n : ℕ) : a n = 3 * A 2 n / ((n + 2).choose 2 : ℚ) := by
  rw [a_j, A_j]
  have hc : (((n + 2).choose 2 : ℕ) : ℚ) = (n + 2) * (n + 1) / 2 := by
    rw [Nat.cast_choose_two]; push_cast; ring
  rw [hc]
  generalize (∑ j ∈ Finset.range n,
    ((((j + 3).choose 3 : ℕ) : ℚ) + 3 * (((j + 3).choose 4 : ℕ) : ℚ)) /
      (((n - (j + 1)).factorial : ℕ) : ℚ)) = S
  have hf : ((n + 2).factorial : ℚ) = (n + 2) * (n + 1) * (n.factorial : ℚ) := by
    rw [Nat.factorial_succ, Nat.factorial_succ]; push_cast; ring
  rw [hf]
  have : ((n : ℚ) + 2) ≠ 0 := by positivity
  have : ((n : ℚ) + 1) ≠ 0 := by positivity
  field_simp
  ring


def ff (k : ℕ) : ℚ := ((k.choose 3 : ℕ) : ℚ) + 3 * ((k.choose 4 : ℕ) : ℚ)

def SA (n : ℕ) : ℚ := ∑ m ∈ Finset.range n, ff (n + 2 - m) / ((m.factorial : ℕ) : ℚ)

def SB (n : ℕ) : ℚ :=
  ∑ m ∈ Finset.range n, (((n + 1 - m).choose 2 : ℕ) : ℚ) / ((m.factorial : ℕ) : ℚ)

lemma a_m (n : ℕ) : a n = (n.factorial : ℚ) * SA n := by
  rw [a_j, SA, ← Finset.sum_range_reflect]
  congr 1
  refine Finset.sum_congr rfl fun m hm => ?_
  have := Finset.mem_range.1 hm
  rw [show n - 1 - m + 3 = n + 2 - m by omega, show n - (n - 1 - m + 1) = m by omega, ff]

lemma b_m (n : ℕ) : b n = (n.factorial : ℚ) * SB n := by
  unfold b
  rw [reidx, show n + 1 + 1 - 2 = n by omega, SB, ← Finset.sum_range_reflect]
  congr 1
  refine Finset.sum_congr rfl fun m hm => ?_
  have := Finset.mem_range.1 hm
  rw [show 2 + (n - 1 - m) = n + 1 - m by omega, show n + 1 - (n + 1 - m) = m by omega]

lemma key (p : ℕ) : SA (p + 1) = SA p + ((p : ℚ) + 1) * SB (p + 1) - SB p := by
  have hsplit : ((p : ℚ) + 1) * SB (p + 1) =
      ∑ m ∈ Finset.range (p + 1), ((p + 1 - m : ℕ) : ℚ) *
        (((p + 1 + 1 - m).choose 2 : ℕ) : ℚ) / ((m.factorial : ℕ) : ℚ) +
      ∑ m ∈ Finset.range (p + 1), (m : ℚ) *
        (((p + 1 + 1 - m).choose 2 : ℕ) : ℚ) / ((m.factorial : ℕ) : ℚ) := by
    rw [SB, Finset.mul_sum, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun m hm => ?_
    have := Finset.mem_range.1 hm
    rw [Nat.cast_sub (by omega)]
    push_cast
    ring
  have hsec : ∑ m ∈ Finset.range (p + 1), (m : ℚ) *
        (((p + 1 + 1 - m).choose 2 : ℕ) : ℚ) / ((m.factorial : ℕ) : ℚ) = SB p := by
    rw [Finset.sum_range_succ', SB]
    simp only [Nat.cast_zero, zero_mul, zero_div, add_zero]
    refine Finset.sum_congr rfl fun m hm => ?_
    rw [show p + 1 + 1 - (m + 1) = p + 1 - m by omega, Nat.factorial_succ]
    have : ((m.factorial : ℕ) : ℚ) ≠ 0 := by positivity
    push_cast
    field_simp
  have hfirst : SA (p + 1) =
      ∑ m ∈ Finset.range (p + 1), ff (p + 1 + 1 - m) / ((m.factorial : ℕ) : ℚ) +
      ∑ m ∈ Finset.range (p + 1), ((p + 1 - m : ℕ) : ℚ) *
        (((p + 1 + 1 - m).choose 2 : ℕ) : ℚ) / ((m.factorial : ℕ) : ℚ) := by
    rw [SA, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun m hm => ?_
    have := Finset.mem_range.1 hm
    obtain ⟨j, hj⟩ : ∃ j, j = p + 1 - m := ⟨_, rfl⟩
    rw [show p + 1 + 2 - m = j + 2 by omega, show p + 1 + 1 - m = j + 1 by omega, ← hj, ff, ff,
      f_step j]
    ring
  have hext : ∑ m ∈ Finset.range (p + 1), ff (p + 1 + 1 - m) / ((m.factorial : ℕ) : ℚ) =
      SA p := by
    rw [Finset.sum_range_succ, SA, show p + 1 + 1 - p = 2 by omega]
    simp only [ff, show Nat.choose 2 3 = 0 from rfl, show Nat.choose 2 4 = 0 from rfl,
      Nat.cast_zero, mul_zero, add_zero, zero_div]
  rw [hfirst, hext, hsplit, hsec]
  ring

lemma part2 (n : ℕ) (hn : 2 ≤ n) : a n = (n : ℚ) * (a (n - 1) + b n - b (n - 1)) := by
  obtain ⟨p, rfl⟩ : ∃ p, n = p + 1 := ⟨n - 1, by omega⟩
  rw [Nat.add_sub_cancel, a_m, a_m, b_m, b_m, key, Nat.factorial_succ]
  push_cast
  ring

end OMA.S_oeis_a281946

theorem OMA.solution : type_of% @OMA.S_oeis_a281946.main :=
  ⟨fun n _ => OMA.S_oeis_a281946.part1 n, OMA.S_oeis_a281946.part2⟩

