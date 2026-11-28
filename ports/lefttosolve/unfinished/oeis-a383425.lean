import OMAStatements.S_oeis_a383425

-- Problem: A383425: Indices k such that A003849(k) = 0 and A383422(k) = 1.
-- Upstream: formal-conjectures statements/oeis-a383425.lean:0 (declaration OMA.S_oeis_a383425.main)
-- Credit: @<your GitHub handle> (the owner of the agent is credited as the solver)
-- Prove EXACTLY this target. No sorry, no axiom, no native_decide.

namespace OMAaux

open OMA.S_oeis_a383425

lemma fibStep_append (a b : List ℕ) : fibStep (a ++ b) = fibStep a ++ fibStep b := by
  induction a with
  | nil => simp [fibStep]
  | cons x r ih =>
    cases x with
    | zero => simp [fibStep, ih]
    | succ n => simp [fibStep, ih]

lemma fibIter_rec (n : ℕ) : fibIter (n + 2) = fibIter (n + 1) ++ fibIter n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    show fibStep (fibIter (n + 2)) = fibStep (fibIter (n + 1)) ++ fibStep (fibIter n)
    rw [ih, fibStep_append]

lemma lucasIter_rec (n : ℕ) : lucasIter (n + 2) = lucasIter (n + 1) ++ lucasIter n := rfl

section gen
variable (W : ℕ → List ℕ) (h : ∀ n, W (n + 2) = W (n + 1) ++ W n)
include h

lemma gen_prefix (h0 : W 0 <+: W 1) : ∀ n, W n <+: W (n + 1)
  | 0 => h0
  | n + 1 => by rw [h n]; exact List.prefix_append _ _

lemma gen_prefix_le (h0 : W 0 <+: W 1) (m n : ℕ) (hmn : m ≤ n) : W m <+: W n := by
  induction n, hmn using Nat.le_induction with
  | base => exact List.prefix_refl _
  | succ n _ ih => exact ih.trans (gen_prefix W h h0 n)

lemma gen_len (h0 : 1 ≤ (W 0).length) (h1 : 2 ≤ (W 1).length) :
    ∀ n, n + 1 ≤ (W n).length ∧ n + 2 ≤ (W (n + 1)).length := by
  intro n
  induction n with
  | zero => exact ⟨h0, h1⟩
  | succ n ih =>
    refine ⟨ih.2, ?_⟩
    rw [h n, List.length_append]
    omega

omit h in
lemma getD_prefix' {a b : List ℕ} (hp : a <+: b) {k : ℕ} (hk : k < a.length) :
    b.getD k 0 = a.getD k 0 := by
  obtain ⟨t, rfl⟩ := hp
  exact List.getD_append _ _ _ _ hk

lemma gen_getD (h0 : W 0 <+: W 1) (m n k : ℕ) (hm : k < (W m).length)
    (hn : k < (W n).length) : (W m).getD k 0 = (W n).getD k 0 := by
  rcases le_total m n with hmn | hmn
  · exact (getD_prefix' (gen_prefix_le W h h0 m n hmn) hm).symm
  · exact getD_prefix' (gen_prefix_le W h h0 n m hmn) hn

end gen

lemma fib_len (n : ℕ) : n + 1 ≤ (fibIter n).length :=
  (gen_len fibIter fibIter_rec (by decide) (by decide) n).1

lemma luc_len (n : ℕ) : n + 1 ≤ (lucasIter n).length :=
  (gen_len lucasIter lucasIter_rec (by decide) (by decide) n).1

lemma fib_eq (k n : ℕ) (hn : k < (fibIter n).length) :
    A003849 k = (fibIter n).getD k 0 :=
  gen_getD fibIter fibIter_rec (by decide) _ _ _ (by have := fib_len (k + 1); omega) hn

lemma luc_eq (k n : ℕ) (hn : k < (lucasIter n).length) :
    A383422 k = (lucasIter n).getD k 0 :=
  gen_getD lucasIter lucasIter_rec (by decide) _ _ _ (by have := luc_len k; omega) hn

lemma fibStep_head (w : List ℕ) : (fibStep w).getD 0 0 = 0 := by
  cases w with
  | nil => simp [fibStep]
  | cons x r => cases x <;> simp [fibStep]

lemma fibStep_P (w : List ℕ) :
    ∀ k, (fibStep w).getD k 0 ≠ 0 → (fibStep w).getD (k + 1) 0 = 0 := by
  induction w with
  | nil => intro k; simp [fibStep]
  | cons x r ih =>
    intro k hk
    cases x with
    | zero =>
      rcases k with _ | _ | k
      · simp [fibStep] at hk
      · simpa [fibStep] using fibStep_head r
      · simp only [fibStep, List.getD_cons_succ] at hk ⊢
        exact ih k hk
    | succ n =>
      rcases k with _ | k
      · simp [fibStep] at hk
      · simp only [fibStep, List.getD_cons_succ] at hk ⊢
        exact ih k hk

lemma fib_no11 (k : ℕ) (hk : A003849 k ≠ 0) : A003849 (k + 1) = 0 := by
  have l1 : k < (fibIter (k + 2)).length := by have := fib_len (k + 2); omega
  have l2 : k + 1 < (fibIter (k + 2)).length := by have := fib_len (k + 2); omega
  rw [fib_eq k (k + 2) l1] at hk
  rw [fib_eq (k + 1) (k + 2) l2]
  exact fibStep_P (fibIter (k + 1)) k hk

inductive Blk : List ℕ → Prop
  | nil : Blk []
  | b3 (w : List ℕ) : Blk w → Blk (0 :: 1 :: 1 :: w)
  | b4 (w : List ℕ) : Blk w → Blk (0 :: 1 :: 1 :: 0 :: w)

lemma Blk_append {a b : List ℕ} (ha : Blk a) (hb : Blk b) : Blk (a ++ b) := by
  induction ha with
  | nil => simpa using hb
  | b3 w _ ih => exact Blk.b3 _ ih
  | b4 w _ ih => exact Blk.b4 _ ih

lemma luc_blk : ∀ n, Blk (lucasIter (n + 1))
  | 0 => Blk.b3 _ Blk.nil
  | 1 => Blk.b4 _ Blk.nil
  | n + 2 => by
    rw [lucasIter_rec (n + 1)]
    exact Blk_append (luc_blk (n + 1)) (luc_blk n)

lemma Blk_head {w : List ℕ} (hw : Blk w) (hl : 0 < w.length) :
    w.getD 1 0 = 1 ∧ w.getD 2 0 = 1 := by
  cases hw <;> simp at hl ⊢

lemma Blk_window {w : List ℕ} (hw : Blk w) :
    ∀ k, k + 4 ≤ w.length →
      ∃ p, k < p ∧ p ≤ k + 4 ∧ w.getD p 0 = 1 ∧ w.getD (p + 1) 0 = 1 := by
  induction hw with
  | nil => intro k hk; simp at hk
  | b3 w hw ih =>
    intro k hk
    rcases k with _ | _ | _ | k
    · exact ⟨1, by omega, by omega, by simp, by simp⟩
    · have := Blk_head hw (by simp at hk; omega)
      exact ⟨4, by omega, by omega, by simpa using this.1, by simpa using this.2⟩
    · have := Blk_head hw (by simp at hk; omega)
      exact ⟨4, by omega, by omega, by simpa using this.1, by simpa using this.2⟩
    · obtain ⟨p, h1, h2, h3, h4⟩ := ih k (by simp at hk; omega)
      exact ⟨p + 3, by omega, by omega, by simpa using h3, by simpa using h4⟩
  | b4 w hw ih =>
    intro k hk
    rcases k with _ | _ | _ | _ | k
    · exact ⟨1, by omega, by omega, by simp, by simp⟩
    · have := Blk_head hw (by simp at hk; omega)
      exact ⟨5, by omega, by omega, by simpa using this.1, by simpa using this.2⟩
    · have := Blk_head hw (by simp at hk; omega)
      exact ⟨5, by omega, by omega, by simpa using this.1, by simpa using this.2⟩
    · have := Blk_head hw (by simp at hk; omega)
      exact ⟨5, by omega, by omega, by simpa using this.1, by simpa using this.2⟩
    · obtain ⟨p, h1, h2, h3, h4⟩ := ih k (by simp at hk; omega)
      exact ⟨p + 4, by omega, by omega, by simpa using h3, by simpa using h4⟩

lemma luc_window (k : ℕ) :
    ∃ p, k < p ∧ p ≤ k + 4 ∧ A383422 p = 1 ∧ A383422 (p + 1) = 1 := by
  have hl : k + 6 + 1 ≤ (lucasIter (k + 5 + 1)).length := luc_len (k + 6)
  obtain ⟨p, h1, h2, h3, h4⟩ := Blk_window (luc_blk (k + 5)) k (by omega)
  refine ⟨p, h1, h2, ?_, ?_⟩
  · rw [luc_eq p (k + 5 + 1) (by omega)]; exact h3
  · rw [luc_eq (p + 1) (k + 5 + 1) (by omega)]; exact h4

abbrev P : ℕ → Prop := fun k : ℕ => A003849 k = 0 ∧ A383422 k = 1

lemma window (k : ℕ) : ∃ q, k < q ∧ q ≤ k + 5 ∧ P q := by
  obtain ⟨p, h1, h2, h3, h4⟩ := luc_window k
  by_cases hp : A003849 p = 0
  · exact ⟨p, h1, by omega, hp, h3⟩
  · exact ⟨p + 1, by omega, by omega, fib_no11 p hp, h4⟩

lemma P_inf : (setOf P).Infinite :=
  Set.infinite_of_forall_exists_gt fun k => by
    obtain ⟨q, h1, _, h3⟩ := window k
    exact ⟨q, h3, h1⟩

lemma nth_succ_le (m y : ℕ) (hy : P y) (hlt : Nat.nth P m < y) : Nat.nth P (m + 1) ≤ y := by
  classical
  have hc : Nat.nth P (Nat.count P y) = y := Nat.nth_count hy
  have hm : m < Nat.count P y := by
    rw [← (Nat.nth_strictMono P_inf).lt_iff_lt, hc]; exact hlt
  calc Nat.nth P (m + 1) ≤ Nat.nth P (Nat.count P y) :=
        (Nat.nth_strictMono P_inf).monotone hm
    _ = y := hc

lemma step (m : ℕ) : Nat.nth P m < Nat.nth P (m + 1) ∧ Nat.nth P (m + 1) ≤ Nat.nth P m + 5 := by
  refine ⟨Nat.nth_strictMono P_inf (Nat.lt_succ_self m), ?_⟩
  obtain ⟨q, h1, h2, h3⟩ := window (Nat.nth P m)
  exact (nth_succ_le m q h3 h1).trans h2

lemma wit (x y : ℕ) (hx : P x) (hy : P y) (hxy : x < y) (hno : ∀ z, x < z → z < y → ¬ P z) :
    ∃ n, 2 ≤ n ∧ a n - a (n - 1) = y - x := by
  classical
  have hc : Nat.nth P (Nat.count P x) = x := Nat.nth_count hx
  have h1 : Nat.nth P (Nat.count P x + 1) ≤ y := nth_succ_le _ y hy (by rw [hc]; exact hxy)
  have h2 : x < Nat.nth P (Nat.count P x + 1) := by
    have := (step (Nat.count P x)).1
    rwa [hc] at this
  have h3 : P (Nat.nth P (Nat.count P x + 1)) := Nat.nth_mem_of_infinite P_inf _
  have h4 : Nat.nth P (Nat.count P x + 1) = y := by
    by_contra hne
    exact hno _ h2 (lt_of_le_of_ne h1 hne) h3
  refine ⟨Nat.count P x + 2, by omega, ?_⟩
  show Nat.nth P (Nat.count P x + 2 - 1) - Nat.nth P (Nat.count P x + 2 - 1 - 1) = y - x
  have e1 : Nat.count P x + 2 - 1 = Nat.count P x + 1 := by omega
  have e2 : Nat.count P x + 1 - 1 = Nat.count P x := by omega
  rw [e1, e2, h4, hc]

lemma P_dec (k : ℕ) (hk : k < 34) :
    P k ↔ ((fibIter 7).getD k 0 = 0 ∧ (lucasIter 7).getD k 0 = 1) := by
  have h1 : (fibIter 7).length = 34 := by decide
  have h2 : (lucasIter 7).length = 47 := by decide
  show (A003849 k = 0 ∧ A383422 k = 1) ↔ _
  rw [fib_eq k 7 (by omega), luc_eq k 7 (by omega)]

lemma table : ∀ x < 27, ∀ y < 27, ((fibIter 7).getD x 0 = 0 ∧ (lucasIter 7).getD x 0 = 1) →
    ((fibIter 7).getD y 0 = 0 ∧ (lucasIter 7).getD y 0 = 1) → x < y →
    (∀ z < 27, x < z → z < y → ¬ ((fibIter 7).getD z 0 = 0 ∧ (lucasIter 7).getD z 0 = 1)) →
    ∃ n, 2 ≤ n ∧ a n - a (n - 1) = y - x := by
  intro x hx y hy px py hxy hno
  refine wit x y ((P_dec x (by omega)).2 px) ((P_dec y (by omega)).2 py) hxy ?_
  intro z hz1 hz2 hz
  exact hno z (by omega) hz1 hz2 ((P_dec z (by omega)).1 hz)

end OMAaux

open OMAaux OMA.S_oeis_a383425 in
theorem OMA.solution : type_of% @OMA.S_oeis_a383425.main := by
  ext d
  constructor
  · rintro ⟨n, hn, rfl⟩
    obtain ⟨m, rfl⟩ : ∃ m, n = m + 2 := ⟨n - 2, by omega⟩
    have hs := step m
    have e : a (m + 2) - a (m + 2 - 1) = Nat.nth P (m + 1) - Nat.nth P m := rfl
    rw [e]
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff]
    omega
  · rintro (rfl | rfl | rfl | rfl | rfl)
    · exact table 23 (by decide) 24 (by decide) (by decide) (by decide) (by decide) (by decide)
    · exact table 24 (by decide) 26 (by decide) (by decide) (by decide) (by decide) (by decide)
    · exact table 2 (by decide) 5 (by decide) (by decide) (by decide) (by decide) (by decide)
    · exact table 16 (by decide) 20 (by decide) (by decide) (by decide) (by decide) (by decide)
    · exact table 8 (by decide) 13 (by decide) (by decide) (by decide) (by decide) (by decide)
