import OMAStatements.S_oeis_a087659

-- Problem: A087659: a(n) = hypergeom([ -n, (n+4)/2, (n+5)/2], [3, 2], -4).
-- Upstream: formal-conjectures statements/oeis-a087659.lean:0 (declaration OMA.S_oeis_a087659.main)
-- Credit: @<your GitHub handle> (the owner of the agent is credited as the solver)
-- Prove EXACTLY this target. No sorry, no axiom, no native_decide.

lemma B_cancel (k x y : ℕ) (hk : 0 < k) (h : k * x = k * y) : x = y :=
  Nat.eq_of_mul_eq_mul_left hk h

lemma B_R (x y A B k p q : ℕ) (hk : 0 < k) (h : x * A = y * B) (hA : A = k * p)
    (hB : B = k * q) : x * p = y * q := by
  subst hA hB
  apply B_cancel k _ _ hk
  rw [Nat.mul_left_comm k x p, Nat.mul_left_comm k y q]
  exact h

lemma B_tri (x y z s : ℕ) (h : x + y + z = s) :
    (s.choose x * (y + z).choose y) * (x.factorial * y.factorial * z.factorial)
      = s.factorial := by
  have h1 := Nat.choose_mul_factorial_mul_factorial (n := s) (k := x) (by omega)
  have e1 : s - x = y + z := by omega
  rw [e1] at h1
  have h2 := Nat.choose_mul_factorial_mul_factorial (n := y + z) (k := y) (by omega)
  have e2 : y + z - y = z := by omega
  rw [e2] at h2
  grind

lemma B_alg (i m n c0 c1 c2 t1 t2 t3 t5 t6 : ℕ) (hn : n = i + m)
    (R1 : c1 * (m + 1) = (n + 1) * c0)
    (R2 : c2 * (i + 1) = (n + 1) * c0)
    (R3 : t3 * ((n + 2) * (n + 3)) = t1 * ((i + 1) * (i + 2)))
    (R4 : t2 * (i + 1) = t1 * (i + 2))
    (R5 : t5 * (i + 1) = t3 * i)
    (R6 : t6 * ((i + 1) * (i + 2)) = t3 * (i * (n + 3))) :
    2 * c0 * t3 + (i + 1) * (i + 1) * (i + 2) * (c0 * t1 + c1 * t1)
      = (i + 1) * (i + 1) * (i + 2) * (c0 * t2 + c1 * t3 + c2 * t5 + c2 * t6) := by
  have P25 : (c2 * (i + 1)) * (t5 * (i + 1)) = ((n + 1) * c0) * (t3 * i) := by rw [R2, R5]
  have P26 : (c2 * (i + 1)) * (t6 * ((i + 1) * (i + 2))) = ((n + 1) * c0) * (t3 * (i * (n + 3))) := by
    rw [R2, R6]
  have P13 : (c1 * (m + 1)) * (t3 * ((n + 2) * (n + 3))) = ((n + 1) * c0) * (t1 * ((i + 1) * (i + 2))) := by
    rw [R1, R3]
  have P11 : (c1 * (m + 1)) * t1 = ((n + 1) * c0) * t1 := by rw [R1]
  have P02 : c0 * (t2 * (i + 1)) = c0 * (t1 * (i + 2)) := by rw [R4]
  have P03 : c0 * (t3 * ((n + 2) * (n + 3))) = c0 * (t1 * ((i + 1) * (i + 2))) := by rw [R3]
  clear R1 R2 R3 R4 R5 R6
  apply B_cancel ((m + 1) * (i + 1) ^ 2 * (i + 2) * (n + 2) * (n + 3)) _ _
    (Nat.mul_pos (Nat.mul_pos (Nat.mul_pos (Nat.mul_pos (Nat.succ_pos _) (Nat.pow_pos (Nat.succ_pos _))) (Nat.succ_pos _)) (Nat.succ_pos _)) (Nat.succ_pos _))
  have hL : (m + 1) * (i + 1) ^ 2 * (i + 2) * (n + 2) * (n + 3) *
      (2 * c0 * t3 + (i + 1) * (i + 1) * (i + 2) * (c0 * t1 + c1 * t1))
      = 2 * (m + 1) * (i + 1) ^ 2 * (i + 2) * (c0 * (t1 * ((i + 1) * (i + 2))))
        + (m + 1) * (i + 1) ^ 4 * (i + 2) ^ 2 * (n + 2) * (n + 3) * (c0 * t1)
        + (i + 1) ^ 4 * (i + 2) ^ 2 * (n + 2) * (n + 3) * (((n + 1) * c0) * t1) := by
    rw [← P03, ← P11]
    grind
  have hR : (m + 1) * (i + 1) ^ 2 * (i + 2) * (n + 2) * (n + 3) *
      ((i + 1) * (i + 1) * (i + 2) * (c0 * t2 + c1 * t3 + c2 * t5 + c2 * t6))
      = (m + 1) * (i + 1) ^ 3 * (i + 2) ^ 2 * (n + 2) * (n + 3) * (c0 * (t1 * (i + 2)))
        + (i + 1) ^ 4 * (i + 2) ^ 2 * (((n + 1) * c0) * (t1 * ((i + 1) * (i + 2))))
        + (m + 1) * (i + 1) ^ 2 * (i + 2) ^ 2 * (n + 1) * i * (c0 * (t1 * ((i + 1) * (i + 2))))
        + (m + 1) * (i + 1) ^ 2 * (i + 2) * (n + 1) * i * (n + 3)
            * (c0 * (t1 * ((i + 1) * (i + 2)))) := by
    rw [← P03]
    have e5 : (m + 1) * (i + 1) ^ 2 * (i + 2) ^ 2 * (n + 1) * i * (c0 * (t3 * ((n + 2) * (n + 3))))
        = (m + 1) * (i + 1) ^ 2 * (i + 2) ^ 2 * (n + 2) * (n + 3) * (((n + 1) * c0) * (t3 * i)) := by
      grind
    have e6 : (m + 1) * (i + 1) ^ 2 * (i + 2) * (n + 1) * i * (n + 3)
            * (c0 * (t3 * ((n + 2) * (n + 3))))
        = (m + 1) * (i + 1) ^ 2 * (i + 2) * (n + 2) * (n + 3)
            * (((n + 1) * c0) * (t3 * (i * (n + 3)))) := by
      grind
    rw [e5, e6, ← P02, ← P13, ← P25, ← P26]
    grind
  rw [hL, hR]
  subst hn
  grind

lemma B_core (i j m n : ℕ) (hi : i = j + 1) (hn : n = i + m) :
    (i + 1) * (i + 1) * (i + 2) ∣
      2 * n.choose i * ((n + 2 * i + 3).choose i * (i + (n + 3)).choose i) := by
  have hs1 := B_tri i (i + 2) (n + 1) (n + 2 * i + 3) (by omega)
  have hs2 := B_tri (i + 1) (i + 1) (n + 1) (n + 2 * i + 3) (by omega)
  have hs3 := B_tri i i (n + 3) (n + 2 * i + 3) (by omega)
  have hs5 := B_tri j (i + 1) (n + 3) (n + 2 * i + 3) (by omega)
  have hs6 := B_tri j (i + 2) (n + 2) (n + 2 * i + 3) (by omega)
  have hc0 := Nat.choose_mul_factorial_mul_factorial (n := n) (k := i) (by omega)
  have hc1 := Nat.choose_mul_factorial_mul_factorial (n := n + 1) (k := i) (by omega)
  have hc2 := Nat.choose_mul_factorial_mul_factorial (n := n + 1) (k := i + 1) (by omega)
  have e0 : n - i = m := by omega
  have e1 : n + 1 - i = m + 1 := by omega
  have e2 : n + 1 - (i + 1) = m := by omega
  rw [e0] at hc0
  rw [e1] at hc1
  rw [e2] at hc2
  have fi : i.factorial = i * j.factorial := by rw [hi]; exact Nat.factorial_succ j
  have fi1 : (i + 1).factorial = (i + 1) * i.factorial := Nat.factorial_succ i
  have fi2 : (i + 2).factorial = (i + 2) * (i + 1).factorial := Nat.factorial_succ (i + 1)
  have fm1 : (m + 1).factorial = (m + 1) * m.factorial := Nat.factorial_succ m
  have fn1 : (n + 1).factorial = (n + 1) * n.factorial := Nat.factorial_succ n
  have fn2 : (n + 2).factorial = (n + 2) * (n + 1).factorial := Nat.factorial_succ (n + 1)
  have fn3 : (n + 3).factorial = (n + 3) * (n + 2).factorial := Nat.factorial_succ (n + 2)
  have pj := Nat.factorial_pos j
  have pi := Nat.factorial_pos i
  have pi1 := Nat.factorial_pos (i + 1)
  have pm := Nat.factorial_pos m
  have pn1 := Nat.factorial_pos (n + 1)
  have pn2 := Nat.factorial_pos (n + 2)
  have pn3 := Nat.factorial_pos (n + 3)
  generalize (n + 2 * i + 3).factorial = S at *
  generalize n.choose i = c0 at *
  generalize (n + 1).choose i = c1 at *
  generalize (n + 1).choose (i + 1) = c2 at *
  generalize (n + 2 * i + 3).choose i * (i + 2 + (n + 1)).choose (i + 2) = t1 at *
  generalize (n + 2 * i + 3).choose (i + 1) * (i + 1 + (n + 1)).choose (i + 1) = t2 at *
  generalize (n + 2 * i + 3).choose i * (i + (n + 3)).choose i = t3 at *
  generalize (n + 2 * i + 3).choose j * (i + 1 + (n + 3)).choose (i + 1) = t5 at *
  generalize (n + 2 * i + 3).choose j * (i + 2 + (n + 2)).choose (i + 2) = t6 at *
  generalize (n + 3).factorial = N3 at *
  generalize (n + 2).factorial = N2 at *
  generalize (n + 1).factorial = N1 at *
  generalize n.factorial = N0 at *
  generalize (m + 1).factorial = M1 at *
  generalize m.factorial = M0 at *
  generalize (i + 2).factorial = I2 at *
  generalize (i + 1).factorial = I1 at *
  generalize i.factorial = I0 at *
  generalize j.factorial = J0 at *
  have hs31 := hs3.trans hs1.symm
  have hs21 := hs2.trans hs1.symm
  have hs53 := hs5.trans hs3.symm
  have hs63 := hs6.trans hs3.symm
  clear hs1 hs2 hs3 hs5 hs6
  have R1 : c1 * (m + 1) = c0 * (n + 1) :=
    B_R c1 c0 (I0 * M1) (I0 * M0 * (n + 1)) (I0 * M0) (m + 1) (n + 1) (Nat.mul_pos pi pm)
      (by rw [← Nat.mul_assoc, hc1, fn1, ← hc0]; grind) (by rw [fm1]; grind) rfl
  have R2 : c2 * (i + 1) = c0 * (n + 1) :=
    B_R c2 c0 (I1 * M0) (I0 * M0 * (n + 1)) (I0 * M0) (i + 1) (n + 1) (Nat.mul_pos pi pm)
      (by rw [← Nat.mul_assoc, hc2, fn1, ← hc0]; grind) (by rw [fi1]; grind) rfl
  have R3 : t3 * ((n + 2) * (n + 3)) = t1 * ((i + 1) * (i + 2)) :=
    B_R t3 t1 _ _ (I0 * I0 * N1) _ _ (Nat.mul_pos (Nat.mul_pos pi pi) pn1) hs31
      (by rw [fn3, fn2]; grind) (by rw [fi2, fi1]; grind)
  have R4 : t2 * (i + 1) = t1 * (i + 2) :=
    B_R t2 t1 _ _ (I0 * I1 * N1) _ _ (Nat.mul_pos (Nat.mul_pos pi pi1) pn1) hs21
      (by rw [fi1]; grind) (by rw [fi2]; grind)
  have R5 : t5 * (i + 1) = t3 * i :=
    B_R t5 t3 _ _ (J0 * I0 * N3) _ _ (Nat.mul_pos (Nat.mul_pos pj pi) pn3) hs53
      (by rw [fi1]; grind) (by rw [fi]; grind)
  have R6 : t6 * ((i + 1) * (i + 2)) = t3 * (i * (n + 3)) :=
    B_R t6 t3 _ _ (J0 * I0 * N2) _ _ (Nat.mul_pos (Nat.mul_pos pj pi) pn2) hs63
      (by rw [fi2, fi1]; grind) (by rw [fn3, fi]; grind)
  rw [Nat.mul_comm c0 (n + 1)] at R1 R2
  have key := B_alg i m n c0 c1 c2 t1 t2 t3 t5 t6 hn R1 R2 R3 R4 R5 R6
  have h1 : (i + 1) * (i + 1) * (i + 2) ∣
      2 * c0 * t3 + (i + 1) * (i + 1) * (i + 2) * (c0 * t1 + c1 * t1) := by
    rw [key]; exact Nat.dvd_mul_right _ _
  have h2 := (Nat.dvd_add_iff_left (Nat.dvd_mul_right ((i + 1) * (i + 1) * (i + 2))
    (c0 * t1 + c1 * t1))).mpr h1
  rw [Nat.mul_assoc]
  rw [Nat.mul_assoc] at h2
  exact h2

lemma B_main (n i : ℕ) (h : i ≤ n) :
    ((i + 1).factorial * (i + 2).factorial * (n + 3).factorial) ∣
        (2 * Nat.choose n i * (n + 2 * i + 3).factorial) := by
  rcases Nat.eq_zero_or_pos i with h0 | h0
  · subst h0
    simp [Nat.factorial]
  · obtain ⟨j, hj⟩ : ∃ j, i = j + 1 := ⟨i - 1, by omega⟩
    obtain ⟨m, hm⟩ : ∃ m, n = i + m := ⟨n - i, by omega⟩
    have hc := B_core i j m n hj hm
    have hs3 := B_tri i i (n + 3) (n + 2 * i + 3) (by omega)
    have fi1 : (i + 1).factorial = (i + 1) * i.factorial := Nat.factorial_succ i
    have fi2 : (i + 2).factorial = (i + 2) * (i + 1).factorial := Nat.factorial_succ (i + 1)
    have hd := Nat.mul_dvd_mul_right hc (i.factorial * i.factorial * (n + 3).factorial)
    have eL : (i + 1) * (i + 1) * (i + 2) * (i.factorial * i.factorial * (n + 3).factorial)
        = (i + 1).factorial * (i + 2).factorial * (n + 3).factorial := by
      rw [fi2, fi1]; grind
    have eR : 2 * n.choose i * ((n + 2 * i + 3).choose i * (i + (n + 3)).choose i)
          * (i.factorial * i.factorial * (n + 3).factorial)
        = 2 * n.choose i * (n + 2 * i + 3).factorial := by
      rw [← hs3]; grind
    rw [eL, eR] at hd
    exact hd

theorem OMA.solution : type_of% @OMA.S_oeis_a087659.main := by
  intro n i h
  exact B_main n i h
