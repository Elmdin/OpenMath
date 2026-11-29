import OMAStatements.S_oeis_a281912

-- Problem: A281912: Number of sequences of balls colored with at most n colors such that exactly one ball is of a color seen earlier in the sequence.
-- Upstream: formal-conjectures statements/oeis-a281912.lean:0 (declaration OMA.S_oeis_a281912.main)
-- Credit: @<your GitHub handle> (the owner of the agent is credited as the solver)
-- Prove EXACTLY this target. No sorry, no axiom, no native_decide.

open Finset

namespace OMAA281912

open OMA.S_oeis_a281912

lemma tele (n : ℕ) :
    ∑ i ∈ range (n + 1), (1 - (i : ℚ)) / (i.factorial : ℚ) = 1 / (n.factorial : ℚ) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [sum_range_succ, ih, Nat.factorial_succ]
    push_cast
    have : (n.factorial : ℚ) ≠ 0 := by positivity
    field_simp
    ring

lemma icc_sum (n : ℕ) :
    ∑ k ∈ Icc 2 (n + 1), (k.choose 2 : ℚ) / ((n + 1 - k).factorial : ℚ)
      = ∑ j ∈ range n, (((j + 1 + 1).choose 2 : ℕ) : ℚ) / ((n - (j + 1)).factorial : ℚ) := by
  have h1 : Icc 2 (n + 1) = Ico 2 (n + 2) := by
    ext x; simp only [mem_Icc, mem_Ico]; omega
  rw [h1, sum_Ico_eq_sum_range, show n + 2 - 2 = n by omega]
  apply sum_congr rfl
  intro j _
  rw [show 2 + j = j + 1 + 1 by omega, show n + 1 - (j + 1 + 1) = n - (j + 1) by omega]

lemma a_refl (n : ℕ) : a n = (n.factorial : ℚ) *
    ∑ i ∈ range n, (((n + 1 - i).choose 2 : ℕ) : ℚ) / (i.factorial : ℚ) := by
  unfold a
  rw [icc_sum]
  congr 1
  rw [← sum_range_reflect (fun i => (((n + 1 - i).choose 2 : ℕ) : ℚ) / (i.factorial : ℚ)) n]
  apply sum_congr rfl
  intro j hj
  rw [mem_range] at hj
  rw [show n + 1 - (n - 1 - j) = j + 1 + 1 by omega, show n - 1 - j = n - (j + 1) by omega]

lemma c_succ (n : ℕ) :
    ∑ i ∈ range (n + 1), (((n + 1 + 1 - i).choose 2 : ℕ) : ℚ) / (i.factorial : ℚ)
      = ∑ i ∈ range n, (((n + 1 - i).choose 2 : ℕ) : ℚ) / (i.factorial : ℚ)
        + ∑ i ∈ range (n + 1), ((n : ℚ) + 1 - i) / (i.factorial : ℚ) := by
  have h : ∀ i ∈ range (n + 1), (((n + 1 + 1 - i).choose 2 : ℕ) : ℚ) / (i.factorial : ℚ)
      = (((n + 1 - i).choose 2 : ℕ) : ℚ) / (i.factorial : ℚ)
        + ((n : ℚ) + 1 - i) / (i.factorial : ℚ) := by
    intro i hi
    rw [mem_range] at hi
    have hc : (n + 1 - i + 1).choose 2 = (n + 1 - i).choose 1 + (n + 1 - i).choose 2 :=
      Nat.choose_succ_succ' _ _
    rw [show n + 1 + 1 - i = n + 1 - i + 1 by omega, hc, Nat.choose_one_right]
    push_cast [Nat.cast_sub (show i ≤ n + 1 by omega)]
    ring
  rw [sum_congr rfl h, sum_add_distrib,
    sum_range_succ (fun i => (((n + 1 - i).choose 2 : ℕ) : ℚ) / (i.factorial : ℚ))]
  simp

lemma rec (n : ℕ) : a (n + 1) = ((n : ℚ) + 1) * (a n + e (n + 1) - e n) := by
  have he : ∀ m, e m = (m.factorial : ℚ) * ∑ k ∈ range (m + 1), 1 / (k.factorial : ℚ) := by
    intro m; unfold e; rw [mul_sum]; apply sum_congr rfl; intro k _; ring
  have hS : ∑ i ∈ range (n + 1), ((n : ℚ) + 1 - i) / (i.factorial : ℚ)
      = (n : ℚ) * ∑ k ∈ range (n + 1), 1 / (k.factorial : ℚ) + 1 / (n.factorial : ℚ) := by
    rw [← tele n, mul_sum, ← sum_add_distrib]; apply sum_congr rfl; intro i _; ring
  rw [a_refl, a_refl, c_succ, hS, he, he,
    sum_range_succ (fun k => 1 / (k.factorial : ℚ)) (n + 1), Nat.factorial_succ]
  push_cast
  have : (n.factorial : ℚ) ≠ 0 := by positivity
  field_simp
  ring

lemma part1 (n : ℕ) : a n = 2 * A 1 n / ((n : ℚ) + 1) := by
  unfold A
  have h2 : ∀ j ∈ range (n + 1),
      ((1 + n).factorial : ℚ) * (Nat.stirlingSecond (1 + j) j : ℚ) / ((n - j).factorial : ℚ)
        = (((n : ℚ) + 1) * n.factorial) * ((((j + 1).choose 2 : ℕ) : ℚ) / ((n - j).factorial : ℚ)) := by
    intro j _
    rw [add_comm 1 j, Nat.stirlingSecond_succ_self_left, add_comm 1 n, Nat.factorial_succ]
    push_cast; ring
  rw [sum_congr rfl h2, ← mul_sum, sum_range_succ']
  unfold a
  rw [icc_sum]
  simp only [zero_add, Nat.reduceAdd]
  simp
  have : (n.factorial : ℚ) ≠ 0 := by positivity
  have : (n : ℚ) + 1 ≠ 0 := by positivity
  field_simp

end OMAA281912

theorem OMA.solution : type_of% @OMA.S_oeis_a281912.main := by
  refine ⟨fun n _ => OMAA281912.part1 n, fun n hn => ?_⟩
  obtain ⟨m, rfl⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
  rw [Nat.add_sub_cancel, OMAA281912.rec m]
  push_cast
  ring
