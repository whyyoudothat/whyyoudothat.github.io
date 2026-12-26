# Position sizing and portfolio risk control for systematic trend strategies (crypto focus, as of 2026-12-26)

**Read this first: evidence quality.** Direct page access was blocked in this session (network policy), so NO paper or blog was read in full. Everything below comes from search-engine excerpts and summaries of the linked pages. Tags:
- **[A]** = the number or claim appears in the source's own abstract/text as excerpted by the search tool
- **[S]** = taken from a third-party summary, or the search tool's paraphrase; check against the original before treating as exact
- **IS/OOS** = in-sample / out-of-sample. "Backtest" = historical simulation with no separate holdout visible in the excerpts, so treat as IS.
- **[COM]** = author sells funds, signals, data, books or software (commercial interest)

## Q1. Does volatility targeting improve Sharpe or only drawdown, in crypto and in classic trend following? What contradicts it?

### Takeaway
For trend/momentum strategies the evidence leans towards a real Sharpe gain; for arbitrary other strategies it mostly fails out of sample. In crypto, vol scaling of momentum raised returns/Sharpe in academic backtests, but one key paper finds it does not change tail risk, so it must not be sold as crash protection.

### Cited Findings

**Formulas used in the studies**
- Moskowitz/Ooi/Pedersen (MOP) time-series momentum: position = sign(past return) × 40% / σ(t−1), one position per market [A for 40%/σ] — [MOP 2012 PDF](https://w4.stern.nyu.edu/facdir/lpederse/papers/TimeSeriesMomentum.pdf). [COM: AQR authors]
- MOP vol estimator: σ² = 261 × Σ(1−δ)δ^i (r(t−1−i) − r̄)², centre of mass δ/(1−δ) = 60 days, so δ = 60/61 ≈ 0.984 [S] — [tradingstrategies.trade note](https://tradingstrategies.trade/notes/time-series-momentum.html). (261 = trading days; crypto trades 365 days.)
- "Catching Crypto Trends" (Zarattini, Pagani, Barbon, 2025): daily vol targeting to 25% annualised, 90-day/3-month rolling window [S; the 25% target is stated by the authors] — [Concretum Substack](https://concretumgroup.substack.com/p/catching-crypto-trends), [PDF](https://concretumgroup.com/wp-content/uploads/2026/02/Catching-Crypto-Trends.pdf). Leverage cap 200% of capital [S] — [Trading Strategy docs](https://tradingstrategy.ai/docs/learn/trend-following.html). [COM: both]
- Barroso/Santa-Clara: scale momentum by the inverse of its own six-month realised volatility; equity momentum Sharpe 0.53 → 0.97 (backtest, equities) [A] — [paper copy](http://www.snifferquant.com/gyantal/Incode/papers/Momentum%20Has%20Its%20Moments(scaling%20Momentum%20by%20vol),2014.pdf).

**Classic assets**
- Harvey et al. 2018 (60+ assets, daily data from 1926): US equity Sharpe 0.40 unscaled → 0.48–0.51 scaled, not very sensitive to the vol estimator (backtest; gross/net not visible) [S] — [Alpha Architect](https://alphaarchitect.com/volatility-targeting-improves-risk-adjusted-returns/). [COM: Man Group authors]
- Same paper: negligible Sharpe effect for bonds, currencies and commodities; fewer extreme returns across all assets. The gain in equity/credit is explained by the leverage effect, i.e. vol targeting adds a momentum overlay [S] — [Duke PDF](https://people.duke.edu/~charvey/Research/Published_Papers/P135_The_impact_of.pdf).

**Trend following, positive evidence**
- Carver 2018: removing vol targeting (size fixed at entry) costs "about a third of our Sharpe Ratio"; excerpted table shows 0.92 with vs 0.569 without. Skew is better without vol targeting, but the left-tail difference is not statistically significant (futures backtest; gross/net not visible; column labels ambiguous in the excerpt) [A] — [Carver 2018](https://qoppac.blogspot.com/2018/07/vol-targeting-and-trend-following.html). [COM: author sells books]
- Carver 2022: vol targeting allows a higher maximum CAGR because the Sharpe advantage outweighs the skew disadvantage; the advantage shrinks as trading speed rises [A] — [Carver June 2022](https://qoppac.blogspot.com/2022/06/vol-targeting-cagr-race.html). [COM]
- Kim, Tse and Wald 2016: MOP's 1985–2009 alpha is 1.27%/month vol-scaled but 0.41%/month unscaled equal-weight. Unscaled is similar to buy-and-hold (backtest) [S] — [Quantpedia](https://quantpedia.com/strategies/time-series-momentum-effect). A second summary quotes 1.08% vs 0.39% — [Yahoo Finance](https://finance.yahoo.com/news/time-series-momentum-volatility-scaling-and-164616930.html). Two readings: scaling is valuable, or "trend alpha" is largely a scaling/leverage effect.

**Trend following, important nuance: do not force TOTAL portfolio risk to be constant**
- Carver Oct 2020: targeting a constant total risk every day (e.g. 25%) is "a non-starter". One version dropped Sharpe from 0.93 to 0.64, a later variant to 0.87 (called insignificant), and skew worsened at daily, weekly and monthly horizons. The target should be a long-run average (futures backtest) [A; which variant gives 0.64 vs 0.87 is not clear from the excerpts] — [Carver 2020](https://qoppac.blogspot.com/2020/10/should-i-run-my-trading-system-at-fixed.html). [COM]
- So: scale each position by its own vol, but let total risk fall when signals are weak.

**Crypto**
- Grobys et al. 2025 (Financial Markets and Portfolio Management; weekly data 2016–2023): most risk-managed versions of crypto momentum raise the average weekly raw return by more than 200% relative to plain momentum. BUT risk-managing does not significantly change tail risk (power-law exponents statistically the same) (backtest; cross-sectional momentum, not long-only trend) [A] — [Springer](https://link.springer.com/article/10.1007/s11408-025-00474-9). Plain momentum had a −255% crash in December 2020 (long/short portfolio) [A] — [Univ. Vaasa](https://osuva.uwasa.fi/handle/11111/18877).
- "Cryptocurrency market risk-managed momentum strategies" (Finance Research Letters 85, 2025), Barroso/Santa-Clara scaling: average weekly return 3.18% → 3.47%, annualised Sharpe 1.12 → 1.42 (backtest; gross/net not visible) [S] — [RePEc](https://ideas.repec.org/a/eee/finlet/v85y2025ipas1544612325011377.html). The improvement comes from higher returns, not from smaller losses [S; same search tool attributed this sentence and the 1.12→1.42 pair to a different (stop-loss) paper in another query, so check the attribution].
- "Catching Crypto Trends", BTC only, Donchian ensemble with 25% vol target, since 2015: net CAGR 30%, Sharpe 1.56 (another summary: 1.58), max drawdown 19%, versus >80% drawdowns for passive holding (backtest, NET of 10 bps) [A/S] — [Concretum Substack](https://concretumgroup.substack.com/p/catching-crypto-trends), [Trading Strategy docs](https://tradingstrategy.ai/docs/learn/trend-following.html). No ablation "with vs without vol targeting" was visible, so this does not isolate the sizing effect. [COM]
- Chassang et al. (BTC): both volatility control and drawdown control raise the Sharpe ratio (excerpted table: vol control ≈3.59 vs BTC 1.75), but vol control had to cut exposure so much that annual returns fell sharply (in-sample, short early BTC history; the levels are not realistic expectations) [S] — [paper](https://www.sylvainchassang.org/assets/papers/crypto_portfolio_management.pdf).
- MDPI Risks (crypto portfolio optimisation under vol and tail risk): the in-sample Sharpe gain was not statistically significant and NOT confirmed out of sample; what survived was lower volatility and drawdown [A] — [MDPI](https://www.mdpi.com/2227-9091/14/11/256).

**Contradicting evidence**
- Cederburg, O'Doherty, Wang, Yan (JFE 2020), 103 equity strategies: direct comparison is a coin flip (scaled better in 53, original better in 50) — [working paper](https://www.lehigh.edu/~xuy219/research/COWY.pdf). Reasonable OOS versions generally earn LOWER Sharpe and certainty-equivalent return than the unmanaged originals, due to structural instability of the regressions (OOS) [A] — [SSRN](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=3357038).
- Only 8 of 103 show a statistically significant Sharpe gain. Summaries conflict on which: "all 8 momentum-related" — [ResearchGate](https://www.researchgate.net/publication/341087390_On_the_performance_of_volatility-managed_portfolios); vs "concentrated in momentum, profitability and betting-against-beta" — [Alpha Architect](https://alphaarchitect.com/the-performance-of-volatility-managed-portfolios/). [S]
- For the equity market itself, the OOS combination had Sharpe 0.42 vs 0.46 unmanaged [S] — [ScienceDirect](https://www.sciencedirect.com/science/article/abs/pii/S0304405X2030132X).
- Independent replication: of six factors only momentum's gain survived in real time [S] — [C. Hofer](https://www.carlohofer.com/projects/volatility-managed-portfolios/).
- Bongaerts, Kang, van Dijk (FAJ 2020): conventional vol targeting does not consistently improve global equity markets and can produce markedly greater drawdowns. Their conditional version (adjust ONLY in extreme high/low vol states, otherwise unscaled) consistently raises Sharpe and cuts drawdown with low turnover, more for momentum than for markets [A] — [SSRN](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=3636727).
- Barroso and Detzel 2021: after trading costs, vol management still helps the US market but not most factor portfolios (net) [S] — [ScienceDirect](https://www.sciencedirect.com/science/article/abs/pii/S0304405X21000775).
- Huang, Li, Wang, Zhou (JFE 2020) find little evidence of time-series momentum itself, IS and OOS — [RePEc](https://ideas.repec.org/a/eee/jfinec/v135y2020i3p774-794.html). A 2026 comment found a missing recentring step in their bootstrap — [comment](https://cfr.ivo-welch.org/forthcoming/papers/capera2026uncentered.pdf); the authors accept that point but maintain the evidence is weak — [reply](https://cfr.ivo-welch.org/forthcoming/papers/huang2026reply.pdf).

**Risk parity across assets**
- Baltas 2015: full risk parity (uses correlations) beats plain inverse-vol sizing ("volatility parity") for trend following mainly when correlations are high; inverse-vol trend had Sharpe only 0.31 in 2009–2013 (multi-asset futures backtest) [A for 0.31] — [ResearchGate](https://www.researchgate.net/publication/283584059_Trend-Following_Risk-Parity_and_the_Influence_of_Correlations). Summary: in extreme-correlation regimes the Sharpe "more than doubles" vs volatility parity [S] — [Return Stacked](https://www.returnstacked.com/academic-review/trend-following-risk-parity-and-the-influence-of-correlations/). [COM]

**Drawdown-based de-risking**
- Van Hemert, Ganz, Harvey et al. (JPM 2020): drawdown rules are useful for detecting a strategy that has stopped working; used to reduce risk, they lower expected return as well as risk [A] — [SSRN](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=3583864). [COM: Man Group]
- One practitioner backtest: graduated de-risking below the equity peak cut the odds of a >90% drawdown but also cut CAGR and did not fix the core problem (single system, anecdotal) [S] — [Substack](https://mistakesoninvesting.substack.com/p/we-backtested-a-94-cagr-trend-following).

### Inferences
- The Cederburg critique applies least to trend/momentum, which is the one group where gains repeatedly survive. That supports testing vol scaling here, not assuming it works.
- Realistic claim for a crypto trend bot: per-coin vol scaling should make risk per coin comparable and reduce drawdown; a Sharpe gain is plausible but must be shown on the bot's own OOS data.
- Vol targeting without leverage (spot, cap 1.0) can only cut exposure. Part of the reported gains relied on up to 2x leverage in calm periods and may not transfer to a spot bot.
- Drawdown de-risking is best used as a kill switch / alarm ("strategy may be broken"), not as a return enhancer.

### Gaps
- No clean crypto study found that runs the same trend signal with and without vol targeting, net of costs and OOS. This is the main gap; the bot's own backtest should do this ablation.
- Harvey et al.'s half-life, target level and momentum-portfolio figures; Moreira/Muir's formula and headline numbers; and Hurst/Ooi/Pedersen's net Sharpe/drawdown could not be confirmed. Do not quote them from these notes.
- No quantitative evidence found on correlation caps (e.g. "max N correlated coins") or on particular exposure caps.

## Q2. Continuous vol-scaled positions with a buffer vs binary all-in/all-out with ATR stops

### Takeaway
Best available evidence (Carver, futures): most of the gain comes from vol scaling; moving from binary to continuous signals adds only a little more. Evidence on stops is genuinely mixed: helpful in some crypto backtests, harmful when the stop distance is made dynamic in Carver's tests.

### Cited Findings
- Carver 2022 compared binary entry/fixed stop with fixed size ("1E1S", the starter system), binary with vol targeting ("BV"), and continuous forecast with vol targeting ("FV"). Result: FV is "a little better than BV, especially for faster opening rules, but both are superior to the non vol targeted alternatives" (futures backtest; Sharpe table not visible) [A] — [Carver June 2022](https://qoppac.blogspot.com/2022/06/). [COM]
- Starter system: open on the 16/64 moving-average crossover, close with a trailing stop at 0.5 × annual standard deviation. Adjusting position size to current vol during the trade adds value; making the stop loss dynamic is "a big loser" (futures backtest) [A for the quote; the search tool said only "a 2020 post", so the December 2020 link is the most likely location, not confirmed] — [Carver blog, Dec 2020 archive](https://qoppac.blogspot.com/2020/12/). [COM]
- Later podcast: the additional skew from fixed (entry-time) vol sizing does not pay for the "substantial" loss in Sharpe [S] — [Top Traders Unplugged SI375](https://www.toptradersunplugged.com/podcast/ctas-after-the-walls-come-down-ft-rob-carver/). [COM]
- Baltas and Kosowski: replacing the binary ±1 rule with a continuous −1…+1 signal, plus more efficient vol estimators (Yang-Zhang instead of close-to-close standard deviation), cuts turnover by more than a third without a statistically significant performance loss (futures backtest) [A] — [SSRN](https://papers.ssrn.com/abstract=2140091). An earlier draft attributes a two-thirds turnover cut to the choice of trading signal, with a significant effect on net Sharpe [A] — [CME copy](https://www.cmegroup.com/content/dam/cmegroup/education/files/improving-time-series-momentum-strategies.pdf).
- Crypto, continuous: an independent Carver-style EWMAC blend (4/16, 8/32, 16/64) on BTC spot 2018–2025 had Sharpe 1.32 vs 0.84 buy-and-hold, with half the drawdown at equal risk (backtest, NET of 5 bps per side). 2026 holdout: +2.4%, Sharpe 0.22, while BTC fell 32.3% (OOS) [S] — [dimaquant](https://dimaquant.substack.com/p/trading-rob-carvers-ewmac-in-crypto). Single blogger, not peer reviewed.
- Same source, warning: the same approach FAILED on altcoins. Top-50 perpetuals long-only Sharpe 0.24–0.40, long/short flat or negative; across 909 Binance USDT perps no version reached the author's 0.50 hurdle [S] — [dimaquant](https://dimaquant.substack.com/p/trading-rob-carvers-ewmac-in-crypto).
- Same source: EWMAC and breakout are nearly the same trade (daily correlation 0.97 on BTC, 0.98 on top-50 altcoins) [S]. Mixing the two adds little diversification.
- Crypto stops, positive: Sadaqat and Butt 2023, 147 coins, Jan 2015–Jun 2022: stop-loss momentum has higher returns, Sharpe and alpha than benchmark momentum in all market states (backtest) [A] — [EconPapers](https://econpapers.repec.org/article/eeebeexfi/v_3a39_3ay_3a2023_3ai_3ac_3as2214635023000473.htm).
- Crypto stops, positive but weak: "AdaptiveTrend" (Bui, Nguyen, arXiv 2602.11708) reports Sharpe 2.41, max drawdown −12.7%, 2022–2024, 150+ pairs, 6-hour bars, NET of 4 bps taker fee, slippage and funding (called OOS by the authors) [A] — [arXiv](https://arxiv.org/abs/2602.11708). A summary says the dynamic trailing stop contributed most: about +0.73 Sharpe and 9.7 points less drawdown [S] — [alphaXiv](https://www.alphaxiv.org/abs/2602.11708). A third party notes the paper does not publish lookbacks or thresholds, so it cannot be reproduced — [GitHub note](https://github.com/intoApex/tas-workers/pull/42). Treat 2.41 as unverified.
- "Catching Crypto Trends" is a hybrid: nine Donchian lookbacks (5–360 days) are averaged, so the signal is graded although each part is binary; each uses a trailing stop that is never lowered [S/A] — [PDF](https://concretumgroup.com/wp-content/uploads/2026/02/Catching-Crypto-Trends.pdf), [Trading Strategy docs](https://tradingstrategy.ai/docs/learn/trend-following.html). [COM]

### Inferences
- An ensemble of several binary lookbacks is a simple route to a quasi-continuous signal: exposure = average of the 0/1 signals.
- If the trend signal already exits, a separate ATR stop is partly redundant. It should be tested as an add-on (with/without) and kept only if it helps OOS.
- Fixed fractional sizing with an ATR stop (size = risk% × equity / (k × ATR)) is itself inverse-vol sizing at entry. The difference from vol targeting is whether size is updated during the trade; Carver's results favour updating.
- Candidate per-coin formula to test (synthesis, not from one study): w_i = min(cap, (σ_target / σ_i) × s_i / N), with s_i = mean of long-only trend signals in [0,1], σ_i = annualised daily vol (×√365), and no forced renormalisation, so cash builds when trends are weak.

### Gaps
- No direct head-to-head "continuous + buffer" vs "binary all-in + ATR stop" on crypto, net of costs, was found.
- Carver's Sharpe values for 1E1S/BV/FV, and the numbers in his 2020 post ["Do non binary forecasts work?"](https://qoppac.blogspot.com/2020/07/do-non-binary-forecasts-work.html), were not visible.
- No independent evidence found for a specific ATR multiple.

## Q3. Universe selection without survivorship bias, and how many coins add diversification

### Takeaway
Rebuild the universe point-in-time from trailing dollar volume, including coins that were later delisted: the bias is about 62% per year in equal-weighted portfolios. Diversification flattens quickly, with roughly 10–15 coins as the reported optimum, and one source finds altcoin trend barely works at all.

### Cited Findings
- Ammann, Burdorf, Liebi, Stöckl (3,904 coins, 2014–2021): survivorship/delisting bias 0.93% per year value-weighted, but **62.19% per year equal-weighted** (working paper, not refereed) [A] — [SSRN](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=4287573), [Univ. St. Gallen](https://alexandria.unisg.ch/entities/publication/ed11eb12-4cd1-4e08-b3a4-f577ad6e4a66).
- Same study: only about one in four coins existing in 2014 was still listed at end-2021; the size premium drops from 2.84% to 1.89% once delisted coins are included [S] — [Gimmer blog](https://blog.gimmer.com/2026/09/01/crypto-backtest-survivorship-bias-point-in-time-universe/). [COM]
- "Catching Crypto Trends" universe: survivorship-bias-free data aggregated across exchanges for 21,616 coins (Jan 2010–mid-Mar 2025); eligible = listed at least one year and median daily volume ≥ $2 million over the preceding 30 days; then a rotating portfolio of up to 20 most liquid coins, monthly rebalancing [S] — [CXO Advisory](https://www.cxoadvisory.com/technical-trading/crypto-asset-trend-following-strategies/). [COM]
- Its top-20 result: CAGR 18%, volatility 9%, Sharpe 1.57, max drawdown 11% (backtest, NET of 10 bps) [S] — [Trading Strategy docs](https://tradingstrategy.ai/docs/learn/trend-following.html); alpha 10.8% per year vs BTC, Sharpe above 1.5 net [A] — [RePEc](https://ideas.repec.org/p/chf/rpseri/rp2580.html). Sharpe stays around 1.5 across portfolio sizes [S] — [PDF](https://concretumgroup.com/wp-content/uploads/2026/02/Catching-Crypto-Trends.pdf). Note BTC alone gave 1.56: the 20 coins reduced drawdown (19% → 11%) and volatility, NOT raised Sharpe.
- Man AHL: starting from BTC and adding coins with equal risk allocation, risk-adjusted returns of trend peak at roughly 10–15 coins; breakout models need fewer (~10), moving-average models more. Average pairwise correlation over the last decade ≈0.6; costs and liquidity offset further gains (backtest; gross/net not clear) [S] — [Man Group](https://www.man.com/insights/in-crypto-we-trend). [COM]
- Correlations rise in crashes: six coins, average 0.54 in calm periods, 0.76 in the 2022 crash, 0.84 in a 2026 crash. Equal-weighted vol 72.6% vs 91.7% for the average single coin, but still 15.5 points ABOVE BTC alone (unreviewed project) [S] — [GitHub](https://github.com/aswanianilkumar33-ai/crypto-diversify-analyzer).
- Up to 46 coins: adding coins lowers average risk, not monotonically; randomly chosen coin portfolios perform about like BTC alone [S] — [arXiv 2304.02362](https://arxiv.org/html/2304.02362.pdf).
- Contradiction: altcoin time-series trend failed on Binance perps (top-50 long-only Sharpe 0.24–0.40; 909 perps none ≥0.50) [S] — [dimaquant](https://dimaquant.substack.com/p/trading-rob-carvers-ewmac-in-crypto), against Sharpe 1.57 in "Catching Crypto Trends". Different venue, period, signal and universe; unresolved.
- The cross-sectional crypto trend factor CTREND was reported as robust to costs — [JFQA](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/S0022109024000747) — but a Nov 2026 re-examination says performance gains depend materially on implementation and sample composition [A] — [arXiv 2611.01951](https://arxiv.org/abs/2611.01951). A summary adds that alpha turns insignificant after fixing use of future information [S] — [ML-Quant](https://www.ml-quant.com/papers/arxiv/).

### Inferences
- Diversification arithmetic (own calculation, equal vol and equal pairwise correlation ρ): portfolio vol / single-coin vol = √(ρ + (1−ρ)/N).

| N coins | ρ = 0.6 | ρ = 0.8 (crash) |
|---|---|---|
| 1 | 1.00 | 1.00 |
| 5 | 0.82 | 0.92 |
| 10 | 0.80 | 0.91 |
| 20 | 0.79 | 0.90 |
| unlimited | 0.77 | 0.89 |

  Most of the benefit is reached by ~5 coins; going from 10 to 20 adds about 1–2%. This fits Man AHL's flat optimum.
- Practical rule to test: on the first day of each month use only data up to the previous day; exclude stablecoins, wrapped/staked and leveraged tokens; require ≥365 days of history and a minimum 30-day median dollar volume; take the top 10 (sensitivity: 5/15/20). Include dead coins, and book a delisting at the last tradable price or worse.
- A backtest on "today's top coins" is invalid evidence. With equal or equal-risk weights the bot is exposed to the large (62%) version of the bias, not the 0.93% version, though restricting to very liquid coins should make it smaller.
- Because the altcoin evidence conflicts, BTC-only (or BTC+ETH) must be a mandatory benchmark for any multi-coin version.

### Gaps
- No measured survivorship bias specifically for a liquid top-10/20 universe was found.
- Exact universe rules and delisting treatment in "Catching Crypto Trends" should be read in the PDF.
- Monthly vs weekly/quarterly reselection: no comparison found.

## Q4. What turnover and cost savings do rebalancing buffers give?

### Takeaway
Buffers reliably cut turnover (about 25% to more than 75% depending on strategy speed) but change Sharpe only slightly when costs are low. They matter most for small accounts, high fees or daily rebalancing.

### Cited Findings
- "Catching Crypto Trends": rebalance only if target and current allocation differ by more than 20%; applied only to vol-driven rebalancing, not to entries/exits [A/S] — [PDF](https://concretumgroup.com/wp-content/uploads/2026/02/Catching-Crypto-Trends.pdf). Recovers about 1% per year at 50 bps costs (backtest) [S] — [Trading Strategy docs](https://tradingstrategy.ai/docs/learn/trend-following.html). [COM]
- Same study, cost sensitivity: the 5-day model's CAGR falls from 34% to 18% at 50 bps [S] — [Trading Strategy docs](https://tradingstrategy.ai/docs/learn/trend-following.html). Fast signals are the most cost-sensitive.
- BTC EWMAC with Carver's buffer: turnover 9.0x → 6.8x per year (−24%) with a small Sharpe gain (backtest, net of 5 bps/side) [S] — [dimaquant](https://dimaquant.substack.com/p/trading-rob-carvers-ewmac-in-crypto).
- Carver's rule: buffer = 10% (fraction 0.1) around the target; trade only outside the band [S] — [QuantConnect](https://www.quantconnect.com/research/15875/futures-fast-trend-following-with-trend-strength/). Trading costs should not exceed one third of a conservative pre-cost Sharpe estimate [S] — [Carver 2020](https://qoppac.blogspot.com/2020/04/how-fast-should-we-trade.html). [COM]
- **Contradicting:** in QuantConnect's re-creation of a fast trend strategy the buffer cut trades 738 → 607 and fees $5,608 → $4,725 (−16%), but Sharpe was slightly LOWER with the buffer (0.294 vs 0.301). A second re-creation: 0.193 with vs 0.225 without (backtests, net) [S] — [strategy 8](https://www.quantconnect.com/research/15875/futures-fast-trend-following-with-trend-strength/), [strategy 12](https://www.quantconnect.com/research/15959/adjusted-trend-on-futures/p0). [COM]
- NBIM 2018 (stock/bond portfolio): 6-percentage-point band saves about 60% of rebalancing costs (~3 bps/yr) vs continuous rebalancing. Trading only to the band EDGE rather than to target lowers turnover from ~3% to ~1.5% per year [A] — [NBIM](https://www.nbim.no/contentassets/8cb41f89dce345f5a6a295238f7872fb/no-trade-band-rebalancing-rules-expected-returns-and-transaction-costs.pdf).
- Growth/value ETF rotation: at daily frequency the band raised Sharpe in 7 of 7 cases and cut median half-turnover from 129 to 30 (−77%); at monthly frequency it added little [A] — [MDPI](https://www.mdpi.com/2227-9091/14/11/262). IS/OOS not visible.
- Robot Wealth example (risk premia ETFs): wider buffer raised after-cost Sharpe from ~0.7 to ~0.9 and cut turnover from ~50% to ~5% per year (backtest, net; buffer picked on the same data) [S] — [Robot Wealth](https://robotwealth.com/reduce-trading-costs-and-boost-profits-with-the-no-trade-region-strategy/). [COM: sells courses]

### Inferences
- Worked example (own calculation): 9.0x → 6.8x turnover saves 2.2 × cost. At 10 bps per unit traded that is 0.22% per year, at 25 bps 0.55%, at 50 bps 1.1%. The last is consistent with the "about 1% at 50 bps" above. Buffers are a modest but nearly free gain, not a source of alpha.
- Suggested test grid: buffer 0%, 10%, 20%, 30% of target position; trade to band edge vs to target; signal exits (target = 0) always executed in full. Choose a broad plateau, not the single best value.
- For a small (~€1,000) account the exchange minimum order size acts as an additional natural buffer and must be modelled.

### Gaps
- No peer-reviewed crypto study isolating the buffer effect was found.
- Whether "20%" in "Catching Crypto Trends" is relative to the target or in percentage points of capital is not unambiguous in the excerpts; check the PDF.
- Baseline turnover of the "Catching Crypto Trends" top-20 portfolio was not visible.
