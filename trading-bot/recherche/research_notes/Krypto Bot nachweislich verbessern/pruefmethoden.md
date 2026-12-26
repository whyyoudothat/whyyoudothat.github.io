# Validating a small trading-rule change after about 40 variants on the same crypto history (as of 26 Dec 2026)

**How to read these notes (applies to all sections)**
- Direct access to paper sites (arXiv, SSRN, uzh.ch, davidhbailey.com, ams.org, Wikipedia etc.) was blocked in this session. Papers were therefore read only through **search extracts**, marked *[extract]*. Formulas were cross-checked against **open-source code that was read, not run**, marked *[code]*.
- *[own calc]* = computed or simulated for these notes with self-written numpy code. These are not literature results.
- Units: Sharpe ratios in PSR / DSR / MinTRL / Memmel formulas are **per period** (daily SR = annual SR / √365), never annualised. Kurtosis is **raw** (normal = 3).

## For annual Sharpe 0.8 versus 1.0 with return correlation 0.8, how many years of live data are needed at 95% confidence?

### Takeaway
About **27 years** (one-sided) or **38 years** (two-sided) just to put the expected difference on the 95% line, which still fails half the time. With the usual 80% power it is **62 / 79 years**. Live trading cannot confirm a small rule change; it can only catch bugs, cost errors and large failures.

### Cited Findings
- Jobson-Korkie test with Memmel's correction: `z = (SR_a − SR_b) / sqrt((2 − 2ρ + (SR_a² + SR_b² − 2·SR_a·SR_b·ρ²)/2) / n)`, for i.i.d. jointly normal returns, n paired observations *[code]* — [financetoolkit, performance_model.py](https://pypi.org/project/financetoolkit/). Memmel (2003) corrected an error in the original variance term *[extract]* — [Memmel, Performance Hypothesis Testing with the Sharpe Ratio](https://www.researchgate.net/publication/228294035_Performance_Hypothesis_Testing_with_the_Sharpe_Ratio)
- Single strategy, Minimum Track Record Length: `MinTRL = 1 + (1 − γ₃·SR + ((γ₄ − 1)/4)·SR²) · (Φ⁻¹(1−α)/(SR − SR*))²`, in observations; infinite if SR ≤ SR* *[extract]* — [implementation after López de Prado](https://github.com/CH4RL3I/backtest-overfitting)
- Published example: an annual Sharpe of 2 needs **2.73 years** of daily data to be called greater than 1 at 95% (weekly 2.83, monthly 3.24 years) *[extract]* — [Bailey & López de Prado, Sharpe Ratio Efficient Frontier](https://www.davidhbailey.com/dhbpapers/sharpe-frontier.pdf). The formula above reproduces 2.73 *[own calc]*.
- Newer version (López de Prado, Lipton, Zoonekynd, 2025/26): variance evaluated at the **null** SR₀ and extended for AR(1) autocorrelation φ: `Var(SR) = [a − b·γ₃·SR + c·(γ₄−1)/4·SR²]/T`, with `a = 1+2φ/(1−φ)`, `b = 1+φ/(1−φ)+φ²/(1−φ²)`, `c = 1+2φ²/(1−φ²)`; `MinTRL = T·Var(SR₀)·(Φ⁻¹(1−α)/(SR−SR₀))²` *[code]* — [authors' code](https://github.com/zoonek/2025-sharpe-ratio/blob/main/functions.py), paper: [SSRN 5520741](https://papers.ssrn.com/abstract=5520741)
- MinTRL depends only on the single strategy and does not correct for the number of trials *[extract]* — [Lopez de Prado slides, QWAFAFEW](https://boston.qwafafew.org/wp-content/uploads/sites/4/2017/01/Lopez_de_Prado_Sharpe.pdf)

### Inferences
**Formula solved for time** *[own calc, algebra on the Memmel variance]*. With P periods per year and per-period Sharpes a, b:

`Years = [2 − 2ρ + ½(a² + b² − 2ab·ρ²)] · (z_α + z_power)² / (a − b)² / P`

For daily data the ½(...) term is negligible, so with **annual** Sharpes: **`Years ≈ 2(1 − ρ)·(z_α + z_power)² / (ΔSR)²`**

Worked: 2(1−0.8) = 0.4; ΔSR² = 0.04; ratio = 10. One-sided: 10 × 1.645² = **27.1 years**. Two-sided: 10 × 1.96² = **38.4**. With 80% power (z = 0.842): 10 × (1.645+0.842)² = **61.8** and 10 × (1.96+0.842)² = **78.5**.

| Correlation of the two strategies | 1-sided, 50% power | 1-sided, 80% power | 2-sided, 50% | 2-sided, 80% |
|---|---|---|---|---|
| 0.50 | 68 | 155 | 96 | 197 |
| **0.80** | **27** | **62** | **38** | **79** |
| 0.90 | 14 | 31 | 19 | 39 |
| 0.95 | 6.8 | 15.5 | 9.6 | 20 |
| 0.99 | 1.4 | 3.1 | 1.9 | 3.9 |

(ΔSR = 0.2, daily data. Halving ΔSR to 0.1 multiplies every number by 4.)

- **What live data does tell you.** If B truly is better by 0.2 at ρ = 0.8, B is ahead after 1 year with probability 62%, after 3 years 71%, after 5 years 76%, after 10 years 84%. The test has 9% / 14% / 17% / 26% power at those horizons. "B was ahead this year" is close to a coin flip *[own calc]*.
- **Even a single strategy needs years.** Showing SR > 0 one-sided at 95%: SR 0.8 needs 4.2 years at 50% power, 9.7 at 80%; SR 1.0 needs 2.7 and 6.2 *[own calc]*. A few weeks of paper trading say almost nothing about Sharpe.
- **What a 6-year backtest can detect** (one-sided 95%, one pre-specified test, 50% / 80% power): ρ 0.8: ΔSR 0.42 / 0.64; ρ 0.9: 0.30 / 0.45; ρ 0.95: 0.21 / 0.32; ρ 0.98: 0.13 / 0.20 *[own calc]*. If the claimed gain is below the row for your measured ρ, "not provable" is the correct verdict.
- **Fat tails matter less here than expected.** Simulating independent Student-t(3) daily returns gave 51% power at 27 years and 80% at 62 years, the same as normal returns *[own calc]*. At daily frequency the noise is dominated by the mean, not by kurtosis.
- **Where the formula does break for crypto:**
  - Autocorrelation: AR(1) of 0.05 / 0.10 / 0.20 multiplies required time by 1.11 / 1.22 / 1.50 *[own calc]*.
  - Regime change: true Sharpe and ρ are assumed constant over decades. This is the weakest assumption.
  - Monthly data or high Sharpe: the skew/kurtosis terms stop being negligible.
  - Overlapping crash days shared by both strategies make ρ unstable. Use the bootstrap below, not only the formula.

### Gaps
- No published paper was found giving this exact 0.8-vs-1.0 case; the number is derived, not quoted.
- "Confidence 95%" does not itself state the power. Report both columns.

## Which test is most appropriate for comparing two correlated strategies (Sharpe or return/drawdown), and what block length?

### Takeaway
For Sharpe: a **paired block bootstrap of the Sharpe difference** (Ledoit-Wolf 2008, ideally studentised), resampling whole days for both strategies together. For return/drawdown no standard analytic test was found: use the same paired bootstrap, report an interval, and treat it as secondary. Block length: compute Politis-White automatically, then repeat at 5, 10, 20 and 40 days; a result that depends on the choice is not robust.

### Cited Findings
**Ledoit-Wolf**
- Jobson-Korkie/Memmel is not valid with tails heavier than normal or time-series dependence. Ledoit and Wolf propose a studentised time-series bootstrap confidence interval for the Sharpe difference, declaring the ratios different if zero is outside *[extract]* — [Ledoit & Wolf 2008](https://www.econ.uzh.ch/dam/jcr:ffffffff-935a-b0d6-0000-00007214c2bc/jef_2008pdf.pdf), [IEW WP 320](https://www.econ.uzh.ch/apps/workingpapers/wp/iewwp320.pdf)
- One third-party simulation: Memmel rejected about 16% at nominal 5% under AR(1) returns; the HAC version was closer to nominal *[extract, informal source]* — [MQL5 article](https://www.mql5.com/en/articles/25326)
- HAC standard error: with `μ = mean(r)`, `γ = mean(r²)`: `Δ = μ_a/√(γ_a−μ_a²) − μ_b/√(γ_b−μ_b²)`; `se = sqrt(G'ΨG/n)`; `G = (γ_a/c_a, −γ_b/c_b, −μ_a/(2c_a), μ_b/(2c_b))`, `c = (γ−μ²)^{3/2}`; Ψ = long-run covariance of `(r_a−μ_a, r_b−μ_b, r_a²−γ_a, r_b²−γ_b)`, scaled by n/(n−4) *[code]* — [financetoolkit](https://pypi.org/project/financetoolkit/), [PeerPerformance (adapted partly from Wolf's MATLAB code)](https://github.com/cran/PeerPerformance/blob/master/R/sharpeTesting.R)
- Studentised bootstrap p-value: `p = (#{ |Δ* − Δ̂|/se(Δ*) ≥ |Δ̂|/se(Δ̂) } + 1)/(M + 1)`. Inside each circular-block resample Ψ* is the mean of `ζ_jζ_j'` over l = ⌊T/b⌋ blocks, with `ζ_j = √b · (block mean)` *[code]* — [PeerPerformance](https://github.com/cran/PeerPerformance/blob/master/R/sharpeTesting.R)
- Block length in that paper is **data-dependent** (Algorithm 3.1: pick the b whose simulated coverage is closest to nominal). Extracts report candidates {1,2,4,6,8,10} and chosen b = 4 (mutual funds) and b = 6 (hedge funds) *[extract]* — [Ledoit & Wolf 2008](http://www.ledoit.net/jef_2008pdf.pdf). These are block counts for their fund data, not days for crypto.

**Block length for daily data**
- Politis-White (2004), corrected 2009: `b_opt = (2g²/d · n)^{1/3}`, `g = Σ_{k=−m..m} h(k/m)|k|γ̂_k`, `h(x) = min(1, 2(1−|x|))`, `d = c·(Σ h(k/m)γ̂_k)²`, **c = 2 for the stationary bootstrap, 4/3 for the circular**. m comes from the first run of max(5, log₁₀ n) autocorrelations inside ±2√(log₁₀(n)/n); the implementation caps b at min(3√n, n/3) *[code]* — [arch, bootstrap/base.py](https://github.com/bashtage/arch/blob/main/arch/bootstrap/base.py)
- The 2009 correction fixes the stationary-bootstrap constant D_SB = 2g²(0) *[extract]* — [Patton, Politis & White 2009](https://public.econ.duke.edu/~ap172/Patton_Politis_White_2009.pdf)

**Testing the best of many against a baseline**
- White's Reality Check / Hansen's SPA test the null "no variant beats the benchmark" using the **maximum** over all variants. SPA is more powerful and less affected by poor or irrelevant variants *[extract]* — [Hansen 2005](https://typeset.io/pdf/a-test-for-superior-predictive-ability-1fbgz05jht.pdf)
- SPA reports three p-values that differ in re-centring; "consistent" re-centres only variants not clearly worse than the benchmark (a log-log bound). Default block √T, stationary bootstrap *[code]* — [arch, multiple_comparison.py](https://github.com/bashtage/arch/blob/main/arch/bootstrap/multiple_comparison.py)
- Harvey & Liu "Lucky Factors" also uses the bootstrap max statistic; resampling whole time rows keeps cross-correlation intact *[extract]* — [Harvey & Liu 2021](https://people.duke.edu/~charvey/Research/Published_Papers/P146_Lucky_factors.pdf)

### Inferences
- **Which test for which question:**
  - One rule fixed in advance vs. baseline → paired bootstrap of the Sharpe difference.
  - "The best of my 40" vs. baseline → SPA / Reality Check on **all 40** difference series. A plain paired test is invalid here.
- **Proof that this matters** *[own calc]*: 60 simulated histories (6 years, 40 variants, ρ = 0.9, all equally good). A naive paired test of the winner "found" an improvement in **27%** of cases at nominal 5%. The Reality Check and SPA rejected in **3%**. (Only 60 runs, so ±3–6 points.)
- **Block length did not matter much in a trend-like simulation** *[own calc]*: long/flat strategies on a GARCH-t(4) market with persistent signals, ρ ≈ 0.79, 6 years, 300 runs. True size at nominal 5% was 5.0% (i.i.d.), 3.3% (b=5), 3.0% (10), 4.0% (20), 4.3% (40), 3.7% (Politis-White; median b ≈ 5, 10–90% range 2–20). Simulation error is about ±1.3 points. This is a comfort check, not proof for real data.
- **Practical rule (judgement, not from a paper):** compute Politis-White on return A, return B and A − B; take the largest; do not go below 10 days; also run 20 and 40. For drawdown use longer blocks (20–60 days), because drawdowns come from the ordering of days and short blocks destroy long declines.
- **Return/drawdown is a noisier target** *[own calc]*: with a true Sharpe of 0.8 and 25% volatility, over 6 years the 5–95% range is 0.15–1.46 for Sharpe, 23–55% for maximum drawdown and 0.01–1.58 for CAGR/maxDD. Relative spread is 0.50 for Sharpe and 0.79 for CAGR/maxDD. For A vs. B (0.8 vs 1.0, ρ = 0.8) the signal-to-noise of the difference is 0.77 for Sharpe and 0.62 for CAGR/maxDD. So decide on Sharpe and report drawdown alongside.
- **Fat-tail warning:** Hill tail indices of 2.5–3.3 for daily BTC/ETH suggest finite variance but an **infinite fourth moment** *[extract, abstract only]* — [Radović & Radojičić 2026](https://globalresearchspace.com/space?star=W7238784871). Then sample kurtosis never settles, and the γ₄ term in PSR/DSR/MinTRL and the r² rows of Ψ in Ledoit-Wolf lack their theoretical basis. At daily Sharpe (~0.05) the γ₄ term is weighted by SR² ≈ 0.0025, so the damage is small. The bootstrap also cannot invent a crash that is not in the sample.

**Tested numpy tools** (self-written; standard library + numpy). The bootstrap here is the simpler non-studentised version; Ledoit-Wolf's studentised form is preferable when T is short.

```python
import numpy as np
from math import comb, e, sqrt
from itertools import combinations
from statistics import NormalDist
Z = NormalDist(); G = np.euler_gamma

def emax(n):                                  # E[max of n iid N(0,1)]
    return (1-G)*Z.inv_cdf(1-1/n) + G*Z.inv_cdf(1-1/(n*e))

def psr(r, sr0=0.0):                          # r, sr0 per period (NOT annualised)
    s = r.mean()/r.std(ddof=1); u = (r-r.mean())/r.std()
    g3, g4 = (u**3).mean(), (u**4).mean()     # g4 = raw kurtosis (normal = 3)
    return Z.cdf((s-sr0)*sqrt(len(r)-1)/sqrt(1-g3*s+(g4-1)/4*s*s))

def dsr(R, best, n=None):                     # R: T x N matrix of ALL trials
    sr = R.mean(0)/R.std(0, ddof=1)
    return psr(R[:, best], sr.std(ddof=1)*emax(n or R.shape[1]))

def years_needed(sa, sb, rho, crit=1.645, z_power=0.0, P=365):
    a, b = sa/sqrt(P), sb/sqrt(P)
    v = 2-2*rho+.5*(a*a+b*b-2*a*b*rho*rho)
    return v*(crit+z_power)**2/(a-b)**2/P

def sb_index(n, b, B, rng):                   # stationary bootstrap, mean block b
    new = rng.random((B, n)) < 1/b; new[:, 0] = True
    start = rng.integers(0, n, (B, n))
    pos = np.maximum.accumulate(np.where(new, np.arange(n), 0), 1)
    return (np.take_along_axis(start, pos, 1) + np.arange(n) - pos) % n

def paired_sharpe(A, B_, b, reps=4999, seed=0):   # A,B_: length-T, same dates
    X = np.c_[A, B_]; n = len(X); rng = np.random.default_rng(seed)
    f = lambda x: np.subtract(*(x.mean(-2)/x.std(-2)).T[::-1])   # SR_B - SR_A
    d0 = f(X)
    d = np.concatenate([f(X[sb_index(n, b, 250, rng)]) for _ in range(reps//250+1)])[:reps]
    return d0, np.quantile(d, [.025, .975]), (1+(np.abs(d-d0) >= abs(d0)).sum())/(reps+1)

def reality_check(D, b, reps=4999, seed=0):   # D: T x N, variant minus baseline return
    n = len(D); rng = np.random.default_rng(seed); m = D.mean(0)
    idx = lambda B: sb_index(n, b, B, rng)
    boot = np.concatenate([D[idx(100)].mean(1) for _ in range(reps//100+1)])[:reps]
    w = boot.std(0)*sqrt(n)                   # bootstrap std error of sqrt(n)*mean
    t = max(0, (sqrt(n)*m/w).max())
    keep = sqrt(n)*m/w >= -sqrt(2*np.log(np.log(n)))      # Hansen's threshold
    out = {}
    for name, c in (("RC/upper", m), ("SPA consistent", np.where(keep, m, 0))):
        out[name] = (1+(np.maximum(0, (sqrt(n)*(boot-c)/w).max(1)) >= t).sum())/(reps+1)
    return out

def pbo(R, S=16):                             # R: T x N, choose metric = Sharpe
    B = np.array_split(R, S); lam = []
    for c in combinations(range(S), S//2):
        J = np.concatenate([B[i] for i in c]); K = np.concatenate([B[i] for i in range(S) if i not in c])
        k = (J.mean(0)/J.std(0)).argmax(); o = K.mean(0)/K.std(0)
        w = (o <= o[k]).sum()/(R.shape[1]+1); lam.append(np.log(w/(1-w)))
    return np.mean(np.array(lam) <= 0)
```
Check run *[own calc]*: 40 equal variants gave a mean PBO of 0.47 (0.5 expected; 12 runs, S = 8). When one variant really was 1.5 Sharpe better, SPA p = 0.001 and PBO = 0.

### Gaps
- Ledoit-Wolf's full text (exact candidate set per frequency, number of resamples) could not be opened; the candidate set comes from an extract only.
- No source was found with a recommended block length specifically for daily crypto trend strategies, nor a standard test for differences in CAGR/maxDD.

## How should the count of earlier trials be included when the trials are correlated?

### Takeaway
Best option: **keep all 40 return series and run SPA/Reality Check plus CSCV on them**; correlation is then handled automatically and no "effective N" is needed. For the Deflated Sharpe Ratio, combine the *observed* spread of the 40 Sharpes with N = 40. Shrinking N **and** using the observed spread corrects twice and is too lenient.

### Cited Findings
**Deflated Sharpe Ratio (DSR)**
- `PSR(SR*) = Φ[ (SR̂ − SR*)·√(T−1) / √(1 − γ₃·SR̂ + ((γ₄−1)/4)·SR̂²) ]`; `DSR = PSR(SR₀)`; requirement DSR ≥ 0.95 *[code]* — [skfolio, _measures.py](https://github.com/skfolio/skfolio/blob/main/src/skfolio/measures/_measures.py); original: [Bailey & López de Prado 2014](https://papers.ssrn.com/abstract=2460551)
- `SR₀ = √V[SR_n] · [(1−γ)·Φ⁻¹(1 − 1/N) + γ·Φ⁻¹(1 − 1/(N·e))]`, γ = 0.5772 (Euler-Mascheroni), V = variance of the Sharpe estimates **across trials** *[code]* — [authors' code](https://github.com/zoonek/2025-sharpe-ratio/blob/main/functions.py). Some secondary sources write V instead of √V; the authors' code uses the square root.
- A dense grid of similar parameters counted as independent makes the adjustment overly conservative, according to the implementers *[code docs]* — [skfolio](https://github.com/skfolio/skfolio/blob/main/src/skfolio/measures/_measures.py)

**Effective number of trials: sources disagree**
- `N̂ = ρ̄ + (1 − ρ̄)·M`, ρ̄ = average correlation of the trials (M = 100, ρ̄ = 0.5 → 50.5) *[extract]*, attributed to Bailey & López de Prado — [Interactive ML](https://interactiveml.org/blog/deflated-sharpe-ratio)
- `N_eff = N/(1 + (N−1)·ρ̄)` (same input → about 2) *[extract]* — [skfolio PR 464](https://github.com/skfolio/skfolio/pull/464). This is the formula for averaging, i.e. a different question.
- Effective rank: `exp(−Σ p_i ln p_i)`, p_i = normalised eigenvalues of the correlation matrix (Roy & Vetterli) *[code]* — [authors' code](https://github.com/zoonek/2025-sharpe-ratio/blob/main/functions.py)
- Clustering: k-means on distances `√((1−C)/2)`, choose k maximising mean/std of silhouette scores; number of clusters = N, V from one minimum-variance portfolio per cluster *[code]* — [authors' code, after López de Prado 2018](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=3167017)

**Minimum backtest length**
- `MinBTL ≈ (E[max_N]/target SR)² < 2·ln(N)/(target SR)²` years; after only **7** independent configurations a 2-year backtest is expected to show SR 1 with true SR 0 *[extract]* — [Bailey, Borwein, López de Prado & Zhu 2014](https://www.ams.org/notices/201405/rnoti-p458.pdf)

**Probability of backtest overfitting (CSCV)**
- Definition: probability that the configuration that is best in-sample lands **below the median** out-of-sample *[extract]* — [Bailey et al., PBO](https://escholarship.org/uc/item/4w1110bb)
- Algorithm: T×N matrix of returns; split rows into S equal blocks; for each of the C(S, S/2) choices use half in-sample and the rest out-of-sample; find the in-sample winner; take its relative out-of-sample rank ω; `λ = ln(ω/(1−ω))`; `PBO = share of λ ≤ 0`. The code also reports the slope of OOS on IS performance and the probability of an OOS loss *[code]* — [mrbcuda/pbo](https://github.com/mrbcuda/pbo/blob/master/R/pbo.R)
- Criticism: the effect of highly correlated out-of-sample folds was not analysed deeply *[extract]* — [Covariance-penalties paper](https://arxiv.org/pdf/1905.05023)
- Applied to crypto: for reinforcement-learning agents — [Gort et al. 2022](https://arxiv.org/abs/2209.05559v1); a late-2025 crypto-perpetuals paper reports substantial residual overfitting risk by CSCV/PBO *[extract]* — [arXiv 2512.22476](https://arxiv.org/html/2512.22476v1)

**Haircuts and evidence that backtests fade**
- Harvey & Liu: Sharpe → t-value → multiple-testing-adjusted p-value (Bonferroni, Holm, BHY) → haircut Sharpe. The haircut is **non-linear**; the usual flat 50% is wrong: too small for marginal results, too large for strong ones *[extract]* — [Harvey & Liu, Backtesting](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=2345489)
- 888 Quantopian strategies: backtest Sharpe explained almost nothing out-of-sample (R² < 0.025), and more backtesting went with a larger gap *[extract]* — [Wiecki et al.](https://www.researchgate.net/publication/307553701_All_That_Glitters_Is_Not_Gold_Comparing_Backtest_and_Out-of-Sample_Performance_on_a_Large_Cohort_of_Trading_Algorithms)

**Walk-forward and combinatorial purged cross-validation (CPCV)**
- N time groups, k test groups: C(N,k) splits and `φ = (k/N)·C(N,k)` full paths; N = 6, k = 2 → 15 splits, 5 paths. Purging removes training samples whose label overlaps the test period; an embargo adds a gap after it *[extract]* — [python.financial](https://python.financial/concepts/combinatorial-purged-cross-validation/), [Wikipedia](https://en.wikipedia.org/wiki/Purged_cross-validation)
- One study reports lower PBO and higher DSR for CPCV than for walk-forward, K-fold and purged K-fold *[extract]* — [SSRN 4778909, Scribd copy](https://www.scribd.com/document/725401650/SSRN-id4778909)

**Fresh assets and delisted coins as out-of-sample data**
- Survivorship bias, 3,904 coins 2014–2021: about **0.93% per year value-weighted but 62% per year equal-weighted**; after correction no positive link between momentum and returns was found *[extract, working paper]* — [Liebi/Stöckl, Survivorship and Delisting Bias](https://diffform.netlify.app/publication/2022_liebi_survivorship)
- Momentum was not evident in survivor coins, and plain momentum profits are highly sample-dependent *[extract]* — [Univ. of Vaasa](https://osuva.uwasa.fi/handle/11111/20040)
- A survivorship-free set is feasible: 18,622 active plus 29,230 inactive CoinGecko coins *[extract]* — [arXiv 2510.14435](https://arxiv.org/html/2510.14435v2)
- One factor explains about 54% of variance in a ten-year panel of 45 cryptoassets; older studies report 11–26% *[extract]* — [One factor, heavy tails and fragile pegs](https://researchgate.net/publication/415305176_One_factor_heavy_tails_and_fragile_pegs_evidence_from_a_ten-year_panel_of_cryptoassets_and_stablecoins)
- Binance's public archive states "All symbols are supported"; spot timestamps are in **microseconds from 1 Jan 2025** *[README read]* — [binance-public-data](https://github.com/binance/binance-public-data/). Whether delisted pairs are complete is claimed only by third parties.

### Inferences
**Numbers for N = 40** *[own calc]*
- `E[max_40]` = 2.19 standard errors. MinBTL for target SR 1: **4.8 years** (bound 7.4). For target SR 0.5: 19 years.
- Sidak-style critical t (one-sided 5%): 1.64 for 1 test, 2.52 for 8.8, **3.02 for 40**.
- **Luck of the winner vs. baseline when all 40 are equally good** (annual Sharpe gain, mean / 95th percentile):

| Correlation between variants | 3 years | 6 years | 8 years |
|---|---|---|---|
| 0.80 | 0.56 / 1.03 | 0.40 / 0.73 | 0.34 / 0.63 |
| 0.90 | 0.39 / 0.73 | **0.28 / 0.51** | 0.24 / 0.45 |
| 0.95 | 0.28 / 0.52 | 0.20 / 0.36 | 0.17 / 0.32 |

  A best-of-40 gain of less than about +0.5 Sharpe on 6 years (ρ = 0.9) is what pure luck produces.

**Which effective N?** Simulated expected maximum of 40 equally correlated trials, in units of one trial's standard error *[own calc]*:

| ρ̄ | True E[max] | Observed spread × E[max₄₀] | Observed spread × E[max_N̂] | Full standard error × E[max_N̂] |
|---|---|---|---|---|
| 0.5 | 1.53 | **1.54** | 1.34 | 1.91 |
| 0.8 | 0.97 | **0.97** | 0.67 (too lenient) | 1.51 (too strict) |
| 0.9 | 0.68 | **0.69** | 0.37 (too lenient) | 1.18 (too strict) |

  With N̂ = ρ̄+(1−ρ̄)·40 = 20.5 / 8.8 / 4.9. Reason: correlation already shrinks the observed spread by √(1−ρ̄). This was shown only for equal correlations; with real clusters use the cluster method or simulate from the real correlation matrix. For reference, effective rank gives 11.9 / 3.3 / 2.0 and N/(1+(N−1)ρ̄) gives 2.0 / 1.2 / 1.1; both are too small for a "maximum of N" question.
- **Caveat on that caveat:** the luck *shared* by all variants (they all rode the same bull market) is not removed by the observed-spread version. DSR then answers "is the best variant above zero given selection inside the family?", not "is the change better than the baseline?". For the latter use SPA on differences.
- **DSR example** *[own calc]*: best SR 1.0, 6 years daily, 40 trials with annual spread 0.15 → SR₀ = 0.33, DSR ≈ 0.95 (borderline). If the 40 were independent with full noise (1/√6 = 0.41) → SR₀ = 0.89, DSR ≈ 0.60 (fail).
- **Possible slip in the authors' code:** `moments_Mk` multiplies the expected maximum by (1−ρ) although its own docstring implies √(1−ρ). Simulation confirms √(1−ρ) (0.97 at ρ = 0.8, versus 0.44). Do not copy that line.
- **The count must be honest:** include abandoned variants, changed coin lists, changed start dates and parameters taken over from other people's backtests. If the old return series are lost, re-run them; otherwise report DSR for N = 40, 100 and 200 as a sensitivity.
- **CSCV limits here:** PBO is relative. If all 40 variants are nearly the same, PBO near 0.5 just says "picking between them is noise", which is itself the useful answer. It says nothing about whether the whole family makes money. Use S = 8–10 (70–252 splits) with 6 years, so blocks stay several months long; S = 16 gives C(16,8) = 12,870.
- **Walk-forward / CPCV do not restore virginity.** If a human already saw the whole history when inventing the 40 variants, every fold is contaminated. Their legitimate use is testing a *procedure* (e.g. "re-choose the lookback each year from the past only") and seeing the spread of outcomes. CPCV trains on later data to test earlier data, so it is for diagnostics, not a realistic track record. For fixed rules with nothing to fit, CPCV reduces to block resampling. Purge/embargo length should be at least the longest lookback plus holding time.

**Using fresh and delisted coins**
- **New coins over the same years are not new evidence in full** *[own calc]*: `n_eff = n/(1+(n−1)ρ̄)`. With ρ̄ = 0.54, 20 coins count as 1.8 and 50 coins also as 1.8. What matters is ρ̄ of the *difference* series (variant − baseline) per coin, which may be lower; measure it.
- Procedure (own recommendation): (1) freeze rule, costs, coin-selection rule and pass mark in writing, dated, e.g. as a git commit; (2) build the universe as it looked at each past date (e.g. top-N by trailing volume then), including later-delisted coins; (3) exclude every coin used in the 40 trials; (4) compute variant − baseline per coin, average across coins per day, and bootstrap **days**, never coins independently; (5) book a delisted coin at its last tradable price and stress-test with a −50% to −100% exit; (6) run it **once**. A second look makes it in-sample.
- The only truly fresh data is the future. Log baseline and variant in parallel from the freeze date. That costs nothing with paper money.

### Gaps
- DSR, PBO and Harvey-Liu originals could not be opened in full. `N̂ = ρ̄ + (1−ρ̄)M` is supported by a secondary source only. In the PBO paper ω is, from memory, rank/(N+1), while the R package uses rank/N; the difference is immaterial, but N+1 avoids infinite logits.
- No 2025–26 study directly comparing CPCV, DSR and walk-forward on real out-of-sample *crypto* results was found. The 73% live-Sharpe-decline figure (Suhonen et al.) could not be confirmed and is left out.

## When is it better to combine signals equally than to pick the best one?

### Takeaway
Combine equally when the candidates are similarly good, when many were tried, and when the history is short, which is the situation here. Pick only when one candidate is better by clearly more than the noise. With 6 years of data that means a true spread between variants of roughly 0.1–0.2 Sharpe or more.

### Cited Findings
- "Forecast combination puzzle": simple averages repeatedly match or beat sophisticated weighting *[extract]* — [Wang, Hyndman, Li & Kang 2023](https://arxiv.org/abs/2205.04216)
- Equal weights are exactly optimal when all error variances are equal and all pairwise correlations are equal (Timmermann 2006, as cited) *[extract]* — [A kernel score perspective](https://arxiv.org/pdf/2412.09430)
- If weights are estimated, the combination becomes biased and has larger variance than with fixed weights, so equal weights can beat estimated "optimal" ones *[extract]* — [Claeskens, Magnus, Vasnev & Wang 2016](https://www.janmagnus.nl/wips/wip34.pdf)
- Counterpoint: part of the puzzle may stem from tests with low power, which favour the simple average *[extract]* — [Solving the Forecast Combination Puzzle, Frazier et al. 2023](https://arxiv.org/pdf/2308.05263)
- Middle way: shrink estimated weights toward equal weights *[extract]* — [Lee & Lee 2026](https://economics.ucr.edu/repec/ucr/wpaper/202603.pdf)
- 1/N portfolios: none of 14 optimising models was consistently better across 7 datasets. The estimation window needed to beat 1/N is about **3,000 months for 25 assets and 6,000 for 50** (US stock parameters) *[extract]* — [DeMiguel, Garlappi & Uppal 2009](https://econpapers.repec.org/RePEc:oup:rfinst:v:22:y:2009:i:5:p:1915-1953)
- Crypto example of the idea: an equal-weighted ensemble of Donchian trend models with different lookbacks (5 to 360 days), volatility-sized, on CoinMarketCap data with 21,616 coins *[extract]* — [Zarattini, Pagani & Barbon 2025](https://concretumgroup.com/wp-content/uploads/2026/02/Catching-Crypto-Trends.pdf), lookbacks via [CXO Advisory](https://www.cxoadvisory.com/technical-trading/crypto-asset-trend-following-strategies/)
- A third-party re-run got Sharpe 0.75 for a BTC Donchian ensemble from January 2023 on, versus a reported net Sharpe above 1.5 for the paper's rotating top-20 portfolio (different universe and period, not a replication; blog, unverified) *[extract]* — [DEV Community](https://dev.to/oluomotoso/we-re-ran-21-published-crypto-trading-results-slow-trend-cut-drawdown-not-return-3h69)

### Inferences
- **Formula** *[own calc]*: equal-risk mix of two strategies: `SR_mix = (SR_a + SR_b)/√(2 + 2ρ)`. For 0.8 and 1.0 at ρ = 0.8: 1.8/√3.6 = **0.949**. The mix gives up 0.05 against the better one and gains 0.15 over the worse one. Picking the backtest winner only beats the mix once the history exceeds about **4.3 years**, and that assumes a real 0.2 gap exists. For K strategies: `SR_mix = mean(SR)·√(K/(1+(K−1)ρ̄))`.
- **Simulation** *[own calc]*: K variants, true Sharpe = 0.8 ± s, 6-year backtest, average **future** Sharpe:

| K | ρ | True spread s | Pick the winner | Equal mix of all | Equal mix of top quarter |
|---|---|---|---|---|---|
| 5 | 0.8 | 0.05 | 0.82 | **0.87** | – |
| 5 | 0.8 | 0.10 | 0.86 | **0.87** | – |
| 5 | 0.8 | 0.20 | **0.97** | 0.87 | – |
| 40 | 0.8 | 0.05 | 0.83 | 0.89 | **0.90** |
| 40 | 0.8 | 0.10 | 0.90 | 0.89 | **0.95** |
| 40 | 0.8 | 0.20 | **1.12** | 0.89 | 1.09 |
| 40 | 0.9 | 0.05 | 0.84 | 0.84 | **0.86** |
| 40 | 0.9 | 0.10 | **0.93** | 0.84 | 0.92 |

  It assumes the future resembles the past and quality is spread normally, which flatters picking. Averaging the top quarter was at or near the best in every K = 40 case and avoids betting on one lucky variant.
- **Estimate your own true spread:** `s² ≈ (observed variance of the 40 annual Sharpes) − (1 − ρ̄)/T_years`. If this is about zero or negative, the ranking is pure noise: average, do not pick.
- **Do not average junk.** Equal weighting fails when some candidates are clearly bad, trade far more (costs), or are untested ideas. Fix the membership rule beforehand (e.g. "all lookbacks from 20 to 200 days on a log grid"), otherwise choosing the members becomes trial number 41.
- **Averaging also reduces the testing problem:** one pre-specified ensemble is one test instead of 40.

**Suggested decision protocol for this bot (synthesis, own judgement)**
1. Rebuild all ~40 return series after costs on identical dates. Measure ρ̄, the Sharpe spread and the implied true spread s.
2. Run SPA on the 40 difference series vs. the current rule, and PBO with S = 8–10.
3. SPA p < 0.05, PBO well below 0.5 (e.g. < 0.2) and DSR > 0.95 → candidate for step 5. Otherwise the improvement is unproven.
4. If unproven, use the equal-weighted ensemble of a pre-defined parameter range, justified by robustness and not by a claimed higher Sharpe.
5. Freeze, test once on unused plus delisted coins, bootstrapping days.
6. Run both versions in parallel on paper. Use live data to check fills, costs and deviation from the simulated signal, not to crown a winner. Expect decades, not months, for that.

The 0.2 / 0.05 / 0.95 cut-offs are conventions or judgement, not derived from crypto evidence.

### Gaps
- Timmermann's handbook chapter and DeMiguel et al.'s closed-form critical window could not be opened; only extracts are used.
- No controlled study was found that compares "pick best lookback" with "average lookbacks" for crypto trend strategies after costs with a survivorship-free universe *and* a pre-registered out-of-sample period.
