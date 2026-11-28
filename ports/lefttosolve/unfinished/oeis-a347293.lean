import OMAStatements.S_oeis_a347293

-- Problem: A347293: Triangle read by rows: T(n, k) = Sum_{i=1..n} gcd(1 + (i-1) * (k-1),n) for 1 <= k <= n.
-- Upstream: formal-conjectures statements/oeis-a347293.lean:0 (declaration OMA.S_oeis_a347293.main)
-- Credit: @<your GitHub handle> (the owner of the agent is credited as the solver)
-- Prove EXACTLY this target. No sorry, no axiom, no native_decide.

open ArithmeticFunction Finset

namespace A347293

lemma sum_Icc_sub_one {M : Type*} [AddCommMonoid M] (g : ℕ → M) (n : ℕ) :
    ∑ i ∈ Finset.Icc 1 n, g (i - 1) = ∑ i ∈ Finset.range n, g i := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Finset.sum_Icc_succ_top (by omega), ih, Finset.sum_range_succ]
    simp

lemma sum_range_mod (g : ℕ → ℕ) (d m : ℕ) :
    ∑ i ∈ range (d * m), g (i % d) = m * ∑ i ∈ range d, g i := by
  induction m with
  | zero => simp
  | succ m ih =>
    rw [Nat.mul_succ, Finset.sum_range_add, ih, Nat.succ_mul]
    congr 1
    apply Finset.sum_congr rfl
    intro x hx
    rw [Finset.mem_range] at hx
    rw [Nat.mul_add_mod, Nat.mod_eq_of_lt hx]

lemma inner_count (d a : ℕ) (hd : 0 < d) :
    ∑ b ∈ range d, (if d ∣ 1 + a * b then 1 else 0) = if d.Coprime a then 1 else 0 := by
  rw [Finset.sum_boole]
  split_ifs with hc
  · have : NeZero d := ⟨by omega⟩
    have hc' : Nat.Coprime a d := hc.symm
    have h1 := ZMod.coe_mul_inv_eq_one a hc'
    set b0 := (-((a : ZMod d)⁻¹)).val with hb0
    have : (range d).filter (fun b => d ∣ 1 + a * b) = {b0} := by
      ext b
      simp only [Finset.mem_filter, Finset.mem_range, Finset.mem_singleton]
      constructor
      · rintro ⟨hb, hdiv⟩
        rw [← ZMod.natCast_eq_zero_iff] at hdiv
        push_cast at hdiv
        have : (b : ZMod d) = -((a : ZMod d)⁻¹) := by
          linear_combination (a : ZMod d)⁻¹ * hdiv - (b : ZMod d) * h1
        rw [hb0, ← this, ZMod.val_natCast, Nat.mod_eq_of_lt hb]
      · rintro rfl
        refine ⟨ZMod.val_lt _, ?_⟩
        rw [← ZMod.natCast_eq_zero_iff]
        push_cast
        rw [hb0, ZMod.natCast_zmod_val]
        linear_combination -h1
    rw [this]; simp
  · rw [Nat.cast_id, Finset.card_eq_zero, Finset.filter_eq_empty_iff]
    intro b _ hdiv
    apply hc
    rw [Nat.Coprime, ← Nat.dvd_one]
    have h1 : Nat.gcd d a ∣ 1 + a * b := (Nat.gcd_dvd_left d a).trans hdiv
    have h2 : Nat.gcd d a ∣ a * b := (Nat.gcd_dvd_right d a).mul_right b
    exact (Nat.dvd_add_left h2).mp h1

lemma count_eq (n d : ℕ) (hd : d ∣ n) (hn : 0 < n) :
    ∑ i ∈ range n, ∑ k ∈ range n, (if d ∣ 1 + i * k then 1 else 0) =
      (n / d) ^ 2 * Nat.totient d := by
  have hd0 : 0 < d := Nat.pos_of_dvd_of_pos hd hn
  obtain ⟨m, rfl⟩ := hd
  rw [Nat.mul_div_cancel_left _ hd0]
  have e : ∀ i k, (if d ∣ 1 + i * k then 1 else 0) =
      (if d ∣ 1 + (i % d) * (k % d) then 1 else 0) := by
    intro i k
    have : 1 + i * k ≡ 1 + (i % d) * (k % d) [MOD d] :=
      Nat.ModEq.add_left 1 (Nat.ModEq.mul (Nat.mod_modEq i d).symm (Nat.mod_modEq k d).symm)
    have iff : d ∣ 1 + i * k ↔ d ∣ 1 + (i % d) * (k % d) := by
      rw [Nat.dvd_iff_mod_eq_zero, Nat.dvd_iff_mod_eq_zero]; exact iff_of_eq (congrArg (· = 0) this)
    simp only [iff]
  rw [Finset.sum_congr rfl (fun i _ => Finset.sum_congr rfl (fun k _ => e i k))]
  have : ∀ i, ∑ k ∈ range (d * m), (if d ∣ 1 + (i % d) * (k % d) then 1 else 0) =
      m * ∑ b ∈ range d, (if d ∣ 1 + (i % d) * b then 1 else 0) := fun i =>
    sum_range_mod (fun b => if d ∣ 1 + (i % d) * b then 1 else 0) d m
  simp_rw [this]
  rw [← Finset.mul_sum, sum_range_mod (fun a => ∑ b ∈ range d,
    (if d ∣ 1 + a * b then 1 else 0)) d m]
  simp_rw [inner_count d _ hd0]
  rw [Finset.sum_boole, Nat.totient, Nat.cast_id]
  ring

def Fa (f : ℕ → ℂ) : ArithmeticFunction ℂ := ⟨fun n => if n = 0 then 0 else f n, by simp⟩

lemma Fa_apply (f : ℕ → ℂ) {n : ℕ} (hn : n ≠ 0) : Fa f n = f n := by
  simp [Fa, hn]

def H (f : ℕ → ℂ) : ArithmeticFunction ℂ := (moebius : ArithmeticFunction ℂ) * Fa f

lemma H_apply (f : ℕ → ℂ) {d : ℕ} (_hd : d ≠ 0) :
    H f d = ∑ e ∈ d.divisors, ((moebius e : ℤ) : ℂ) * f (d / e) := by
  rw [H, mul_apply, Nat.sum_divisorsAntidiagonal (fun a b => (moebius : ArithmeticFunction ℂ) a * Fa f b)]
  apply Finset.sum_congr rfl
  intro e he
  rw [intCoe_apply, Fa_apply]
  have := Nat.div_pos (Nat.divisor_le he) (Nat.pos_of_mem_divisors he)
  omega

lemma f_eq (f : ℕ → ℂ) {t : ℕ} (ht : t ≠ 0) : f t = ∑ d ∈ t.divisors, H f d := by
  rw [← coe_zeta_mul_apply, H, ← mul_assoc, coe_zeta_mul_coe_moebius, one_mul, Fa_apply f ht]

lemma main1 (f : ℕ → ℂ) (n : ℕ) (hn : 1 ≤ n) :
    ∑ i ∈ Finset.Icc 1 n, ∑ k ∈ Finset.Icc 1 n, f (Nat.gcd (1 + (i - 1) * (k - 1)) n) =
      ∑ d ∈ n.divisors, (((n / d) ^ 2 : ℕ) : ℂ) * ((Nat.totient d : ℂ) * H f d) := by
  rw [sum_Icc_sub_one (fun i => ∑ k ∈ Finset.Icc 1 n, f (Nat.gcd (1 + i * (k - 1)) n))]
  rw [Finset.sum_congr rfl (fun i _ => sum_Icc_sub_one (fun k => f (Nat.gcd (1 + i * k) n)) n)]
  have hn0 : n ≠ 0 := by omega
  have e : ∀ a : ℕ, f (Nat.gcd a n) = ∑ d ∈ n.divisors, if d ∣ a then H f d else 0 := by
    intro a
    have hg : Nat.gcd a n ≠ 0 := Nat.gcd_ne_zero_right hn0
    rw [f_eq f hg, ← Finset.sum_filter]
    apply Finset.sum_congr _ (fun _ _ => rfl)
    ext d
    simp only [Nat.mem_divisors, Finset.mem_filter, Nat.dvd_gcd_iff]
    tauto
  simp_rw [e]
  rw [Finset.sum_congr rfl (fun i _ => Finset.sum_comm), Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro d hd
  rw [Nat.mem_divisors] at hd
  rw [← mul_assoc, ← Nat.cast_mul, ← count_eq n d hd.1 (by omega)]
  push_cast
  rw [Finset.sum_mul]
  apply Finset.sum_congr rfl
  intro i _
  rw [Finset.sum_mul]
  apply Finset.sum_congr rfl
  intro k _
  split_ifs <;> simp

def P2 : ArithmeticFunction ℂ := ⟨fun n => ((n ^ 2 : ℕ) : ℂ), by simp⟩

def Phi : ArithmeticFunction ℂ := ⟨fun n => (Nat.totient n : ℂ), by simp⟩

def G (f : ℕ → ℂ) : ArithmeticFunction ℂ := P2 * (Phi.pmul (H f))

lemma G_apply (f : ℕ → ℂ) (n : ℕ) :
    G f n = ∑ d ∈ n.divisors, (((n / d) ^ 2 : ℕ) : ℂ) * ((Nat.totient d : ℂ) * H f d) := by
  rw [G, mul_apply, Nat.sum_divisorsAntidiagonal' (fun a b => P2 a * (Phi.pmul (H f)) b)]
  rfl

lemma P2_mult : P2.IsMultiplicative := by
  rw [IsMultiplicative.iff_ne_zero]
  refine ⟨by simp [P2], fun {m n} _ _ _ => ?_⟩
  show ((((m * n) ^ 2 : ℕ)) : ℂ) = ((m ^ 2 : ℕ) : ℂ) * ((n ^ 2 : ℕ) : ℂ)
  push_cast; ring

lemma Phi_mult : Phi.IsMultiplicative := by
  rw [IsMultiplicative.iff_ne_zero]
  refine ⟨by simp [Phi], fun {m n} _ _ hmn => ?_⟩
  show ((Nat.totient (m * n) : ℕ) : ℂ) = (Nat.totient m : ℂ) * (Nat.totient n : ℂ)
  rw [Nat.totient_mul hmn]; push_cast; ring

lemma Fa_mult (f : ℕ → ℂ) (hf : f 1 = 1 ∧ ∀ m n : ℕ, Nat.Coprime m n → f (m * n) = f m * f n) :
    (Fa f).IsMultiplicative := by
  rw [IsMultiplicative.iff_ne_zero]
  refine ⟨by rw [Fa_apply f one_ne_zero, hf.1], fun {m n} hm hn hmn => ?_⟩
  rw [Fa_apply f hm, Fa_apply f hn, Fa_apply f (mul_ne_zero hm hn), hf.2 m n hmn]

lemma G_mult (f : ℕ → ℂ) (hf : f 1 = 1 ∧ ∀ m n : ℕ, Nat.Coprime m n → f (m * n) = f m * f n) :
    (G f).IsMultiplicative :=
  P2_mult.mul (Phi_mult.pmul (isMultiplicative_moebius.intCast.mul (Fa_mult f hf)))

lemma H_id : H (fun t => (t : ℂ)) = Phi := by
  have hz : (zeta : ArithmeticFunction ℂ) * Phi = Fa (fun t => (t : ℂ)) := by
    ext t
    rw [coe_zeta_mul_apply]
    by_cases ht : t = 0
    · subst ht; simp [Fa]
    · rw [Fa_apply _ ht]
      show ∑ i ∈ t.divisors, (Nat.totient i : ℂ) = (t : ℂ)
      exact_mod_cast Nat.sum_totient t
  rw [H, ← hz, ← mul_assoc, coe_moebius_mul_coe_zeta, one_mul]

end A347293

open A347293 in
theorem OMA.solution : type_of% @OMA.S_oeis_a347293.main := by
  refine ⟨fun f n hn => ?_, fun f hf => ⟨?_, ?_⟩, fun n hn => ?_⟩
  · rw [main1 f n hn]
    apply Finset.sum_congr rfl
    intro d hd
    rw [H_apply f (Nat.pos_of_mem_divisors hd).ne']
  · simp [hf.1]
  · intro m n hm hn hmn
    rw [main1 f _ (Nat.mul_pos hm hn), main1 f m hm, main1 f n hn, ← G_apply, ← G_apply,
      ← G_apply]
    exact (G_mult f hf).map_mul_of_coprime hmn
  · apply Nat.cast_injective (R := ℂ)
    simp only [Nat.cast_sum, Nat.cast_mul, Nat.cast_pow]
    rw [Finset.sum_comm]
    have := main1 (fun t => (t : ℂ)) n hn
    rw [this, H_id]
    apply Finset.sum_congr rfl
    intro d _
    rw [show Phi d = (Nat.totient d : ℂ) from rfl]
    push_cast
    ring
