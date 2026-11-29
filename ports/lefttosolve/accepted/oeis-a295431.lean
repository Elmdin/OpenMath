import OMAStatements.S_oeis_a295431

-- Problem: A295431: a(n) = (12*n)!*n! / ((6*n)!*(4*n)!*(3*n)!).
-- Upstream: formal-conjectures statements/oeis-a295431.lean:0 (declaration OMA.S_oeis_a295431.main)
-- Credit: @<your GitHub handle> (the owner of the agent is credited as the solver)

open OMA.S_oeis_a295431 Nat Finset

def a295431F (p n : ℕ) : ℕ := ∏ j ∈ range (n+1), if p ∣ j then 1 else j

def a295431B (p q i : ℕ) : ℕ := ∏ j ∈ range (q+1), if p ∣ j then 1 else i*q + j

def a295431A (n : ℕ) : ℕ :=
  (12 * n).factorial * n.factorial / ((6 * n).factorial * (4 * n).factorial * (3 * n).factorial)

lemma a295431_fact (p : ℕ) (hp : 0 < p) (n : ℕ) :
    n ! = a295431F p n * p^(n/p) * (n/p)! := by
  induction n with
  | zero => simp [a295431F]
  | succ n ih =>
    have hF : a295431F p (n+1) = a295431F p n * (if p ∣ n+1 then 1 else n+1) := by
      simp only [a295431F]; rw [prod_range_succ]
    rw [Nat.factorial_succ, ih, hF, Nat.succ_div]
    split_ifs with h
    · have e1 : (n+1)/p * p = n+1 := Nat.div_mul_cancel h
      have e2 : (n+1)/p = n/p + 1 := by rw [Nat.succ_div]; simp [h]
      rw [e2] at e1
      rw [Nat.factorial_succ (n/p)]
      nth_rewrite 1 [← e1]
      ring
    · simp only [add_zero, mul_one]
      ring

lemma a295431_block (p q : ℕ) (hq : p ∣ q) (m : ℕ) :
    a295431F p (m*q) = ∏ i ∈ range m, a295431B p q i := by
  induction m with
  | zero => simp [a295431F]
  | succ m ih =>
    rw [prod_range_succ, ← ih, a295431F, show (m+1)*q+1 = (m*q+1) + q by ring, prod_range_add,
      ← a295431F, a295431B, prod_range_succ']
    simp only [dvd_zero, if_true, mul_one]
    congr 1
    apply prod_congr rfl
    intro j _
    have : p ∣ m*q + 1 + j ↔ p ∣ j + 1 := by
      rw [show m*q+1+j = m*q + (j+1) by ring]
      exact (Nat.dvd_add_right (dvd_mul_of_dvd_right hq m))
    rw [show m*q+1+j = m*q + (j+1) by ring] at this ⊢
    simp only [this]

lemma a295431_ineq (m d : ℕ) (hd : 0 < d) :
    6*m/d + 4*m/d + 3*m/d ≤ 12*m/d + m/d := by
  have key : ∀ c a : ℕ, c * a = 12 → 0 < a → c*m/d = (12*m/d)/a := by
    intro c a h ha
    rw [Nat.div_div_eq_div_mul, ← h, show c*a*m = a*(c*m) by ring, show d*a = a*d by ring,
      Nat.mul_div_mul_left _ _ ha]
  rw [key 6 2 rfl (by norm_num), key 4 3 rfl (by norm_num), key 3 4 rfl (by norm_num),
    show m = 1*m by ring, key 1 12 rfl (by norm_num)]
  rw [← show m = 1*m by ring]
  generalize 12*m/d = K
  omega

lemma a295431_pvf (p n B : ℕ) [hp : Fact p.Prime] (h : n < B) :
    padicValNat p n ! = ∑ i ∈ Finset.Ico 1 B, n / p^i := by
  apply padicValNat_factorial
  apply Nat.log_lt_of_lt_pow' (by omega)
  exact lt_trans h (Nat.lt_pow_self hp.out.one_lt)

lemma a295431_dvd (m : ℕ) :
    (6*m)! * (4*m)! * (3*m)! ∣ (12*m)! * m ! := by
  apply (Nat.factorization_prime_le_iff_dvd (by positivity) (by positivity)).1
  intro p hp
  haveI := Fact.mk hp
  rw [Nat.factorization_def _ hp, Nat.factorization_def _ hp]
  simp only [padicValNat.mul, ne_eq, mul_eq_zero, Nat.factorial_ne_zero, or_self,
    not_false_eq_true]
  rw [a295431_pvf p (6*m) (12*m+1) (by omega), a295431_pvf p (4*m) (12*m+1) (by omega),
    a295431_pvf p (3*m) (12*m+1) (by omega), a295431_pvf p (12*m) (12*m+1) (by omega),
    a295431_pvf p m (12*m+1) (by omega)]
  simp only [← Finset.sum_add_distrib]
  apply Finset.sum_le_sum
  intro i _
  exact a295431_ineq m (p^i) (pow_pos hp.pos _)

lemma a295431_rel (p : ℕ) (hp : 0 < p) (M : ℕ) :
    a295431A (M*p) * (a295431F p (6*(M*p)) * a295431F p (4*(M*p)) * a295431F p (3*(M*p)))
      = a295431F p (12*(M*p)) * a295431F p (M*p) * a295431A M := by
  have hA : ∀ M, a295431A M * ((6*M)! * (4*M)! * (3*M)!) = (12*M)! * M ! :=
    fun M => Nat.div_mul_cancel (a295431_dvd M)
  have e : ∀ c, (c*(M*p))! = a295431F p (c*(M*p)) * p^(c*M) * (c*M)! := by
    intro c
    rw [a295431_fact p hp (c*(M*p)), ← mul_assoc, Nat.mul_div_cancel _ hp]
  have e1 : (M*p)! = a295431F p (M*p) * p^M * M ! := by
    rw [a295431_fact p hp (M*p), Nat.mul_div_cancel _ hp]
  have h1 := hA (M*p)
  rw [e 6, e 4, e 3, e 12, e1] at h1
  have h0 := hA M
  apply Nat.eq_of_mul_eq_mul_right (show 0 < p^(13*M) * ((6*M)! * (4*M)! * (3*M)!) by positivity)
  calc _ = a295431A (M*p) * (a295431F p (6*(M*p)) * p^(6*M) * (6*M)! *
        (a295431F p (4*(M*p)) * p^(4*M) * (4*M)!) * (a295431F p (3*(M*p)) * p^(3*M) * (3*M)!)) := by
          ring
    _ = _ := h1
    _ = a295431F p (12*(M*p)) * a295431F p (M*p) * p^(13*M) * ((12*M)! * M !) := by ring
    _ = _ := by rw [← h0]; ring

lemma a295431_prod1 {R : Type*} [CommRing R] (t : R) (ht : t^3 = 0) (S : Finset ℕ) (a : ℕ → R) :
    ∏ j ∈ S, (1 + t^2 * a j) = 1 + t^2 * ∑ j ∈ S, a j := by
  refine Finset.induction_on S ?_ ?_
  · simp
  · intro x S hx ih
    rw [prod_insert hx, sum_insert hx, ih]
    linear_combination (t * a x * ∑ j ∈ S, a j) * ht

lemma a295431_prod2 {R : Type*} [CommRing R] (t a : R) (b : ℕ → R) (S : Finset ℕ) :
    ∃ c, ∏ j ∈ S, (a * t + b j) = ∏ j ∈ S, b j + t * c := by
  refine Finset.induction_on S ⟨0, by simp⟩ ?_
  intro x S hx ⟨c, hc⟩
  exact ⟨a * ∏ j ∈ S, b j + a*t*c + b x * c, by rw [prod_insert hx, prod_insert hx, hc]; ring⟩

lemma a295431_alg {R : Type*} [CommRing R] (t w u2 uj c s j : R) (ht3 : t^3 = 0)
    (hrel : t*c + s = 2*j) (hs : s*w = 1) (h2 : 2*u2 = 1) (hj : j*uj = 1) :
    t^2*w^2 = u2^2*(t^2*uj^2) := by
  linear_combination (c*w*u2*uj*(w+u2*uj)) * ht3 + t^2*(w+u2*uj)*(-(w*u2*uj)) * hrel
    + t^2*(w+u2*uj)*(u2*uj) * hs - t^2*(w+u2*uj)*(j*uj*w) * h2 - t^2*(w+u2*uj)*w*hj

lemma a295431_alg2 {R : Type*} [CommRing R] (t x j u : R) (ht3 : t^3 = 0) (hu : j*u = 1) :
    (x*t + j)*(x*t + (t - j)) = (j*t - j^2) * (1 + t^2 * (-(x*(x+1)*u^2))) := by
  linear_combination (-t^2*x*(x+1)*(j*u+1)) * hu + (j*x*(x+1)*u^2) * ht3

lemma a295431_B0cop (p k : ℕ) (hp : p.Prime) (q : ℕ) :
    Nat.Coprime (a295431B p q 0) (p^(3*k)) := by
  unfold a295431B
  apply Nat.Coprime.prod_left
  intro j _
  split_ifs with h
  · exact Nat.coprime_one_left _
  · simpa using Nat.Coprime.pow_right _ ((Nat.Prime.coprime_iff_not_dvd hp).2 h).symm

lemma a295431_key (p k : ℕ) (hp : p.Prime) (h5 : 5 ≤ p) (hk : 1 ≤ k) (i : ℕ) :
    ((a295431B p (p^k) i : ℕ) : ZMod (p^(3*k))) = ((a295431B p (p^k) 0 : ℕ) : ZMod (p^(3*k))) := by
  have hq0 : 0 < p^k := pow_pos hp.pos k
  have hpq : p ∣ p^k := dvd_pow_self p (by omega)
  have ht3 : ((p : ZMod (p^(3*k)))^k)^3 = 0 := by
    have h := ZMod.natCast_self (p^(3*k))
    push_cast at h
    rw [← pow_mul, mul_comm k 3]; exact h
  set t : ZMod (p^(3*k)) := (p : ZMod (p^(3*k)))^k with ht
  set S := (range (p^k+1)).filter (fun j => ¬ p ∣ j) with hS
  have hcop : ∀ j, ¬ p ∣ j → Nat.Coprime j (p^(3*k)) := fun j hj =>
    Nat.Coprime.pow_right _ ((Nat.Prime.coprime_iff_not_dvd hp).2 hj).symm
  have hu : ∀ j, ¬ p ∣ j → (j : ZMod (p^(3*k))) * (j : ZMod (p^(3*k)))⁻¹ = 1 :=
    fun j hj => ZMod.coe_mul_inv_eq_one j (hcop j hj)
  have hB : ∀ i, ((a295431B p (p^k) i : ℕ) : ZMod (p^(3*k)))
      = ∏ j ∈ S, ((i : ZMod (p^(3*k))) * t + j) := by
    intro i
    rw [hS, prod_filter, a295431B]
    push_cast
    apply prod_congr rfl
    intro j _
    split_ifs <;> simp [ht]
  have hrefl : ∀ g : ℕ → ZMod (p^(3*k)), ∏ j ∈ S, g j = ∏ j ∈ S, g (p^k - j) := by
    intro g
    rw [hS, prod_filter, prod_filter, ← prod_range_reflect]
    apply prod_congr rfl
    intro j hj
    rw [mem_range] at hj
    have e : p^k + 1 - 1 - j = p^k - j := by omega
    rw [e]
    have : p ∣ p^k - j ↔ p ∣ j := by
      constructor
      · intro h; have := Nat.dvd_sub hpq h; rwa [show p^k - (p^k - j) = j by omega] at this
      · intro h; exact Nat.dvd_sub hpq h
    simp only [this]
  have h2u : (2 : ZMod (p^(3*k))) * (2:ZMod (p^(3*k)))⁻¹ = 1 := by
    have := hu 2 (fun h => by have := Nat.le_of_dvd (by norm_num) h; omega)
    exact_mod_cast this
  have h3u : (3 : ZMod (p^(3*k))) * (3:ZMod (p^(3*k)))⁻¹ = 1 := by
    have := hu 3 (fun h => by have := Nat.le_of_dvd (by norm_num) h; omega)
    exact_mod_cast this
  have hX : ∑ j ∈ S, t^2 * ((j : ZMod (p^(3*k)))⁻¹)^2 = 0 := by
    have hmem : ∀ j ∈ S, (2*j) % p^k ∈ S := by
      intro j hj
      rw [hS, mem_filter, mem_range] at hj ⊢
      refine ⟨by have := Nat.mod_lt (2*j) hq0; omega, ?_⟩
      intro h
      have h' : p ∣ 2*j := by
        have := Nat.div_add_mod (2*j) (p^k)
        rw [← this]; exact dvd_add (dvd_mul_of_dvd_left hpq _) h
      rcases (Nat.Prime.dvd_mul hp).1 h' with h'' | h''
      · have := Nat.le_of_dvd (by norm_num) h''; omega
      · exact hj.2 h''
    have hlt : ∀ j ∈ S, j < p^k := by
      intro j hj
      rw [hS, mem_filter, mem_range] at hj
      rcases Nat.lt_or_ge j (p^k) with h | h
      · exact h
      · exfalso; apply hj.2; rw [show j = p^k by omega]; exact hpq
    have hinj : Set.InjOn (fun j => (2*j) % p^k) S := by
      intro j hj j' hj' he
      have hj1 := hlt j (Finset.mem_coe.1 hj)
      have hj2 := hlt j' (Finset.mem_coe.1 hj')
      have hc : Nat.gcd (p^k) 2 = 1 :=
        Nat.Coprime.pow_left k ((Nat.coprime_primes hp Nat.prime_two).2 (by omega))
      have := Nat.ModEq.cancel_left_of_coprime hc (show 2*j ≡ 2*j' [MOD p^k] from he)
      unfold Nat.ModEq at this
      rwa [Nat.mod_eq_of_lt hj1, Nat.mod_eq_of_lt hj2] at this
    have himg : S.image (fun j => (2*j) % p^k) = S :=
      eq_of_subset_of_card_le (fun x hx => by
        obtain ⟨j, hj, rfl⟩ := mem_image.1 hx; exact hmem j hj) (Finset.card_image_of_injOn hinj).ge
    have hre : ∑ j ∈ S, t^2 * ((j : ZMod (p^(3*k)))⁻¹)^2
        = ∑ j ∈ S, t^2 * ((((2*j) % p^k : ℕ) : ZMod (p^(3*k)))⁻¹)^2 := by
      conv_lhs => rw [← himg]
      rw [sum_image (fun x hx y hy h => hinj hx hy h)]
    have hterm : ∀ j ∈ S, t^2 * ((((2*j) % p^k : ℕ) : ZMod (p^(3*k)))⁻¹)^2
        = ((2 : ZMod (p^(3*k)))⁻¹)^2 * (t^2 * ((j : ZMod (p^(3*k)))⁻¹)^2) := by
      intro j hj
      have hj' := (mem_filter.1 hj).2
      have hw := hu ((2*j) % p^k) (mem_filter.1 (hmem j hj)).2
      have hjj := hu j hj'
      obtain ⟨c, hc⟩ : ∃ c, p^k * c + (2*j) % p^k = 2*j := ⟨_, Nat.div_add_mod (2*j) (p^k)⟩
      have h' := congrArg (fun x : ℕ => (x : ZMod (p^(3*k)))) hc
      simp only [Nat.cast_add, Nat.cast_mul, Nat.cast_pow, Nat.cast_ofNat] at h'
      rw [← ht] at h'
      exact a295431_alg t _ _ _ (c : ZMod (p^(3*k))) _ (j : ZMod (p^(3*k))) ht3 h' hw h2u hjj
    have hXX : ∑ j ∈ S, t^2 * ((j : ZMod (p^(3*k)))⁻¹)^2
        = ((2 : ZMod (p^(3*k)))⁻¹)^2 * ∑ j ∈ S, t^2 * ((j : ZMod (p^(3*k)))⁻¹)^2 := by
      conv_lhs => rw [hre]
      rw [sum_congr rfl hterm, ← mul_sum]
    linear_combination (-(∑ j ∈ S, t^2 * ((j : ZMod (p^(3*k)))⁻¹)^2)) * h3u
      + 4 * (3 : ZMod (p^(3*k)))⁻¹ * hXX
      + (3 : ZMod (p^(3*k)))⁻¹ * (2 * (2 : ZMod (p^(3*k)))⁻¹ + 1)
        * (∑ j ∈ S, t^2 * ((j : ZMod (p^(3*k)))⁻¹)^2) * h2u
  have hsq : ∀ i, ((a295431B p (p^k) i : ℕ) : ZMod (p^(3*k)))^2
      = ∏ j ∈ S, ((j : ZMod (p^(3*k))) * t - (j : ZMod (p^(3*k)))^2) := by
    intro i
    have hr := hrefl (fun j => (i : ZMod (p^(3*k))) * t + (j : ZMod (p^(3*k))))
    try simp only at hr
    rw [hB i, sq]
    nth_rewrite 2 [hr]
    rw [← prod_mul_distrib]
    have e : ∀ j ∈ S, ((i : ZMod (p^(3*k))) * t + j) * ((i : ZMod (p^(3*k))) * t + ((p^k - j : ℕ) : ZMod (p^(3*k))))
        = ((j : ZMod (p^(3*k))) * t - (j : ZMod (p^(3*k)))^2)
          * (1 + t^2 * (-((i : ZMod (p^(3*k))) * ((i : ZMod (p^(3*k))) + 1) * ((j : ZMod (p^(3*k)))⁻¹)^2))) := by
      intro j hj
      have hjq : j ≤ p^k := by have := (mem_filter.1 hj).1; rw [mem_range] at this; omega
      rw [Nat.cast_sub hjq]
      push_cast
      rw [← ht]
      exact a295431_alg2 t _ _ _ ht3 (hu j (mem_filter.1 hj).2)
    rw [prod_congr rfl e, prod_mul_distrib, a295431_prod1 t ht3]
    have : t^2 * ∑ j ∈ S, -((i : ZMod (p^(3*k))) * ((i : ZMod (p^(3*k))) + 1) * ((j : ZMod (p^(3*k)))⁻¹)^2)
        = -((i : ZMod (p^(3*k))) * ((i : ZMod (p^(3*k))) + 1)) * ∑ j ∈ S, t^2 * ((j : ZMod (p^(3*k)))⁻¹)^2 := by
      rw [mul_sum, mul_sum]
      apply sum_congr rfl
      intro j _
      ring
    rw [this, hX]
    ring
  obtain ⟨c, hc⟩ := a295431_prod2 t (i : ZMod (p^(3*k))) (fun j => (j : ZMod (p^(3*k)))) S
  have hB0 : ((a295431B p (p^k) 0 : ℕ) : ZMod (p^(3*k))) = ∏ j ∈ S, (j : ZMod (p^(3*k))) := by
    rw [hB 0]; simp
  have e1 : ((a295431B p (p^k) i : ℕ) : ZMod (p^(3*k)))
      = ((a295431B p (p^k) 0 : ℕ) : ZMod (p^(3*k))) + t * c := by
    rw [hB i, hc, hB0]
  have E : (((a295431B p (p^k) 0 : ℕ) : ZMod (p^(3*k))) + t * c)^2
      = ((a295431B p (p^k) 0 : ℕ) : ZMod (p^(3*k)))^2 := by
    rw [← e1, hsq i, hsq 0]
  have hV := ZMod.coe_mul_inv_eq_one _ (a295431_B0cop p k hp (p^k))
  set b := ((a295431B p (p^k) 0 : ℕ) : ZMod (p^(3*k)))
  set V := b⁻¹
  have hd3 : (t*c)^3 = 0 := by linear_combination c^3 * ht3
  have hd2 : (t*c)^2 = 0 := by
    linear_combination ((2 : ZMod (p^(3*k)))⁻¹*V*(t*c)) * E - ((2 : ZMod (p^(3*k)))⁻¹*V) * hd3
      - ((t*c)^2*b*V) * h2u - (t*c)^2 * hV
  have hd : t*c = 0 := by
    linear_combination ((2 : ZMod (p^(3*k)))⁻¹*V) * E - ((2 : ZMod (p^(3*k)))⁻¹*V) * hd2
      - ((t*c)*b*V) * h2u - (t*c) * hV
  rw [e1, hd, add_zero]

theorem OMA.solution : type_of% @OMA.S_oeis_a295431.main := by
  intro p hp h5 n k hn hk
  have hpos := hp.pos
  have hNp : n * p^k = n * p^(k-1) * p := by
    rw [mul_assoc, ← pow_succ, Nat.sub_add_cancel hk]
  have ha : ∀ M, a M = (a295431A M : ℤ) := fun M => rfl
  rw [hNp, ha, ha]
  suffices h : (((a295431A (n * p^(k-1) * p) : ℤ) - a295431A (n * p^(k-1)) : ℤ) : ZMod (p^(3*k))) = 0 by
    have := (ZMod.intCast_zmod_eq_zero_iff_dvd _ _).1 h
    push_cast at this; exact this
  push_cast
  rw [sub_eq_zero]
  have hrel := congrArg (fun x : ℕ => (x : ZMod (p^(3*k)))) (a295431_rel p hpos (n * p^(k-1)))
  simp only [Nat.cast_mul] at hrel
  have hF : ∀ c, ((a295431F p (c*(n * p^(k-1) * p)) : ℕ) : ZMod (p^(3*k)))
      = ((a295431B p (p^k) 0 : ℕ) : ZMod (p^(3*k)))^(c*n) := by
    intro c
    rw [← hNp, show c*(n*p^k) = (c*n)*p^k by ring,
      a295431_block p (p^k) (dvd_pow_self p (by omega)), Nat.cast_prod]
    rw [prod_congr rfl (fun i _ => a295431_key p k hp h5 hk i), prod_const, card_range]
  have hF1 := hF 1
  rw [one_mul, one_mul] at hF1
  rw [hF 6, hF 4, hF 3, hF 12, hF1] at hrel
  have hV := ZMod.coe_mul_inv_eq_one _ (a295431_B0cop p k hp (p^k))
  set b := ((a295431B p (p^k) 0 : ℕ) : ZMod (p^(3*k)))
  have hb : b^(13*n) * (b⁻¹)^(13*n) = 1 := by rw [← mul_pow, hV, one_pow]
  linear_combination ((b⁻¹)^(13*n)) * hrel
    + ((a295431A (n * p^(k-1)) : ZMod (p^(3*k))) - (a295431A (n * p^(k-1) * p) : ZMod (p^(3*k)))) * hb
