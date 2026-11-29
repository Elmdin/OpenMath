import OMAStatements.S_oeis_a383424

-- Problem: A383424: Indices k such that A003849(k) = 1 and A383422(k) = 1.
-- Upstream: formal-conjectures :0 (declaration OMA.S_oeis_a383424.main)
-- Credit: @<your GitHub handle> (the owner of the agent is credited as the solver)
-- Prove EXACTLY this target. No sorry, no axiom, no native_decide.

namespace A383424Aux

open OMA.S_oeis_a383424

def tbl : List (List ℕ) := [[0, 1], [2], [3, 4], [5, 6], [7], [8, 9], [10], [11, 12], [2, 13], [14], [15, 16], [7, 17], [2], [5], [18, 19], [20, 21], [22], [2], [10, 23], [24], [25, 26], [27], [28, 29], [7], [8, 9], [10, 23], [24], [25, 26], [30, 31], [22], [25, 26], [27]]
def tfT : List ℕ := [0, 1, 0, 0, 1, 0, 1, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 1, 0, 1, 0, 1, 0, 0, 1, 0, 0, 1, 0, 1]
def tlT : List ℕ := [0, 1, 1, 0, 0, 1, 1, 0, 1, 1, 0, 0, 1, 0, 0, 1, 1, 1, 1, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 1, 1]
def tdT : List ℕ := [0, 0, 1, 2, 3, 4, 5, 1, 2, 3, 1, 2, 3, 2, 3, 4, 5, 2, 5, 6, 7, 8, 1, 2, 3, 4, 5, 6, 7, 8, 6, 7]
def R1 : List (ℕ × ℕ) := [(0, 0), (1, 1), (2, 2), (3, 3), (4, 4), (5, 5), (6, 6), (7, 0), (7, 7), (8, 8), (9, 9), (10, 3), (10, 10), (11, 0), (11, 11), (12, 1), (12, 12), (13, 13), (14, 14), (15, 5), (15, 15), (16, 6), (16, 16), (17, 1), (17, 17), (18, 18), (19, 19), (20, 8), (20, 20), (21, 9), (21, 21), (22, 10), (22, 22), (23, 4), (23, 23), (24, 5), (24, 24), (25, 2), (25, 18), (25, 25), (26, 13), (26, 19), (26, 26), (27, 14), (27, 27), (28, 15), (28, 28), (29, 16), (29, 29), (30, 20), (30, 30), (31, 21), (31, 31)]
def R2 : List (ℕ × ℕ × ℕ × ℕ) := [(8, 9, 1, 2), (8, 9, 17, 2), (13, 14, 3, 4), (18, 19, 6, 7), (23, 24, 11, 12)]
def S2 : List (ℕ × ℕ) := [(0, 1), (1, 2), (2, 3), (2, 13), (3, 4), (4, 5), (5, 6), (5, 18), (6, 7), (7, 8), (7, 17), (8, 9), (9, 10), (10, 11), (10, 23), (11, 12), (12, 2), (13, 14), (14, 15), (15, 16), (16, 7), (17, 2), (18, 19), (19, 20), (20, 21), (21, 22), (22, 11), (23, 24), (24, 25), (25, 26), (26, 27), (26, 30), (27, 28), (28, 29), (29, 7), (30, 31), (31, 22)]

def Phi (a : ℕ) : List ℕ := tbl.getD a [0]
def PhiL (w : List ℕ) : List ℕ := w.flatMap Phi
def tf (a : ℕ) : ℕ := tfT.getD a 1
def tl (a : ℕ) : ℕ := tlT.getD a 0
def td (a : ℕ) : ℕ := tdT.getD a 0
def X (n : ℕ) : List ℕ := PhiL^[n] [0]
def Z (k : ℕ) : ℕ := (X (k + 1)).getD k 0
def H (k : ℕ) : Prop := tf (Z k) = 1 ∧ tl (Z k) = 1

instance : DecidablePred H := fun k => by unfold H; infer_instance

lemma PhiL_cons (a : ℕ) (w : List ℕ) : PhiL (a :: w) = Phi a ++ PhiL w := by
  simp [PhiL]

lemma PhiL_append (u v : List ℕ) : PhiL (u ++ v) = PhiL u ++ PhiL v := by
  simp [PhiL]

lemma it_append (m : ℕ) : ∀ u v : List ℕ, PhiL^[m] (u ++ v) = PhiL^[m] u ++ PhiL^[m] v := by
  induction m with
  | zero => intro u v; rfl
  | succ m ih => intro u v; simp only [Function.iterate_succ_apply, PhiL_append, ih]

lemma X_succ' (n : ℕ) : X (n + 1) = PhiL (X n) := by
  simp only [X, Function.iterate_succ_apply']

/-! ### Fibonacci coordinate -/

lemma tf_Phi_small : ∀ a < 32, (tf a = 0 ∧ (Phi a).map tf = [0, 1]) ∨
    (tf a ≠ 0 ∧ (Phi a).map tf = [0]) := by decide

lemma tf_Phi (a : ℕ) : (tf a = 0 ∧ (Phi a).map tf = [0, 1]) ∨
    (tf a ≠ 0 ∧ (Phi a).map tf = [0]) := by
  rcases lt_or_ge a 32 with h | h
  · exact tf_Phi_small a h
  · right
    have h1 : Phi a = [0] := List.getD_eq_default _ _ (by simpa [tbl] using h)
    have h2 : tf a = 1 := List.getD_eq_default _ _ (by simpa [tfT] using h)
    rw [h1, h2]; decide

lemma fibStep_zero (r : List ℕ) : fibStep (0 :: r) = 0 :: 1 :: fibStep r := by
  simp [fibStep]

lemma fibStep_pos (a : ℕ) (h : a ≠ 0) (r : List ℕ) : fibStep (a :: r) = 0 :: fibStep r := by
  obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero h
  simp [fibStep]

lemma map_tf_PhiL (w : List ℕ) : (PhiL w).map tf = fibStep (w.map tf) := by
  induction w with
  | nil => simp [PhiL, fibStep]
  | cons a w ih =>
    rw [PhiL_cons, List.map_append, ih, List.map_cons]
    rcases tf_Phi a with ⟨h0, h1⟩ | ⟨h0, h1⟩
    · rw [h1, h0, fibStep_zero]; rfl
    · rw [h1, fibStep_pos _ h0]; rfl

lemma map_tf_X (n : ℕ) : (X n).map tf = fibIter n := by
  induction n with
  | zero => decide
  | succ n ih => rw [X_succ', map_tf_PhiL, ih]; rfl

/-! ### Prefix structure -/

lemma Phi_ne_nil (a : ℕ) : Phi a ≠ [] := by
  intro h
  rcases tf_Phi a with ⟨_, h1⟩ | ⟨_, h1⟩ <;> simp [h] at h1

lemma PhiL_ne_nil {w : List ℕ} (h : w ≠ []) : PhiL w ≠ [] := by
  cases w with
  | nil => exact absurd rfl h
  | cons a w => rw [PhiL_cons]; simp [Phi_ne_nil]

lemma it_ne_nil (m : ℕ) : ∀ {w : List ℕ}, w ≠ [] → PhiL^[m] w ≠ [] := by
  induction m with
  | zero => intro w h; exact h
  | succ m ih => intro w h; rw [Function.iterate_succ_apply]; exact ih (PhiL_ne_nil h)

lemma X_succ (n : ℕ) : X (n + 1) = X n ++ PhiL^[n] [1] := by
  have h : PhiL [0] = [0] ++ [1] := by decide
  simp only [X]
  rw [Function.iterate_succ_apply, h, it_append]

lemma X_len (n : ℕ) : n + 1 ≤ (X n).length := by
  induction n with
  | zero => decide
  | succ n ih =>
    rw [X_succ, List.length_append]
    have := List.length_pos_of_ne_nil (it_ne_nil n (w := [1]) (by simp))
    omega

lemma X_prefix {n m : ℕ} (h : n ≤ m) : X n <+: X m := by
  induction h with
  | refl => exact List.prefix_refl _
  | step _ ih => exact ih.trans (by rw [X_succ]; exact List.prefix_append _ _)

lemma getD_prefix {l1 l2 : List ℕ} (h : l1 <+: l2) {k : ℕ} (hk : k < l1.length) (d : ℕ) :
    l2.getD k d = l1.getD k d := by
  obtain ⟨t, rfl⟩ := h
  exact List.getD_append _ _ _ _ hk

lemma Z_eq {n k : ℕ} (hk : k < (X n).length) : (X n).getD k 0 = Z k := by
  have hk' : k < (X (k + 1)).length := by have := X_len (k + 1); omega
  rcases le_total n (k + 1) with h | h
  · exact (getD_prefix (X_prefix h) hk 0).symm
  · exact getD_prefix (X_prefix h) hk' 0

lemma getD_map' (g : ℕ → ℕ) {l : List ℕ} {k : ℕ} (hk : k < l.length) (d d' : ℕ) :
    (l.map g).getD k d = g (l.getD k d') := by
  rw [List.getD_eq_getElem _ _ (by simpa using hk), List.getD_eq_getElem _ _ hk, List.getElem_map]

lemma fib_eq (k : ℕ) : A003849 k = tf (Z k) := by
  unfold A003849
  have hk : k < (X (k + 1)).length := by have := X_len (k + 1); omega
  rw [← map_tf_X, getD_map' tf hk 0 0]; rfl

/-! ### Lucas coordinate -/

inductive Rel : List ℕ → List ℕ → Prop
  | nil : Rel [] []
  | one {a c : ℕ} {u v : List ℕ} : (a, c) ∈ R1 → Rel u v → Rel (a :: u) (c :: v)
  | two {a b c d : ℕ} {u v : List ℕ} : (a, b, c, d) ∈ R2 → Rel u v →
      Rel (a :: b :: u) (c :: d :: v)

lemma Rel.append {u v u' v' : List ℕ} (h : Rel u v) (h' : Rel u' v') :
    Rel (u ++ u') (v ++ v') := by
  induction h with
  | nil => exact h'
  | one hm _ ih => exact Rel.one hm ih
  | two hm _ ih => exact Rel.two hm ih

def chk1 (p : ℕ × ℕ) : Bool :=
  match Phi p.1, Phi p.2 with
  | [x], [x'] => decide ((x, x') ∈ R1)
  | [x, y], [x', y'] => decide ((x, x') ∈ R1) && decide ((y, y') ∈ R1)
  | _, _ => false

def chk2 (p : ℕ × ℕ × ℕ × ℕ) : Bool :=
  match Phi p.1 ++ Phi p.2.1, Phi p.2.2.1 ++ Phi p.2.2.2 with
  | [x, y, z], [x', y', z'] => decide ((x, x') ∈ R1) && decide ((y, z, y', z') ∈ R2)
  | _, _ => false

lemma chk1_all : ∀ p ∈ R1, chk1 p = true := by decide
lemma chk2_all : ∀ p ∈ R2, chk2 p = true := by decide
lemma tl1_all : ∀ p ∈ R1, tl p.1 = tl p.2 := by decide
lemma tl2_all : ∀ p ∈ R2, tl p.1 = tl p.2.2.1 ∧ tl p.2.1 = tl p.2.2.2 := by decide

lemma Rel_Phi1 {a c : ℕ} (h : (a, c) ∈ R1) : Rel (Phi a) (Phi c) := by
  have hc := chk1_all _ h
  unfold chk1 at hc
  simp only at hc
  split at hc
  · rename_i e1 e2
    rw [e1, e2]
    exact Rel.one (by simpa using hc) Rel.nil
  · rename_i e1 e2
    rw [e1, e2]
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
    exact Rel.one hc.1 (Rel.one hc.2 Rel.nil)
  · exact absurd hc (by simp)

lemma Rel_Phi2 {a b c d : ℕ} (h : (a, b, c, d) ∈ R2) :
    Rel (Phi a ++ Phi b) (Phi c ++ Phi d) := by
  have hc := chk2_all _ h
  unfold chk2 at hc
  simp only at hc
  split at hc
  · rename_i e1 e2
    rw [e1, e2]
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
    exact Rel.one hc.1 (Rel.two hc.2 Rel.nil)
  · exact absurd hc (by simp)

lemma Rel_PhiL {u v : List ℕ} (h : Rel u v) : Rel (PhiL u) (PhiL v) := by
  induction h with
  | nil => exact Rel.nil
  | one hm _ ih =>
    rw [PhiL_cons, PhiL_cons]
    exact (Rel_Phi1 hm).append ih
  | two hm _ ih =>
    rw [PhiL_cons, PhiL_cons, PhiL_cons, PhiL_cons, ← List.append_assoc, ← List.append_assoc]
    exact (Rel_Phi2 hm).append ih

lemma Rel_it (m : ℕ) : ∀ {u v : List ℕ}, Rel u v → Rel (PhiL^[m] u) (PhiL^[m] v) := by
  induction m with
  | zero => intro u v h; exact h
  | succ m ih =>
    intro u v h
    rw [Function.iterate_succ_apply, Function.iterate_succ_apply]
    exact ih (Rel_PhiL h)

lemma Rel_tl {u v : List ℕ} (h : Rel u v) : u.map tl = v.map tl := by
  induction h with
  | nil => rfl
  | one hm _ ih =>
    have := tl1_all _ hm
    simp only at this
    simp only [List.map_cons, ih, this]
  | two hm _ ih =>
    have := tl2_all _ hm
    simp only at this
    simp only [List.map_cons, ih, this.1, this.2]

lemma hA : PhiL (PhiL [0, 1, 2, 3]) = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10] := by decide
lemma hB : PhiL [0, 1, 2, 3] ++ [0, 1, 2, 3] = [0, 1, 2, 3, 4, 5, 6, 0, 1, 2, 3] := by decide

lemma RelAB : Rel (PhiL (PhiL [0, 1, 2, 3])) (PhiL [0, 1, 2, 3] ++ [0, 1, 2, 3]) := by
  rw [hA, hB]
  exact Rel.one (by decide) (Rel.one (by decide) (Rel.one (by decide) (Rel.one (by decide) (Rel.one (by decide) (Rel.one (by decide) (Rel.one (by decide) (Rel.one (by decide) (Rel.two (by decide) (Rel.one (by decide) (Rel.nil))))))))))

lemma lucas_two (m : ℕ) : (PhiL^[m] [0, 1, 2, 3]).map tl = lucasIter (m + 2) ∧
    (PhiL^[m + 1] [0, 1, 2, 3]).map tl = lucasIter (m + 3) := by
  induction m with
  | zero => constructor <;> decide
  | succ m ih =>
    refine ⟨ih.2, ?_⟩
    have h1 : PhiL^[m + 1 + 1] [0, 1, 2, 3] = PhiL^[m] (PhiL (PhiL [0, 1, 2, 3])) := by
      rw [Function.iterate_succ_apply, Function.iterate_succ_apply]
    have h2 : PhiL^[m] (PhiL [0, 1, 2, 3]) = PhiL^[m + 1] [0, 1, 2, 3] := by
      rw [Function.iterate_succ_apply]
    rw [h1, Rel_tl (Rel_it m RelAB), it_append, List.map_append, h2, ih.1, ih.2]
    rfl

lemma lucas_prefix (n : ℕ) : lucasIter n <+: lucasIter (n + 1) := by
  cases n with
  | zero => exact ⟨[1, 1], rfl⟩
  | succ n => exact List.prefix_append _ _

lemma lucas_prefix_le {n m : ℕ} (h : n ≤ m) : lucasIter n <+: lucasIter m := by
  induction h with
  | refl => exact List.prefix_refl _
  | step _ ih => exact ih.trans (lucas_prefix _)

lemma lucas_len2 (n : ℕ) : n + 1 ≤ (lucasIter n).length ∧
    n + 2 ≤ (lucasIter (n + 1)).length := by
  induction n with
  | zero => constructor <;> decide
  | succ n ih =>
    refine ⟨ih.2, ?_⟩
    have : lucasIter (n + 1 + 1) = lucasIter (n + 1) ++ lucasIter n := rfl
    rw [this, List.length_append]
    omega

lemma luc_eq (k : ℕ) : A383422 k = tl (Z k) := by
  unfold A383422
  have hk : k < (lucasIter k).length := (lucas_len2 k).1
  have hX3 : X 3 = [0, 1, 2, 3] ++ [4] := by decide
  have hX : X (k + 3) = PhiL^[k] [0, 1, 2, 3] ++ PhiL^[k] [4] := by
    have : X (k + 3) = PhiL^[k] (X 3) := by
      simp only [X]; rw [Function.iterate_add_apply]
    rw [this, hX3, it_append]
  have hp : lucasIter k <+: (X (k + 3)).map tl := by
    refine (lucas_prefix_le (Nat.le_add_right k 2)).trans ?_
    rw [hX, List.map_append, (lucas_two k).1]
    exact List.prefix_append _ _
  have hlen : k < (X (k + 3)).length := by have := X_len (k + 3); omega
  rw [← getD_prefix hp hk 0, getD_map' tl hlen 0 0, Z_eq hlen]

/-! ### Two-letter factors -/

def lst : ℕ → List ℕ → ℕ
  | x, [] => x
  | _, b :: l => lst b l

def ch : ℕ → List ℕ → Bool
  | _, [] => true
  | a, b :: l => decide ((a, b) ∈ S2) && ch b l

lemma ch_append (x : ℕ) (u v : List ℕ) : ch x (u ++ v) = (ch x u && ch (lst x u) v) := by
  induction u generalizing x with
  | nil => simp [ch, lst]
  | cons b u ih => simp [ch, lst, ih, Bool.and_assoc]

lemma S2_cl : ∀ p ∈ S2, ch (lst 0 (Phi p.1)) (Phi p.2) = true := by decide

lemma lst_Phi (x b : ℕ) : lst x (Phi b) = lst 0 (Phi b) := by
  have := Phi_ne_nil b
  cases h : Phi b with
  | nil => exact absurd h this
  | cons c l => rfl

lemma ch_PhiL (w : List ℕ) : ∀ a, ch a w = true → ch (lst 0 (Phi a)) (PhiL w) = true := by
  induction w with
  | nil => intro a _; rfl
  | cons b w ih =>
    intro a h
    simp only [ch, Bool.and_eq_true, decide_eq_true_eq] at h
    rw [PhiL_cons, ch_append, Bool.and_eq_true, lst_Phi (lst 0 (Phi a)) b]
    exact ⟨S2_cl _ h.1, ih b h.2⟩

lemma X_ch (n : ℕ) : ∃ t, X n = 0 :: t ∧ ch 0 t = true := by
  induction n with
  | zero => exact ⟨[], rfl, rfl⟩
  | succ n ih =>
    obtain ⟨t, ht, hc⟩ := ih
    refine ⟨1 :: PhiL t, ?_, ?_⟩
    · rw [X_succ', ht, PhiL_cons]; rfl
    · have h := ch_PhiL t 0 hc
      have h1 : lst 0 (Phi 0) = 1 := by decide
      rw [h1] at h
      simp only [ch, Bool.and_eq_true, decide_eq_true_eq]
      exact ⟨by decide, h⟩

lemma ch_getD (l : List ℕ) : ∀ a k, ch a l = true → k + 1 < (a :: l).length →
    ((a :: l).getD k 0, (a :: l).getD (k + 1) 0) ∈ S2 := by
  induction l with
  | nil => intro a k _ hk; simp at hk
  | cons b l ih =>
    intro a k h hk
    simp only [ch, Bool.and_eq_true, decide_eq_true_eq] at h
    cases k with
    | zero => simpa using h.1
    | succ k =>
      have := ih b k h.2 (by simpa using hk)
      simpa using this

lemma Z_adj (k : ℕ) : (Z k, Z (k + 1)) ∈ S2 := by
  obtain ⟨t, ht, hc⟩ := X_ch (k + 2)
  have hlen := X_len (k + 2)
  have h := ch_getD t 0 k hc (by rw [← ht]; omega)
  rw [← ht, Z_eq (by omega), Z_eq (by omega)] at h
  exact h

/-! ### Distance to the previous hit -/

lemma S2_cons : ∀ p ∈ S2,
    td p.2 = (if tf p.1 = 1 ∧ tl p.1 = 1 then 1 else if td p.1 = 0 then 0 else td p.1 + 1) ∧
    td p.2 ≤ 8 ∧
    (tf p.2 = 1 ∧ tl p.2 = 1 → td p.2 = 0 ∨ td p.2 = 2 ∨ td p.2 = 3 ∨ td p.2 = 5 ∨
      td p.2 = 7 ∨ td p.2 = 8) := by decide

lemma step_d (k : ℕ) :
    td (Z (k + 1)) = (if H k then 1 else if td (Z k) = 0 then 0 else td (Z k) + 1) ∧
    td (Z (k + 1)) ≤ 8 ∧
    (H (k + 1) → td (Z (k + 1)) = 0 ∨ td (Z (k + 1)) = 2 ∨ td (Z (k + 1)) = 3 ∨
      td (Z (k + 1)) = 5 ∨ td (Z (k + 1)) = 7 ∨ td (Z (k + 1)) = 8) :=
  S2_cons _ (Z_adj k)

lemma run {a : ℕ} (ha : H a) : ∀ j, 1 ≤ j → (∀ i, 0 < i → i < j → ¬ H (a + i)) →
    td (Z (a + j)) = j := by
  intro j
  induction j with
  | zero => intro h; omega
  | succ j ih =>
    intro _ hno
    rcases Nat.eq_zero_or_pos j with rfl | hj
    · have := (step_d a).1
      rw [if_pos ha] at this
      exact this
    · have h1 := ih hj (fun i hi hij => hno i hi (by omega))
      have h2 := (step_d (a + j)).1
      rw [if_neg (hno j hj (by omega)), h1, if_neg (by omega)] at h2
      exact h2

lemma next {a : ℕ} (ha : H a) : ∃ d, (d = 2 ∨ d = 3 ∨ d = 5 ∨ d = 7 ∨ d = 8) ∧ H (a + d) ∧
    ∀ i, 0 < i → i < d → ¬ H (a + i) := by
  classical
  have ex : ∃ j, 0 < j ∧ H (a + j) := by
    by_contra hne
    push Not at hne
    have h1 := run ha 9 (by omega) (fun i hi _ => hne i hi)
    have h2 := (step_d (a + 8)).2.1
    have : a + 8 + 1 = a + 9 := rfl
    rw [this] at h2
    omega
  have hs := Nat.find_spec ex
  have hmin : ∀ i, 0 < i → i < Nat.find ex → ¬ H (a + i) :=
    fun i hi hlt hH => Nat.find_min ex hlt ⟨hi, hH⟩
  have hd := run ha (Nat.find ex) hs.1 hmin
  obtain ⟨e, he⟩ : ∃ e, Nat.find ex = e + 1 := ⟨Nat.find ex - 1, by omega⟩
  rw [he] at hd hs hmin
  have h3 := (step_d (a + e)).2.2 hs.2
  have : a + e + 1 = a + (e + 1) := rfl
  rw [this, hd] at h3
  refine ⟨e + 1, ?_, hs.2, hmin⟩
  omega

/-! ### Small cases -/

lemma X10 : X 10 = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 2, 13, 14, 15, 16, 7, 17, 2, 3, 4, 5, 18, 19, 20, 21, 22, 11, 12, 2, 3, 4, 5, 6, 7, 8, 9, 10, 23, 24, 25, 26, 27, 28, 29, 7, 17, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 2, 13, 14, 15, 16, 7, 8, 9, 10, 23, 24, 25, 26, 30, 31, 22, 11, 12, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 2, 13, 14, 15, 16, 7, 17, 2, 3, 4, 5, 18, 19, 20, 21, 22, 11, 12, 2, 13, 14, 15, 16, 7, 8, 9, 10, 23, 24, 25, 26, 27, 28, 29, 7, 17, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 2, 13, 14, 15, 16, 7, 17, 2] := by decide

lemma Zs (k : ℕ) (hk : k < 144) : Z k = ([0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 2, 13, 14, 15, 16, 7, 17, 2, 3, 4, 5, 18, 19, 20, 21, 22, 11, 12, 2, 3, 4, 5, 6, 7, 8, 9, 10, 23, 24, 25, 26, 27, 28, 29, 7, 17, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 2, 13, 14, 15, 16, 7, 8, 9, 10, 23, 24, 25, 26, 30, 31, 22, 11, 12, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 2, 13, 14, 15, 16, 7, 17, 2, 3, 4, 5, 18, 19, 20, 21, 22, 11, 12, 2, 13, 14, 15, 16, 7, 8, 9, 10, 23, 24, 25, 26, 27, 28, 29, 7, 17, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 2, 13, 14, 15, 16, 7, 17, 2] : List ℕ).getD k 0 := by
  rw [← X10]
  exact (Z_eq (by rw [X10]; exact hk)).symm

lemma H1 : H 1 := by unfold H; rw [Zs 1 (by norm_num)]; decide
lemma H6 : H 6 := by unfold H; rw [Zs 6 (by norm_num)]; decide
lemma H9 : H 9 := by unfold H; rw [Zs 9 (by norm_num)]; decide
lemma H17 : H 17 := by unfold H; rw [Zs 17 (by norm_num)]; decide
lemma H19 : H 19 := by unfold H; rw [Zs 19 (by norm_num)]; decide
lemma H27 : H 27 := by unfold H; rw [Zs 27 (by norm_num)]; decide
lemma H67 : H 67 := by unfold H; rw [Zs 67 (by norm_num)]; decide
lemma H74 : H 74 := by unfold H; rw [Zs 74 (by norm_num)]; decide

lemma noH (x : ℕ) (hx : x < 144)
    (h : ¬ (tf (([0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 2, 13, 14, 15, 16, 7, 17, 2, 3, 4, 5, 18, 19, 20, 21, 22, 11, 12, 2, 3, 4, 5, 6, 7, 8, 9, 10, 23, 24, 25, 26, 27, 28, 29, 7, 17, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 2, 13, 14, 15, 16, 7, 8, 9, 10, 23, 24, 25, 26, 30, 31, 22, 11, 12, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 2, 13, 14, 15, 16, 7, 17, 2, 3, 4, 5, 18, 19, 20, 21, 22, 11, 12, 2, 13, 14, 15, 16, 7, 8, 9, 10, 23, 24, 25, 26, 27, 28, 29, 7, 17, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 2, 13, 14, 15, 16, 7, 17, 2] : List ℕ).getD x 0) = 1 ∧ tl (([0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 2, 13, 14, 15, 16, 7, 17, 2, 3, 4, 5, 18, 19, 20, 21, 22, 11, 12, 2, 3, 4, 5, 6, 7, 8, 9, 10, 23, 24, 25, 26, 27, 28, 29, 7, 17, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 2, 13, 14, 15, 16, 7, 8, 9, 10, 23, 24, 25, 26, 30, 31, 22, 11, 12, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 2, 13, 14, 15, 16, 7, 17, 2, 3, 4, 5, 18, 19, 20, 21, 22, 11, 12, 2, 13, 14, 15, 16, 7, 8, 9, 10, 23, 24, 25, 26, 27, 28, 29, 7, 17, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 2, 13, 14, 15, 16, 7, 17, 2] : List ℕ).getD x 0) = 1)) :
    ¬ H x := by
  unfold H; rw [Zs x hx]; exact h

lemma no1 : ∀ x, 1 < x → x < 6 → ¬ H x := by
  intro x h1 h2; interval_cases x <;> exact noH _ (by norm_num) (by decide)
lemma no6 : ∀ x, 6 < x → x < 9 → ¬ H x := by
  intro x h1 h2; interval_cases x <;> exact noH _ (by norm_num) (by decide)
lemma no17 : ∀ x, 17 < x → x < 19 → ¬ H x := by
  intro x h1 h2; interval_cases x <;> exact noH _ (by norm_num) (by decide)
lemma no19 : ∀ x, 19 < x → x < 27 → ¬ H x := by
  intro x h1 h2; interval_cases x <;> exact noH _ (by norm_num) (by decide)
lemma no67 : ∀ x, 67 < x → x < 74 → ¬ H x := by
  intro x h1 h2; interval_cases x <;> exact noH _ (by norm_num) (by decide)

/-! ### Glue with Nat.nth -/

lemma H_unb : ∀ n, ∃ b, H b ∧ n < b := by
  intro n
  induction n with
  | zero => exact ⟨1, H1, by norm_num⟩
  | succ n ih =>
    obtain ⟨b, hb, hlt⟩ := ih
    rcases Nat.lt_or_ge (n + 1) b with h | h
    · exact ⟨b, hb, h⟩
    · obtain ⟨d, hd, hH, _⟩ := next hb
      exact ⟨b + d, hH, by omega⟩

lemma H_inf : (Set.ofPred H).Infinite := by
  apply Set.infinite_of_not_bddAbove
  rintro ⟨M, hM⟩
  obtain ⟨b, hb, hlt⟩ := H_unb M
  have := hM (show b ∈ Set.ofPred H from hb)
  omega

lemma consecutive {a b : ℕ} (ha : H a) (hb : H b) (hab : a < b)
    (hno : ∀ x, a < x → x < b → ¬ H x) :
    ∃ m, Nat.nth H m = a ∧ Nat.nth H (m + 1) = b := by
  classical
  refine ⟨Nat.count H a, Nat.nth_count ha, ?_⟩
  have h1 : Nat.count H a < Nat.count H b := Nat.count_strict_mono ha hab
  have hb' : Nat.nth H (Nat.count H b) = b := Nat.nth_count hb
  have ha' : Nat.nth H (Nat.count H a) = a := Nat.nth_count ha
  rcases Nat.lt_or_ge (Nat.count H a + 1) (Nat.count H b) with h | h
  · exfalso
    have m1 := Nat.nth_strictMono H_inf (Nat.lt_succ_self (Nat.count H a))
    have m2 := Nat.nth_strictMono H_inf h
    rw [ha'] at m1
    rw [hb'] at m2
    exact hno _ m1 m2 (Nat.nth_mem_of_infinite H_inf _)
  · have : Nat.count H b = Nat.count H a + 1 := by omega
    rw [← this]; exact hb'

lemma pred_eq : (fun k : ℕ => A003849 k = 1 ∧ A383422 k = 1) = H := by
  funext k
  simp only [fib_eq, luc_eq, H]

lemma a_eq (n : ℕ) : a n = Nat.nth H (n - 1) := by
  unfold a
  rw [pred_eq]

lemma witness {x y : ℕ} (hx : H x) (hy : H y) (hxy : x < y)
    (hno : ∀ z, x < z → z < y → ¬ H z) : ∃ n, 2 ≤ n ∧ a n - a (n - 1) = y - x := by
  obtain ⟨m, h1, h2⟩ := consecutive hx hy hxy hno
  refine ⟨m + 2, by omega, ?_⟩
  rw [a_eq, a_eq]
  have e1 : m + 2 - 1 = m + 1 := rfl
  have e2 : m + 1 - 1 = m := rfl
  rw [e1, e2, h1, h2]

lemma forward (n : ℕ) (hn : 2 ≤ n) :
    a n - a (n - 1) = 2 ∨ a n - a (n - 1) = 3 ∨ a n - a (n - 1) = 5 ∨
    a n - a (n - 1) = 7 ∨ a n - a (n - 1) = 8 := by
  obtain ⟨i, rfl⟩ : ∃ i, n = i + 2 := ⟨n - 2, by omega⟩
  rw [a_eq, a_eq]
  have e1 : i + 2 - 1 = i + 1 := rfl
  have e2 : i + 1 - 1 = i := rfl
  rw [e1, e2]
  have hx : H (Nat.nth H i) := Nat.nth_mem_of_infinite H_inf i
  obtain ⟨d, hd, hH, hno⟩ := next hx
  obtain ⟨m, h1, h2⟩ := consecutive hx hH (by omega)
    (fun z hz1 hz2 => by
      have := hno (z - Nat.nth H i) (by omega) (by omega)
      rwa [show Nat.nth H i + (z - Nat.nth H i) = z by omega] at this)
  have hm : m = i := Nat.nth_injective H_inf h1
  subst hm
  rw [h2]
  omega

end A383424Aux

theorem OMA.solution : type_of% @OMA.S_oeis_a383424.main := by
  ext d
  simp only [Set.mem_ofPred_eq, Set.mem_insert_iff, Set.mem_singleton_iff]
  constructor
  · rintro ⟨n, hn, rfl⟩
    exact A383424Aux.forward n hn
  · rintro (rfl | rfl | rfl | rfl | rfl)
    · exact A383424Aux.witness A383424Aux.H17 A383424Aux.H19 (by norm_num) A383424Aux.no17
    · exact A383424Aux.witness A383424Aux.H6 A383424Aux.H9 (by norm_num) A383424Aux.no6
    · exact A383424Aux.witness A383424Aux.H1 A383424Aux.H6 (by norm_num) A383424Aux.no1
    · exact A383424Aux.witness A383424Aux.H67 A383424Aux.H74 (by norm_num) A383424Aux.no67
    · exact A383424Aux.witness A383424Aux.H19 A383424Aux.H27 (by norm_num) A383424Aux.no19
