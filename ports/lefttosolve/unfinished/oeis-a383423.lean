import OMAStatements.S_oeis_a383423

-- Problem: A383423: Indices k such that A003849(k) = 0 and A383422(k) = 0.
-- Upstream: formal-conjectures statements/oeis-a383423.lean:0 (declaration OMA.S_oeis_a383423.main)
-- Credit: @<your GitHub handle> (the owner of the agent is credited as the solver)
-- Prove EXACTLY this target. No sorry, no axiom, no native_decide.

namespace A383423

open OMA.S_oeis_a383423

/-- States of the Zeckendorf automaton of the joint word (Fibonacci letter, Lucas letter,
distance to the next good index). -/
abbrev Q := Fin 24

def mk (x : ℕ) : Q := ⟨x % 24, Nat.mod_lt x (by decide)⟩

def sigT : List (List ℕ) :=
  [[0, 1], [2], [3, 4], [5, 6], [7], [8, 9], [10], [11, 12], [13, 14], [15], [5, 6], [0, 1],
   [2], [16, 17], [18], [19, 20], [5, 6], [7], [8, 9], [21, 22], [23], [5, 6], [7], [8, 9]]

def tyT : List ℕ := [0, 1, 0, 0, 1, 0, 1, 0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 1, 0, 0, 1, 0, 1, 0]
def luT : List ℕ := [0, 1, 1, 0, 0, 1, 1, 0, 1, 1, 0, 0, 1, 1, 0, 0, 0, 0, 1, 1, 0, 0, 0, 1]
def gpT : List ℕ := [3, 2, 1, 4, 3, 2, 1, 3, 2, 1, 1, 4, 3, 2, 1, 3, 7, 6, 5, 4, 3, 5, 4, 3]

def sig (q : Q) : List Q := (sigT.getD q.1 []).map mk
def ty (q : Q) : ℕ := tyT.getD q.1 0
def lu (q : Q) : ℕ := luT.getD q.1 0
def gp (q : Q) : ℕ := gpT.getD q.1 0

def it : ℕ → List Q → List Q
  | 0, l => l
  | n + 1, l => it n (l.flatMap sig)

theorem it_append (n : ℕ) (a b : List Q) : it n (a ++ b) = it n a ++ it n b := by
  induction n generalizing a b with
  | zero => rfl
  | succ n ih => simp only [it, List.flatMap_append, ih]

theorem it_succ' (n : ℕ) (l : List Q) : it (n + 1) l = (it n l).flatMap sig := by
  induction n generalizing l with
  | zero => rfl
  | succ n ih =>
    show it (n + 1) (l.flatMap sig) = _
    rw [ih]; rfl

/-! ### Fibonacci side -/

theorem fibStep_append (a b : List ℕ) : fibStep (a ++ b) = fibStep a ++ fibStep b := by
  induction a with
  | nil => simp [fibStep]
  | cons x t ih =>
    cases x with
    | zero => simp [fibStep, ih]
    | succ y => simp [fibStep, ih]

theorem ty_sig : ∀ q : Q, (sig q).map ty = fibStep [ty q] := by decide

theorem map_ty_flatMap (l : List Q) : (l.flatMap sig).map ty = fibStep (l.map ty) := by
  induction l with
  | nil => rfl
  | cons q t ih =>
    have h : (q :: t).map ty = [ty q] ++ t.map ty := rfl
    rw [List.flatMap_cons, List.map_append, ty_sig, ih, h, fibStep_append]

def W (n : ℕ) : List Q := it n [0]

theorem ty_W (n : ℕ) : (W n).map ty = fibIter n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [W, it_succ', map_ty_flatMap]
    show fibStep ((W n).map ty) = _
    rw [ih]; rfl

/-! ### Lucas side -/

theorem cyc_step (m : ℕ) (l r l' r' pre suf : List Q)
    (hl : l.flatMap sig = pre ++ l' ++ suf) (hr : r.flatMap sig = pre ++ r' ++ suf)
    (h : (it m l').map lu = (it m r').map lu) :
    (it (m + 1) l).map lu = (it (m + 1) r).map lu := by
  show (it m (l.flatMap sig)).map lu = (it m (r.flatMap sig)).map lu
  rw [hl, hr]
  simp only [it_append, List.map_append, h]

theorem cyc (m : ℕ) :
    (it m [11, 12, 13, 14, 15]).map lu = (it m [0, 1, 2, 3, 4]).map lu ∧
    (it m [16, 17, 18, 19, 20]).map lu = (it m [3, 4, 5, 6, 7]).map lu ∧
    (it m [21, 22, 23]).map lu = (it m [10, 11, 12]).map lu ∧
    (it m [7, 8, 9]).map lu = (it m [0, 1, 2]).map lu := by
  induction m with
  | zero => decide
  | succ m ih =>
    obtain ⟨h1, h2, h3, h4⟩ := ih
    exact ⟨cyc_step m _ _ [16, 17, 18, 19, 20] [3, 4, 5, 6, 7] [0, 1, 2] []
              (by decide) (by decide) h2,
           cyc_step m _ _ [21, 22, 23] [10, 11, 12] [5, 6, 7, 8, 9] [] (by decide) (by decide) h3,
           cyc_step m _ _ [7, 8, 9] [0, 1, 2] [5, 6] [] (by decide) (by decide) h4,
           cyc_step m _ _ [11, 12, 13, 14, 15] [0, 1, 2, 3, 4] [] [] (by decide) (by decide) h1⟩

theorem d0 (m : ℕ) : (it m [7, 8, 9, 10]).map lu = (it m [0, 1, 2, 3]).map lu := by
  cases m with
  | zero => decide
  | succ m =>
    exact cyc_step m _ _ [11, 12, 13, 14, 15] [0, 1, 2, 3, 4] [] [5, 6]
      (by decide) (by decide) (cyc m).1

def A : List Q := [0, 1, 2, 3]

theorem luc (n : ℕ) :
    lucasIter (n + 2) = (it n A).map lu ∧ lucasIter (n + 3) = (it (n + 1) A).map lu := by
  induction n with
  | zero => decide
  | succ n ih =>
    refine ⟨ih.2, ?_⟩
    have h2 : it (n + 2) A = it n ([0, 1, 2, 3, 4, 5, 6] ++ [7, 8, 9, 10]) := by
      show it n ((A.flatMap sig).flatMap sig) = _
      have : (A.flatMap sig).flatMap sig = [0, 1, 2, 3, 4, 5, 6] ++ [7, 8, 9, 10] := by decide
      rw [this]
    have h1 : it (n + 1) A = it n [0, 1, 2, 3, 4, 5, 6] := by
      show it n (A.flatMap sig) = _
      have : A.flatMap sig = [0, 1, 2, 3, 4, 5, 6] := by decide
      rw [this]
    show lucasIter (n + 3) ++ lucasIter (n + 2) = _
    rw [ih.1, ih.2, h1, h2, it_append, List.map_append, d0]
    rfl

/-! ### The infinite word -/

theorem sig_ne_nil : ∀ q : Q, sig q ≠ [] := by decide

theorem it_ne_nil (n : ℕ) (l : List Q) (h : l ≠ []) : it n l ≠ [] := by
  induction n generalizing l with
  | zero => exact h
  | succ n ih =>
    apply ih
    cases l with
    | nil => exact absurd rfl h
    | cons q t =>
      have := sig_ne_nil q
      simp [List.flatMap_cons, this]

theorem W_succ (n : ℕ) : W (n + 1) = W n ++ it n [1] := by
  show it n (([0] : List Q).flatMap sig) = _
  have : ([0] : List Q).flatMap sig = [0] ++ [1] := by decide
  rw [this, it_append]; rfl

theorem W_len (n : ℕ) : n + 1 ≤ (W n).length := by
  induction n with
  | zero => decide
  | succ n ih =>
    rw [W_succ, List.length_append]
    have := List.length_pos_of_ne_nil (it_ne_nil n [1] (by decide))
    omega

theorem W_prefix {n m : ℕ} (h : n ≤ m) : W n <+: W m := by
  induction m, h using Nat.le_induction with
  | base => exact List.prefix_refl _
  | succ m _ ih =>
    rw [W_succ]
    exact ih.trans (List.prefix_append _ _)

def X (k : ℕ) : Q := (W k).getD k 0

theorem Xeq (m k : ℕ) (h : k < (W m).length) : (W m)[k]? = some (X k) := by
  have hk : k < (W k).length := W_len k
  have hX : (W k)[k]? = some (X k) := by
    simp [X, List.getD_eq_getElem?_getD, List.getElem?_eq_getElem hk]
  rcases le_total m k with hmk | hkm
  · obtain ⟨t, ht⟩ := W_prefix hmk
    rw [← hX, ← ht, List.getElem?_append_left h]
  · obtain ⟨t, ht⟩ := W_prefix hkm
    rw [← ht, List.getElem?_append_left hk]
    exact hX

theorem fib_eq (k : ℕ) : A003849 k = ty (X k) := by
  have h : k < (W (k + 1)).length := by have := W_len (k + 1); omega
  unfold A003849
  rw [← ty_W, List.getD_eq_getElem?_getD, List.getElem?_map, Xeq _ _ h]
  rfl

theorem luc_eq (k : ℕ) : A383422 k = lu (X k) := by
  match k with
  | 0 => decide
  | 1 => decide
  | j + 2 =>
    have h : j + 2 < (W (j + 2)).length := W_len (j + 2)
    have hA : it j A = W (j + 2) ++ it j [3] := by
      have h1 : W (j + 2) = it j [0, 1, 2] := by
        show it j ((([0] : List Q).flatMap sig).flatMap sig) = _
        have : (([0] : List Q).flatMap sig).flatMap sig = [0, 1, 2] := by decide
        rw [this]
      rw [h1, ← it_append]; rfl
    unfold A383422
    rw [(luc j).1, hA, List.getD_eq_getElem?_getD, List.getElem?_map,
      List.getElem?_append_left h, Xeq _ _ h]
    rfl

/-! ### Adjacent pairs -/

def SL : List (Q × Q) :=
  [(0, 1), (1, 2), (2, 3), (2, 16), (3, 4), (4, 5), (5, 6), (6, 0), (6, 7), (7, 8), (8, 9),
   (9, 10), (9, 16), (9, 21), (10, 0), (10, 11), (11, 12), (12, 13), (13, 14), (14, 15),
   (15, 5), (16, 17), (17, 18), (18, 19), (19, 20), (20, 8), (21, 22), (22, 23), (23, 13)]

def S (a b : Q) : Prop := (a, b) ∈ SL

instance : DecidableRel S := fun a b => inferInstanceAs (Decidable ((a, b) ∈ SL))

theorem sig_chain : ∀ q : Q, List.IsChain S (sig q) := by decide

set_option maxRecDepth 8000 in
theorem junction : ∀ p ∈ SL, S ((sig p.1).getLastD 0) ((sig p.2).headD 0) := by decide

theorem chain_flatMap (l : List Q) (h : List.IsChain S l) : List.IsChain S (l.flatMap sig) := by
  induction l with
  | nil => simp
  | cons a t ih =>
    cases t with
    | nil => simpa using sig_chain a
    | cons b t' =>
      rw [List.isChain_cons_cons] at h
      rw [List.flatMap_cons, List.isChain_append]
      refine ⟨sig_chain a, ih h.2, ?_⟩
      intro x hx y hy
      have hj := junction (a, b) h.1
      obtain ⟨u, v, huv⟩ := List.exists_cons_of_ne_nil (sig_ne_nil b)
      have hy' : y = (sig b).headD 0 := by
        rw [List.flatMap_cons, huv] at hy
        rw [huv]
        simpa using hy.symm
      have hx' : x = (sig a).getLastD 0 := by
        rw [List.getLastD_eq_getLast?]
        rw [Option.mem_def] at hx
        rw [hx]; rfl
      rw [hx', hy']
      exact hj

theorem chain_W (n : ℕ) : List.IsChain S (W n) := by
  induction n with
  | zero => simp [W, it]
  | succ n ih =>
    rw [W, it_succ']
    exact chain_flatMap _ ih

theorem adj (k : ℕ) : S (X k) (X (k + 1)) := by
  have hl := W_len (k + 1)
  have h := List.isChain_iff_getElem.1 (chain_W (k + 1)) k (by omega)
  have h1 : (W (k + 1))[k]'(by omega) = X k :=
    (List.getElem_eq_iff (by omega)).2 (Xeq _ _ (by omega))
  have h2 : (W (k + 1))[k + 1]'(by omega) = X (k + 1) :=
    (List.getElem_eq_iff (by omega)).2 (Xeq _ _ (by omega))
  rw [h1, h2] at h
  exact h

/-! ### The gap property -/

def good (q : Q) : Prop := ty q = 0 ∧ lu q = 0

instance : DecidablePred good := fun q => inferInstanceAs (Decidable (ty q = 0 ∧ lu q = 0))

set_option maxRecDepth 8000 in
theorem loc : ∀ p ∈ SL, (gp p.1 = 1 → good p.2) ∧
    (gp p.1 ≠ 1 → ¬ good p.2 ∧ gp p.2 + 1 = gp p.1) := by decide

theorem gp_pos : ∀ q : Q, 1 ≤ gp q := by decide

theorem gp_D : ∀ q : Q, good q →
    gp q = 1 ∨ gp q = 3 ∨ gp q = 4 ∨ gp q = 5 ∨ gp q = 7 := by decide

def P (k : ℕ) : Prop := A003849 k = 0 ∧ A383422 k = 0

theorem P_iff (k : ℕ) : P k ↔ good (X k) := by
  unfold P good
  rw [fib_eq, luc_eq]

theorem walk (d : ℕ) : ∀ k, gp (X k) = d → P (k + d) ∧ ∀ j, 0 < j → j < d → ¬ P (k + j) := by
  induction d with
  | zero =>
    intro k h
    have := gp_pos (X k)
    omega
  | succ d ih =>
    intro k h
    have hl := loc (X k, X (k + 1)) (adj k)
    by_cases h1 : gp (X k) = 1
    · have hd : d = 0 := by omega
      subst hd
      refine ⟨(P_iff _).2 (hl.1 h1), ?_⟩
      intro j hj1 hj2
      omega
    · obtain ⟨hng, hg⟩ := hl.2 h1
      have hg' : gp (X (k + 1)) = d := by
        have : gp (X k, X (k + 1)).2 + 1 = gp (X k, X (k + 1)).1 := hg
        simp only at this
        omega
      obtain ⟨hP, hno⟩ := ih (k + 1) hg'
      refine ⟨by rw [show k + (d + 1) = k + 1 + d by omega]; exact hP, ?_⟩
      intro j hj1 hj2
      by_cases hj : j = 1
      · subst hj
        rw [P_iff]; exact hng
      · have := hno (j - 1) (by omega) (by omega)
        rw [show k + 1 + (j - 1) = k + j by omega] at this
        exact this

theorem next (k : ℕ) (hk : P k) :
    ∃ d, (d = 1 ∨ d = 3 ∨ d = 4 ∨ d = 5 ∨ d = 7) ∧ P (k + d) ∧
      ∀ j, 0 < j → j < d → ¬ P (k + j) :=
  ⟨gp (X k), gp_D _ ((P_iff k).1 hk), walk _ k rfl⟩

theorem P_unbounded (n : ℕ) : ∃ c, P c ∧ n ≤ c := by
  induction n with
  | zero => exact ⟨0, by rw [P_iff]; decide, le_refl _⟩
  | succ n ih =>
    obtain ⟨c, hc, hn⟩ := ih
    obtain ⟨d, hd, hP, -⟩ := next c hc
    exact ⟨c + d, hP, by omega⟩

theorem P_inf : (Set.ofPred P).Infinite := by
  apply Set.infinite_of_not_bddAbove
  rintro ⟨b, hb⟩
  obtain ⟨c, hc, hbc⟩ := P_unbounded (b + 1)
  have := hb hc
  omega

theorem nth_succ (n k d : ℕ) (hkn : Nat.nth P n = k) (hd : 0 < d) (hP : P (k + d))
    (hno : ∀ j, 0 < j → j < d → ¬ P (k + j)) : Nat.nth P (n + 1) = k + d := by
  classical
  have hm : Nat.nth P (Nat.count P (k + d)) = k + d := Nat.nth_count hP
  have hlt : n < Nat.count P (k + d) := by
    rw [← Nat.nth_lt_nth P_inf, hm, hkn]; omega
  have hle : Nat.nth P (n + 1) ≤ k + d := by
    rw [← hm, Nat.nth_le_nth P_inf]; omega
  have hgt : k < Nat.nth P (n + 1) := by
    rw [← hkn, Nat.nth_lt_nth P_inf]; omega
  by_contra hne
  have hmem : P (Nat.nth P (n + 1)) := Nat.nth_mem_of_infinite P_inf _
  have := hno (Nat.nth P (n + 1) - k) (by omega) (by omega)
  rw [show k + (Nat.nth P (n + 1) - k) = Nat.nth P (n + 1) by omega] at this
  exact this hmem

theorem Xval (m k : ℕ) (q : Q) (h : (W m)[k]? = some q) : X k = q := by
  have hk : k < (W m).length := by
    by_contra hc
    rw [List.getElem?_eq_none (by omega)] at h
    exact absurd h (by simp)
  have := Xeq m k hk
  rw [h] at this
  exact (Option.some.inj this).symm

theorem witness (k d : ℕ) (q : Q) (h : (W 8)[k]? = some q) (hq : good q) (hg : gp q = d)
    (hd : 0 < d) : ∃ n, 2 ≤ n ∧ a n - a (n - 1) = d := by
  classical
  have hX := Xval 8 k q h
  have hP : P k := by rw [P_iff, hX]; exact hq
  obtain ⟨hPd, hno⟩ := walk d k (by rw [hX]; exact hg)
  have hn : Nat.nth P (Nat.count P k) = k := Nat.nth_count hP
  have hs := nth_succ _ k d hn hd hPd hno
  refine ⟨Nat.count P k + 2, by omega, ?_⟩
  show Nat.nth P (Nat.count P k + 2 - 1) - Nat.nth P (Nat.count P k + 2 - 1 - 1) = d
  rw [show Nat.count P k + 2 - 1 = Nat.count P k + 1 by omega,
    show Nat.count P k + 1 - 1 = Nat.count P k by omega, hs, hn]
  omega

theorem main_thm :
    {d : ℕ | ∃ n : ℕ, 2 ≤ n ∧ a n - a (n - 1) = d} = ({1, 3, 4, 5, 7} : Set ℕ) := by
  ext d
  simp only [Set.mem_ofPred_eq, Set.mem_insert_iff, Set.mem_singleton_iff]
  constructor
  · rintro ⟨n, hn, rfl⟩
    obtain ⟨i, rfl⟩ : ∃ i, n = i + 2 := ⟨n - 2, by omega⟩
    have hk : P (Nat.nth P i) := Nat.nth_mem_of_infinite P_inf _
    obtain ⟨d, hd, hP, hno⟩ := next _ hk
    have hs := nth_succ i _ d rfl (by omega) hP hno
    have hval : a (i + 2) - a (i + 2 - 1) = d := by
      show Nat.nth P (i + 2 - 1) - Nat.nth P (i + 2 - 1 - 1) = d
      rw [show i + 2 - 1 = i + 1 by omega, show i + 1 - 1 = i by omega, hs]
      omega
    rw [hval]
    exact hd
  · rintro (rfl | rfl | rfl | rfl | rfl)
    · exact witness 10 1 10 (by decide) (by decide) (by decide) (by decide)
    · exact witness 0 3 0 (by decide) (by decide) (by decide) (by decide)
    · exact witness 3 4 3 (by decide) (by decide) (by decide) (by decide)
    · exact witness 39 5 21 (by decide) (by decide) (by decide) (by decide)
    · exact witness 21 7 16 (by decide) (by decide) (by decide) (by decide)

end A383423

theorem OMA.solution : type_of% @OMA.S_oeis_a383423.main := A383423.main_thm
