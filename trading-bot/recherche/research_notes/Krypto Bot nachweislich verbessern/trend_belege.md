# Evidence for long-only trend-following and time-series momentum in crypto (as of 26 Dec 2026)

**READ FIRST: how these numbers were obtained**
- The session's network policy blocked arXiv, Concretum, Grayscale, Man, Monash, JFQA, AUT, Zenodo and Enigma. **None of the academic papers was read in full text.** Their numbers come from extracts returned by the search tool.
- Tag **[S]** = number seen only in a search extract. Check it in the original before quoting it as fact.
- Tag **[P]** = page itself was read (GitHub only).
- IS = in-sample / full sample. OOS = data not used to choose the rule. "Net" = after costs.
- GitHub projects and blogs are not peer-reviewed. They are used because they are the only sources found with explicit 2021-2026 hold-outs.

## 1. Which speeds and signal blends are supported by several independent studies? Is 4h SMA 20/50 too fast?

### Takeaway
Best supported is a slow, daily-close, long-or-cash rule that averages several lookbacks (about 20 to 250 days) and sizes by volatility. Its benefit is a smaller drawdown, not a higher return than holding. 4h SMA 20/50 (3.3 vs 8.3 days) is at the fast, fee-sensitive end. No source proves it cannot work, but none found supports it robustly OOS after costs.

### Cited Findings

**A. Multi-speed ensembles (precise rules)**

- **Donchian "Combo", Zarattini/Pagani/Barbon 2025 [S]**. Commercial interest: Concretum is a research and trading firm.
  - Signal: nine long-only Donchian models on daily closes, lookbacks 5, 10, 20, 30, 60, 90, 150, 250, 360 days, averaged with equal weights. Enter on a channel breakout. — [Concretum PDF](https://concretumgroup.com/wp-content/uploads/2026/02/Catching-Crypto-Trends.pdf)
  - Exit: the initial trailing stop is the channel midpoint at entry. It never moves down. Exit when a *close* is below it. — [Concretum PDF](https://concretumgroup.com/wp-content/uploads/2026/02/Catching-Crypto-Trends.pdf)
  - Size: 25% volatility target. — [CXO Advisory](https://www.cxoadvisory.com/technical-trading/crypto-asset-trend-following-strategies/). The diversified version uses 10 bps costs and a 20% rebalance threshold. — [Concretum PDF](https://concretumgroup.com/wp-content/uploads/2026/02/Catching-Crypto-Trends.pdf)
  - BTC only, Jan 2015-Mar 2025, full sample (IS): Sharpe about 1.58 (the summary page says 1.56), max drawdown 19%, alpha 14%. — [Concretum PDF](https://concretumgroup.com/wp-content/uploads/2026/02/Catching-Crypto-Trends.pdf), [Concretum page](https://concretumgroup.com/catching-crypto-trends-a-tactical-approach-for-bitcoin-and-altcoins/)
  - Top-20 rotation, same period, net, full sample (IS): Sharpe above 1.5 (1.57 in summaries), CAGR 18%, max drawdown 11%, alpha 10.8% vs BTC. — [SSRN](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=5209907), [CXO Advisory](https://www.cxoadvisory.com/technical-trading/crypto-asset-trend-following-strategies/)

- **Independent hold-out of the same idea [P]**: nine breakout lookbacks, top-10 coins, volatility sizing, 2022-2026. CAGR +4.5%, Sharpe 0.62, max drawdown -11.9%. Holding BTC: +13.3%, 0.50, -67%. About 90% cash on average. Author's verdict: NO-GO on return. The page does not state the cost model for this specific test. — [nidhalom/sandbox-research](https://github.com/nidhalom/sandbox-research)

- **Eight-signal BTC ensemble, Putri & Sanjaya 2026 [S]**
  - Members confirmed: close above SMA(n) for n = 50, 100, 200; sign of trailing return for L = 63, 126, 252 days. The remaining two were not visible. Size: 50% volatility target on trailing 30-day volatility, capped at 2x (so it uses leverage). — [Enigma in Economics](https://enigma.or.id/index.php/economy/article/download/133/208/)
  - Costs 15 bps per side plus funding. Strict split: design 2013-2018, validation 2019-2021, untouched test 2022-2026. — [Enigma in Economics](https://enigma.or.id/index.php/economy/article/download/133/208/)
  - Full sample, net: Sharpe 1.57 vs 1.21 for holding, max drawdown -44% vs -86%. — [Enigma in Economics](https://enigma.or.id/index.php/economy/article/download/133/208/)
  - **OOS 2022-2026, net: +15.7% vs +7.7% p.a., Sharpe 0.60 vs 0.40, max drawdown -38.2% vs -67.0%.** Alpha -3.6%, not different from zero. Probabilistic Sharpe about 0.59 (weak). 2025: -16.5% vs -6.3%. — [Enigma in Economics](https://enigma.or.id/index.php/economy/article/download/133/208/)
  - An over-parameterised rival framework collapsed OOS: about 0.8% p.a., Sharpe about 0.55. — [Enigma in Economics](https://enigma.or.id/index.php/economy/article/download/133/208/)

- **Four-lookback time-series momentum, bot-written pull request [P]**
  - Score = mean sign of 20, 60, 120, 250-day returns, negatives set to 0. Weight = score x 10% / 60-day volatility, cap 2x. Trade next day. 14 coins, selection method not explained. — [aegis PR 34](https://github.com/VadimChudin/aegis/pull/34)
  - 2018-01 to 2026-09, 0.10% per unit turnover, no IS/OOS split: CAGR 17.3%, Sharpe 1.27, max drawdown -18.5%. At 4x costs: Sharpe 1.05. BTC only: 7.4%, 1.23, -6.2%. BTC+ETH holding: 22.9%, 0.65, -87.9%. **2025-26 was "flat".** — [aegis PR 34](https://github.com/VadimChudin/aegis/pull/34)

- **BTC multi-lookback ensemble, volatility-targeted, max 1x [P]**: OOS expanding windows, 25 bps per side plus slippage. CAGR 28.0% vs 44.0% holding, Sharpe 1.00 vs 0.91, max drawdown -33.6% vs -76.7%. The Sharpe difference is not significant, so it failed its pre-registered criterion. Lookbacks are not on the page. — [crypto-trend-research](https://github.com/creditcomebackclub/crypto-trend-research)

- **SMA 20/50/100 vote plus 3xATR trailing stop [P]**: average of sign(close - SMA(n)), 20% volatility target, no leverage, daily, Jan 2021-Sep 2026, net.
  - Point-in-time top 10, walk-forward tuned: CAGR +1.8%, Sharpe 0.19, max drawdown -39.1%. Fixed defaults: +1.3%, 0.17, -30.1%. — [nidhalom/sandbox-research](https://github.com/nidhalom/sandbox-research)
  - BTC+ETH only, pre-registered: +2.9%, 0.28, -25%. Holding BTC: +20.3%, 0.61, -76.6%. — [nidhalom/sandbox-research](https://github.com/nidhalom/sandbox-research)

**B. Single moving averages and crossovers**

- **20d/100d crossover (Grayscale) [S]**. Commercial interest: sells Bitcoin products. Long when 20d MA is above 100d MA. 2012-2023, IS: 116% p.a., Sharpe 1.7 vs 110% and 1.3 for holding. 50-day MA rule: Sharpe 1.9 vs 1.3. No cost treatment found in the extracts. Grayscale itself says the crossover is more sensitive to the lookback; best short leg about 10-30 days. — [Grayscale Research](https://research.grayscale.com/reports/the-trend-is-your-friend-managing-bitcoins-volatility-with-momentum-signals)
- **Close above SMA 20/65/150/200 days (Le & Ruthbah, Monash) [S]**. BTC, ETH and a large-cap index to Jan 2023. BTC with SMA20: gross Sharpe 1.68, net 1.25 (cost level behind the 1.25 not visible; they test 0.1%, 0.25%, 0.5%). — [CXO Advisory](https://www.cxoadvisory.com/technical-trading/applying-simple-trend-following-rules-to-cryptocurrencies/). Shorter lookbacks give a high Sharpe, but costs from frequent trading may cut the profit. — [Monash](https://www.monash.edu/business/mcfs/our-research/all-projects/investment-strategy/trend-following-strategies-for-crypto-investors)
- **Price/MA ratios, 5 to 100 days (Detzel et al. 2021) [S]**: forecast daily BTC returns IS and OOS. Net Sharpe figures not found. — [Financial Management](https://onlinelibrary.wiley.com/doi/abs/10.1111/fima.12310), [ResearchGate](https://www.researchgate.net/publication/323324259_Bitcoin_Predictability_and_Profitability_via_Technical_Analysis)
- **Close above SMA, BTC 2019-2026, 0.1% per side, no clean OOS [P]** — [btc-predictor #181](https://github.com/cuauhtemocbe/btc-predictor/issues/181)

  | Rule | CAGR | Sharpe | Max DD | Trades |
  |---|---|---|---|---|
  | Hold | 48.9% | 0.96 | -77% | 1 |
  | SMA50 | 62.9% | 1.34 | -58% | 151 |
  | SMA100 | 55.2% | 1.22 | -39% | 99 |
  | SMA200 | 37.2% | 0.93 | -64% | 61 |

- **34 MA pairs, BTC daily, 0.1% per trade [P]**: MA5/MA100 won in training (to May 2023), Sharpe 1.55 vs 1.16.
  - **OOS May 2023-Oct 2026: Sharpe 0.83 vs 0.78 for holding, return 151% vs 182%, max drawdown -27.5% vs -53.1%.** — [btc-ma-backtest](https://github.com/whoistorres/btc-ma-backtest)
  - Rank correlation training to test: 0.09, so past best settings said almost nothing about future best settings. — [btc-ma-backtest](https://github.com/whoistorres/btc-ma-backtest)
  - Yearly re-optimised walk-forward: Sharpe 0.86, versus 1.01 for a fixed BTC/cash mix of equal exposure and 0.72 for holding. — [btc-ma-backtest](https://github.com/whoistorres/btc-ma-backtest)

**C. Pure time-series momentum**

- **28-day lookback, 5-day hold, market portfolio (Han/Kang/Ryu) [S]**: best time-series setting in the working paper. An extract shows Sharpe 1.51 vs 0.84 for the market, but does not explicitly tie 1.51 to this setting. Long-only beats holding with higher Sharpe and lower drawdown. The best setting was picked on the same sample (IS); cost level not visible. — [Working paper](https://acfr.aut.ac.nz/__data/assets/pdf_file/0009/918729/Time_Series_and_Cross_Sectional_Momentum_in_the_Cryptocurrency_Market_with_IA.pdf). Published version: Review of Asset Pricing Studies 2026. — [OUP](https://academic.oup.com/raps/advance-article-abstract/doi/10.1093/rapstu/raag011/8914819?redirectedFrom=fulltext)
- **30-day BTC momentum, single-author blog [S]**: OOS from 2022 Sharpe 0.62 vs 0.39 for holding, max drawdown -52% vs -67%. At 40 bp costs the advantage is gone (0.38 vs 0.39). — [The Bitcoin Century](https://thebitcoincentury.substack.com/p/can-30-days-of-momentum-improve-the)
- **Palazzi 2025, Journal of Futures Markets [S]**: best BTC window 125-230 days; performance declines beyond 12 months. IS/OOS status not visible. — [Wiley](https://onlinelibrary.wiley.com/doi/full/10.1002/fut.70018)

**D. Cross-sectional momentum (buy the strongest coins): weak**

- Time-series evidence is "strong", cross-sectional "almost nonexistent". With daily mark-to-market many cross-sectional portfolios are liquidated, and those with significant mean returns often lose money [S]. — [Han/Kang/Ryu, SSRN](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=4675565)
- Point-in-time top-20 momentum, OOS, 25 bps per side: CAGR -27.9%, Sharpe 0.15, max drawdown -98.7% [P]. — [crypto-trend-research](https://github.com/creditcomebackclub/crypto-trend-research)

**E. Speed and fees: how fast is 4h SMA 20/50?**

- Zarattini's *single* BTC models, full sample to Mar 2025 (IS): Sharpe about 1.66 (5-day), 1.55 (10-day), falling to about 0.99 (150-day) [S, garbled table]. **This is counter-evidence: fast was best over the full history.** But at 50 bps the 5-day model's CAGR falls from 34% to 18%, while slow models suffer less. — [Concretum PDF](https://concretumgroup.com/wp-content/uploads/2026/02/Catching-Crypto-Trends.pdf)
- **4h EMA 20/50, long and short, median of about 30 markets [S]**, vendor blog: about +0.9% p.a. without costs, about -3.2% p.a. with 0.1% cost. The extract describes the 0.1% as "per round trip"; per-side is unclear. OOS Jan 2025-Nov 2026 the default 20/50 made +14.6% p.a., but including shorts, in a period when holding lost. Not a long-only result. — [IQtrend](https://iqtrend.com/blog/how-to-backtest-a-trading-strategy/)
- Walk-forward on BTC and SOL [S], blog: 4h edge "thin to zero", 1h uniformly negative at retail fees. — [Tradoki](https://blog.tradoki.com/posts/timeframe-ladder-backtest-data)
- Re-run on Jan 2023-Oct 2026 [S], platform vendor: slow rules lost 0.15-0.2 of Sharpe to costs; fast rules did not hold up. — [TradeStaq on DEV](https://dev.to/oluomotoso/we-re-ran-21-published-crypto-trading-results-slow-trend-cut-drawdown-not-return-3h69)
- Man Group, multi-asset not crypto [S]: slower trend had the better Sharpe, faster the better risk protection; costs hit fast systems more. — [Man](https://www.man.com/insights/need-for-speed-trend-following)

### Inferences
- **Own calculation, not a source** (driftless random walk, 60% volatility; real trending prices cross less often):

  | Rule | Trades (sides) per year | Fee drag at 0.1% per side |
  |---|---|---|
  | 4h SMA 20/50 | about 49 | about 4.9% p.a. |
  | Daily close vs SMA50 | about 28 | about 2.9% p.a. |
  | Daily close vs SMA100 | about 20 | about 2.0% p.a. |
  | Daily SMA 20/50 | about 8 | about 0.8% p.a. |
  | Daily SMA 20/100 | about 5 | about 0.5% p.a. |

  The drag applies to capital fully invested in the signal. Against OOS returns of roughly 3-16% p.a. for vol-sized rules, 5 points of fees is material.
- The honest planning figure for a new long-only trend rule is an OOS Sharpe of about 0.2-0.9, not the 1.5+ in headlines.
- Two candidates worth testing, both daily and with parameters fixed in advance:
  1. **Vote ensemble:** share of {close > SMA50, close > SMA100, close > SMA200, 63-day return > 0, 126-day > 0, 252-day > 0} that is true, times min(1, target volatility / 30-day volatility). Long or cash. This is Putri & Sanjaya's visible part, without leverage.
  2. **Donchian Combo** exactly as in Zarattini et al. (above).
- Choose neither by picking the best past setting: the 0.09 rank correlation argues for averaging speeds.
- Compare any candidate with a fixed BTC/cash mix of the same average exposure, not only with full buy-and-hold.

### Gaps
- No academic study found that tests 4h SMA 20/50 long-only on BTC, ETH and SOL net of 0.1% per side. It must be tested on own data.
- The last two of the eight Putri/Sanjaya signals, and Zarattini's full per-lookback table, were not readable.
- No reliable SOL-only trend result found.

## 2. Which papers test on data after their own publication, or on delisted coins?

### Takeaway
No academic paper found reports a clean test on data after its own publication. The nearest substitutes are third-party re-runs, and they show clearly lower Sharpe ratios. Survivorship-free results are far worse than naive ones.

### Cited Findings
- **Third-party re-run of 21 published results, one cost model, Jan 2023-Oct 2026, net [S]**. Commercial interest: trading-platform vendor. — [TradeStaq on DEV](https://dev.to/oluomotoso/we-re-ran-21-published-crypto-trading-results-slow-trend-cut-drawdown-not-return-3h69)

  | Rule | Published Sharpe | Re-run Sharpe | Re-run max DD |
  |---|---|---|---|
  | BTC 50-day MA (Grayscale) | 1.9 | 1.26 | -29% |
  | BTC Donchian ensemble | 1.56 | 0.75 | -17% |
  | Top-20 Donchian rotation | above 1.5 | 0.89 | not visible |
  | Volume-weighted momentum (Huang et al.) | 2.17 | -0.02 / -0.11 | not visible |
  | Holding BTC | n/a | 1.14 | -53% |

  Largest advantage over holding: +0.27 Sharpe, standard error 0.39, so not significant. Grayscale's note is from Aug 2023, so its re-run is mostly post-publication. Zarattini's sample ended Mar 2025, so its re-run overlaps the original.
- **Survivorship, claimed [S]**: Zarattini et al. describe their data as survivorship-bias-free, covering all coins traded since 2015. — [Concretum PDF](https://concretumgroup.com/wp-content/uploads/2026/02/Catching-Crypto-Trends.pdf)
- **Survivorship, size of the effect [P]**: point-in-time top 10 out of 757 Binance pairs including delisted coins gave about +2% p.a.; a naive version without the correction showed about **+33% p.a.** — [nidhalom/sandbox-research](https://github.com/nidhalom/sandbox-research)
- **CTREND (JFQA 2025) [S]**: machine-learning factor, more than 3,000 coins, claims to survive costs and to work in large coins. — [Cambridge](https://www.cambridge.org/core/journals/journal-of-financial-and-quantitative-analysis/article/trend-factor-for-the-cross-section-of-cryptocurrency-returns/4C1509ACBA33D5DCAF0AC24379148178)
- **CTREND re-audit, Nov 2026 preprint [S]**: finds problems in information timing, indicator construction, forecast coverage and return accounting. Gross Sharpe falls from 2.08 to 1.48 after the timing correction and to **0.01** after all corrections; about 1.21 if one coin with extreme short losses (INNBCL) is excluded. Same 337 weeks, so not new data. — [arXiv 2611.01951](https://arxiv.org/abs/2611.01951)
- Grobys & Sandretto [S]: momentum is not evident in coins that survived; profitable only after trimming, and highly sample-dependent. — [Paper](https://iris.unito.it/retrieve/f41aebe6-ee86-4e5e-b065-e85c3e38cb3b/1-s2.0-S1544612326001339-main%20(1).pdf)

### Inferences
- CTREND is unsuitable here: long-short, thousands of coins, machine learning, and contested by the re-audit.
- A backtest on today's popular coins (including SOL) is biased upwards, because the coins were chosen knowing they survived. BTC and ETH suffer least.

### Gaps
- How Han/Kang/Ryu treat delisted coins could not be read.
- The TradeStaq full table was not readable, and it is not established whether original code was used.

## 3. Is there evidence of decay in 2022-2026?

### Takeaway
Yes for performance levels: nearly every source shows much lower Sharpe after 2021-22. Whether the *edge* over holding has decayed is not statistically settled, because Bitcoin itself also trended less and the samples are short.

### Cited Findings
- BTC eight-signal ensemble: Sharpe 1.57 full sample, 0.60 in 2022-2026 OOS net. The authors say 2013-2017 inflates the full-sample figure [S]. — [Enigma in Economics](https://enigma.or.id/index.php/economy/article/download/133/208/)
- 30-day BTC momentum: Sharpe 1.66 before, 0.62 after 2021. The author attributes most of this to Bitcoin trending less [S]. — [The Bitcoin Century](https://thebitcoincentury.substack.com/p/can-30-days-of-momentum-improve-the)
- MA5/MA100 Sharpe advantage over holding: +0.39 in training, +0.05 in test. Every bootstrap interval includes zero [P]. — [btc-ma-backtest](https://github.com/whoistorres/btc-ma-backtest)
- Volatility-targeted BTC/ETH trend, 0.40% fee plus 10 bp slippage per side: development 2018-22 Sharpe 0.69 vs 0.62 for BTC; hold-out Jan 2023-Oct 2026 0.53 vs 1.10, CAGR 6.2% vs 49.5%, max drawdown -16% vs -53% [P]. — [quant-desk PR 2](https://github.com/marianbt554/quant-desk/pull/2)
- **Contrary evidence**: a preprint finds Sharpe *rose* from 0.82 before to 1.22 after the US spot Bitcoin ETFs, return 18.0% to 28.6%, but the difference is not significant (p = 0.58) [S]. — [Zenodo](https://zenodo.org/records/19671502)
- **Contrary evidence**: BTC/ETH 20-hour breakout with filters, long-only, 1h candles, fees included, OOS Sharpe by year: 2021 1.68, 2022 0.54, 2023 0.61, 2024 0.81, 2025 1.76; worst drawdown 17%. Independent author, thresholds not disclosed, slippage not stated [P]. — [systematic-momentum-research](https://github.com/henryhlx/systematic-momentum-research)
- 2025 was poor for the slow ensembles: -16.5% (Putri & Sanjaya) [S]; "flat" 2025-26 (aegis) [P]. — [Enigma in Economics](https://enigma.or.id/index.php/economy/article/download/133/208/), [aegis PR 34](https://github.com/VadimChudin/aegis/pull/34)

### Inferences
- Trend rules helped most in the 2022 crash and lagged in the 2023-24 rally. A few months of paper trading cannot separate skill from luck: even 3-4 years gave standard errors of about 0.4 Sharpe.

### Gaps
- No peer-reviewed decay test covering 2022-2026 for long-only crypto trend was found.

## 4. What do studies say about stop-losses added to trend rules?

### Takeaway
No rigorous study was found that adds a fixed stop to a long-only MA or time-series momentum rule and compares with/without. Studies that favour stops concern cross-sectional or long-short momentum. The best-documented approach makes the exit part of the signal (Donchian midpoint, checked on the close).

### Cited Findings
- **For [S]:** Sadaqat & Butt 2023, 147 coins, Jan 2015-Jun 2022: a stop at 30% within the month on winner and loser portfolios gave higher returns, Sharpe and alpha than plain momentum, at several thresholds. But this is *cross-sectional long-short* momentum whose plain version lost 8.02% per month. No cost analysis found. — [ScienceDirect](https://www.sciencedirect.com/science/article/abs/pii/S2214635023000473), [PDF copy](https://bibliotecadigital.bcb.gob.bo/xmlui/bitstream/handle/123456789/1933/Stop-loss-rules-and-momentum-payoffs-in_2023_Journal-of-Behavioral-and-Exper.pdf?sequence=49&isAllowed=y)
- **For [S]:** AdaptiveTrend 2026 preprint, 6h candles, 150+ perpetuals, 70/30 long-short, OOS 2022-2024 at 4 bps fee plus slippage and funding: Sharpe 2.41 and max drawdown -12.7% with a dynamic trailing stop, 1.68 and -22.4% without. — [arXiv 2602.11708](https://arxiv.org/pdf/2602.11708). Caution: a developer reports that the paper does not publish its lookbacks or thresholds, so it cannot be replicated [P]. — [tas-workers PR 42](https://github.com/intoApex/tas-workers/pull/42)
- **Sceptical [S]:** risk-managing crypto momentum (volatility scaling, not stops) does not significantly change its tail risk. — [Grobys et al. 2025](https://link.springer.com/article/10.1007/s11408-025-00474-9)
- **Sceptical [P]:** the SMA 20/50/100 vote *with* 3xATR trailing stops reached only Sharpe 0.17-0.28 OOS. No version without stops was published, so the stop's own effect is unknown. In the 10 Oct 2025 crash, lows were 12-57% below the stop prices, so backtests that assume a fill at the stop are too optimistic. — [nidhalom/sandbox-research](https://github.com/nidhalom/sandbox-research)
- **Built into the signal [S]:** Donchian midpoint trailing stop, evaluated on the close. — [Concretum PDF](https://concretumgroup.com/wp-content/uploads/2026/02/Catching-Crypto-Trends.pdf)

### Inferences
- Do not add a tight fixed stop on the strength of the literature; it does not cover this case. Volatility sizing plus signal-based exits is the documented alternative. A wide emergency stop is insurance against outages, not a source of return.
- Any stop should be tested with/without on own data, with fills worse than the stop price.

### Gaps
- No with/without stop comparison for long-only BTC/ETH/SOL trend rules at 0.1% fee found.
