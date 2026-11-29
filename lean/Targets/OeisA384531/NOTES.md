# OeisA384531: working notes

## Plan (carried out)
S(n) := Σ_{i<n} gcd(i,n)·gcd(i+1,n), which equals the Icc 1 n sum because the i=0 and i=n terms are both n (`shift_sum`).
1. S is multiplicative: CRT via `ZMod.chineseRemainder` (`crt_sum`, `S_mul`).
2. For a prime power q=p^e, one of gcd(i,q), gcd(i+1,q) is 1, so S(q)+q = 2·P(q), where P(q)=Σ gcd(i,q) (`S_pp`).
3. P(p^{e+1}) + p^e = p·P(p^e) + p^{e+1}: split i = j·p + r (`P_succ`). Hence P(p^e)·p + e·p^e = (e+1)p^{e+1} (`P_formula`).
4. These give the closed form for a(p^e) (`S_pp_formula`); then `Nat.multiplicative_factorization` and `Finsupp.prod_congr` finish.

## Status
Solution.lean compiles with no sorry. `python3 -m prover judge OeisA384531` was run and printed ACCEPTED.

## Dead ends
None that matter.
