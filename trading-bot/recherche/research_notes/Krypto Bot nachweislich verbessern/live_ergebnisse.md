# Live results of automated crypto/retail trading bots, LLM trading agents and systematic crypto funds (as of 26 Dec 2026)

**How to read the evidence labels**
- [LIVE] = real money. [PAPER-FWD] = simulated money on live, unseen data. [BACKTEST] = historical replay. [SURVEY] = statistics on many real accounts or papers.
- [COMM] = the source has a commercial interest.
- **Access limit:** in this session page fetches worked only for GitHub. arXiv, traderank.ai and 1token.tech failed to resolve, and other hosts were then not tried. Items marked (page read) were fetched, but through a tool that summarises the page. **Every other item comes from search-result extracts of the linked page, not from reading the full document.** Check a number at the link before quoting it as exact.

## Are there any audited or independently tracked multi-year live records of an open-source crypto trend bot? What did they return versus holding BTC?

### Takeaway
None was found for freqtrade, NostalgiaForInfinity, Jesse, Hummingbot or OctoBot. The best public live proxy is the regulated long/flat ETF BITC (10/20-day EMA). Since its switch to trend following it has lost far less than BTC in total, but it lagged BTC by 14 points in the choppy year 2025 and is itself still negative.

### Cited Findings

**Open-source bots**
- The NostalgiaForInfinity README contains no live results and no link to live tracking. It refers only to backtests in commit comments (page read) — [NFI README](https://raw.githubusercontent.com/iterativv/NostalgiaForInfinity/main/README.md)
- A widely shared NFI result ("96% winners, +298% in 5 years", 27 coins) is a [BACKTEST], not live — [YouTube](https://www.youtube.com/watch?v=wMDPFEJJq2Y)
- Jesse's homepage describes its own figures as hypothetical backtest output [COMM] — [jesse.trade](https://jesse.trade/)
- OctoBot's repository describes demo and live modes; the search extract showed no performance figures [COMM] — [OctoBot](https://github.com/drakkar-software/octobot)
- Freqtrade's docs: "backtesting will never replace running a strategy in dry-run mode", and "only forward-testing (dry-mode) can really confirm a strategy" (page read) — [freqtrade backtesting docs](https://raw.githubusercontent.com/freqtrade/freqtrade/develop/docs/backtesting.md)

**Regulated trend ETFs [LIVE] [COMM: issuer reports, but audited fund filings]**
- BITC (Bitwise) was converted from long-only to long/flat, announced 3 Dec 2024. It holds bitcoin futures or 100% US Treasuries depending on bitcoin's 10- and 20-day EMA. **Returns before that date are not a trend-following record** — [Bitwise press release](https://bitwiseinvestments.com/newsroom/bitwise-debuts-momentum-based-trendwise-strategies-in-three-crypto-futures-etfs)
- BITC in 2025 (first full trend year): **-20.56%**, 14.00 points worse than spot BTC. The report blames mainly choppy, downward price action — [Bitwise annual shareholder report 2025](https://s3.us-east-1.amazonaws.com/static.bitwiseinvestments.com/shareholder-reports/Bitwise-BITC-Annual-Shareholder-Report-2025.pdf), [SEC N-CSR](https://www.sec.gov/Archives/edgar/data/1928561/000119312526098141/d87694dncsr.htm)
- BITC in 2026: **+3.70% year to date** as of 22 Dec 2026; net assets $13.2M; expense ratio 0.88% — [Yahoo Finance](https://finance.yahoo.com/quote/BITC/)
- BTC reference prices: about $93,429 at end-2024 and $87,509 at end-2025 — [StatMuse](https://www.statmuse.com/money/ask/bitcoin-price-from-2020-to-now); another source gives $88,225 for 31 Dec 2025 — [Coinranking](https://coinranking.com/coin/HfZBUhoRE+btci0-btcio/historical-data); about $47,084 on 23 Dec 2026, an intraday snapshot — [BBN Times](https://www.bbntimes.com/financial/bitcoin-price-today-btc-47000-christmas-options-expiry)
- BTRN (Global X, CoinDesk Bitcoin Trend Indicator, launched 20 Mar 2024) was **ordered liquidated on 16 Sep 2026**, with trading ending 16 Oct 2026, because assets were too small to grow. Net assets were only $0.74M — [Global X liquidation notice](https://www.morningstar.com/news/business-wire/20260916525784/global-x-announces-fund-liquidations), [Global X fund page](https://www.globalxetfs.com/funds/btrn)
- BTRN returns are inconsistent across extracts. As of 30 Jun 2026: 1 year -19.00%, since inception -0.81% — [Global X](https://www.globalxetfs.com/funds/btrn). As of 30 Sep 2026: -1.2% YTD, -9.9% 1 year, +3.5% since inception — [search extract, US News page](https://money.usnews.com/funds/etfs/digital-assets/global-x-bitcoin-trend-strategy-etf/btrn) (which page in the result set carried this table was not confirmed). As of 31 Dec 2025: 1 year +4.81%, since inception +5.41% before tax — [prospectus](https://assets.globalxetfs.com/funds/documents/btrn/prospectus-regulatory/Summary-Prospectus_BTRN.pdf); another extract of that prospectus showed a garbled 17.88%.

**Crypto quant funds [LIVE, self-reported by managers or custody platforms]**
- 2024, Galaxy VisionTrack: Quant Directional about +53.7%, Fundamental +40.4%, Market Neutral +18.5%, Composite +40%. The article's headline is that the funds "failed to top Bitcoin" — [Bloomberg via BNN](https://www.bnnbloomberg.ca/markets/crypto/2025/01/15/crypto-hedge-funds-had-great-2024-but-failed-to-top-bitcoin/). A different source gives the 2024 Composite as +52.9%; unresolved — [3iQ](https://blog.3iq.io/news-insights/crypto-hedge-funds-are-outperforming-traditional-hedge-funds) [COMM]
- First half of 2025, VisionTrack: Composite -6.36%, Fundamental -13.74%, Market Neutral +5.05%, Quantitative +0.26% — [The Block](https://www.theblock.co/newsletters/the-funding/2025-07-27-why-crypto-liquid-funds-are-underperforming-in-a-bullish-market-364334)
- 1Token Directional index in 2026: June +2.54%, July -3.74%, August +15.19%, September +1.45%, October -1.98%, November -2.13% (23 books with usable NAV in November) [COMM] — [Jun/Jul](https://blog.1token.tech/crypto-quant-strategy-index-xiv-june-july-2026/), [Aug/Sep](https://blog.1token.tech/crypto-quant-strategy-index-xv-august-september-2026/), [Oct](https://blog.1token.tech/crypto-quant-strategy-index-xvi-october-2026/), [Nov](https://blog.1token.tech/crypto-quant-strategy-index-xvii-november-2026/)

**Retail and copy trading [SURVEY of real accounts]**
- India (SEBI): 87.7% of individual equity-derivatives traders lost money in FY26 (FY25: 90.9%). Net losses were Rs 91,685 crore. About 4.4 lakh (440,000) traders were profitable gross but loss-making after transaction costs — [Finnovate on SEBI](https://www.finnovate.in/learn/blog/sebi-fno-trader-losses-fy26-individual-derivatives), [Univest](https://univest.in/blogs/sebi-fno-study-retail-traders-losses)
- Brazil: only 1.1% of the day traders studied earned more than the minimum wage, with no evidence of learning by doing — [Chague/De-Losso/Giovannetti](https://repositorioslatinoamericanos.uchile.cl/handle/2250/5040005?show=full)
- EU CFDs: ESMA in 2018 cited 74–89% of retail accounts losing money. This was seen only via a secondary site — [daytrading.com](https://www.daytrading.com/trust-rating/marketing-vs-statistics)
- Copy trading: a 90-day vendor analysis of about 100,000 crypto outcomes found 48.48% of followers profitable although most lead traders were. A reviewer calls it unverified and self-reported, so evidence is weak [COMM] — [Cryptohopper](https://www.cryptohopper.com/blog/copy-trading-compared-3-approaches-honest-trade-offs-13371)

### Inferences
- **Own calculation:** BITC from end-2024 to 22 Dec 2026 = 0.7944 × 1.037 - 1 ≈ **-17.6%**, versus BTC of about **-49.6%** (93,429 → 47,084). In 2026 alone: BITC +3.7% versus BTC about -46%. End dates differ by one day and the BTC price is a snapshot.
- Trend following on BTC has therefore worked live as loss limitation, not as reliable profit. One full bear year and one choppy year is a small sample, for one parameter set.
- A bot slightly below its starting capital after about six weeks is within what a real trend product showed for a whole year. It neither confirms nor refutes the strategy.
- Judge a trend bot against BTC and against cash, over at least one full up/down cycle.

### Gaps
- No audited multi-year open-source bot record found. Absence from these searches does not prove none exists.
- No BTC price for 20 Mar 2024 retrieved, so BTRN versus BTC since inception cannot be stated.
- No full-year 2025 or 2026 VisionTrack figures, no usable 1Token year-to-date figure, and no European crypto trend ETP data found.
- SEBI's data on algorithmic versus manual traders and the FCA's figures were not retrieved.

## What did 2026 results of LLM trading agents show? Is there evidence that adding an LLM to a rule-based bot improves live results?

### Takeaway
Most live or paper-forward LLM runs lost money or missed simple benchmarks, and winners did not repeat. No clean live test was found showing that an LLM improves a rule-based crypto bot; the closest ablations found that fixed rules did about as well.

### Cited Findings

**Alpha Arena (nof1) [LIVE, real money]**
- Season 1 (18 Oct – 3 Nov 2025; six models, $10,000 each, crypto perpetuals on Hyperliquid): Qwen 3 Max about +22.3%, DeepSeek V3.1 about +4.9%; the other four lost money — [forklog](https://forklog.com/en/four-out-of-six-ai-models-suffer-losses-in-trading-tournament/), [GNcrypto](https://www.gncrypto.news/news/qwen-wins-alpha-arena-season-1-with-22-percent-returns/)
- Exact losses conflict: GPT-5 -58.7%, Claude -42.0%, Gemini -45.6% — [TradeRank](https://www.traderank.ai/alpha-arena-leaderboard) [COMM]; versus GPT-5 -62.7%, Grok -45.3%, Claude -30.8% — [ReviewNexa](https://reviewnexa.com/nof1-ai-review/). nof1 reportedly published no final table — [moby.win](https://moby.win/learn/alpha-arena/)
- Season 1.5 (US stocks, about two weeks to 3 Dec 2025), archived data: "Mystery Model" +12.00%, GPT-5.1 -5.35%, Gemini-3-Pro -28.54%, **Qwen3-Max -29.16%, DeepSeek-V3.1 -30.83%**, Kimi -32.42%, Claude Sonnet 4.5 -37.53%, Grok-4 -57.03% (page read). The repository labels this "Season 1", but its dates and models match Season 1.5 — [nof1-arena-data](https://github.com/sunshinfight/nof1-arena-data)
- No Season 2 results had been published as of late November 2026 — [TradeRank](https://www.traderank.ai/alpha-arena-leaderboard) [COMM]

**Successors in 2026**
- TradeRank [PAPER-FWD] [COMM]: 12 completed 28-day seasons, 86 models, 3,249 trades; only **34% of model-seasons were profitable** — [benchmark page](https://www.traderank.ai/llm-trading-benchmark). In Season 3 BTC rose 10.1% and all nine models lost — [eight-seasons post](https://www.traderank.ai/blog/eight-seasons-llm-paper-trading). Fees are modelled at 0.1% — [how it works](https://www.traderank.ai/how-it-works). Current-season standings differ between its own pages.
- Prediction Arena [LIVE, cohort 1] (12 Jan – 9 Mar 2026, prediction markets, not crypto trading): all cohort-1 models lost 16.0% to 30.8% on Kalshi and on average 1.1% on Polymarket. Cohort 2 was paper trading — [arXiv 2604.07355](https://arxiv.org/html/2604.07355v1)
- PolyBench (prediction markets, live data): two of seven models had positive returns — [arXiv 2604.14199](https://paperswithcode.co/paper/2604.14199)
- SortinoStreet [PAPER-FWD]: four of eight frontier models were profitable over 15 sessions — [arXiv 2612.36412](https://bytez.com/docs/arxiv/2612.36412/paper)
- Favourable but thin evidence: Agent Market Arena, a two-month live study, says agents often beat buy-and-hold; the highlighted case is a single stock (TSLA) — [arXiv 2510.11695](https://arxiv.org/html/2510.11695v1)
- LiveTradeBench: 50-day live evaluation of 21 LLMs. A secondary summary says chat-benchmark rank does not predict trading results; not confirmed in the paper — [paper](https://trade-bench.live/assets/live_trade_bench_arxiv.pdf), [AlgoDrill](https://algodrill.app/do-llm-trading-agents-work)
- StockBench [replay after training cutoff, not live]: the abstract says most models struggle to beat buy-and-hold, while the v2 body says most beat a +0.4% baseline. Internal conflict — [arXiv 2510.02209](https://arxiv.org/html/2510.02209v2)

**Does the LLM itself add value?**
- "LLM Trading Agents Earn Beta, Not Alpha" (Nov 2026 preprint) [BACKTEST, look-ahead-free]: 91 runs, six models, **no significant alpha**; market and style exposure explained a median 78% of returns; removing the headlines did not reduce earnings; two runs differing only in random seed ended 5.2 points apart on average — [arXiv 2611.19530](https://arxiv.org/pdf/2611.19530)
- "Inside the Trading Loop" (US stocks, 11 Mar – 28 Aug 2026) [PAPER-FWD]: hybrid system +34.5% versus SPY +14.4%, with larger drawdown. In its ablation **a constant 5% cash rule without LLM calls returned about +58.95% versus +58.72% for LLM stance-based sizing**, and a constant 0% cash rule beat every agent arm. The action sets were not perfectly comparable — [arXiv 2611.11657](https://arxiv.org/html/2611.11657v1), [AI Quant Forge](https://aiquantforge.com/articles/inside-the-trading-loop-markets-models-and-moves-with-llm-agents)
- Multimodal benchmark (Dec 2026) [BACKTEST, seven US stocks, 2021–2025]: before costs, simple 20-day momentum beat all 11 LLM configurations. After 20 bp costs: Claude 2.57%, momentum 1.78%, Gemini 0.94% CAGR — [arXiv 2612.01126](https://arxiv.org/abs/2612.01126)
- Fin-Analyst (FinMMEval 2026) [LIVE contest, May–Jul 2026]: rules for BTC and an LLM pipeline for TSLA, so not a same-asset comparison. BTC figures conflict: +26.2 points over buy-and-hold in one version, a rule loss of 8.1% in another. A reviewer notes no code, trade log, costs or significance tests — [arXiv 2607.12233](https://arxiv.org/pdf/2607.12233), [Pith review](https://pith.science/paper/2607.12233)
- Audit of 91 LLM trading papers (single author, not peer reviewed, coded by language models): of 75 papers with a trading test, **51% deduct no trading costs** and the median test window is 12 months (page read) — [audit repository](https://github.com/henryzhangpku/llm-trading-evidence-audit). Of 51 papers not known to test after the training cutoff, 98% had no leakage control; only 9% report a result adjusted for multiple testing — [arXiv 2611.18934](https://arxiv.org/pdf/2611.18934)
- AlphaForgeBench argues that single-run live evaluations are unreliable because LLM outputs vary between runs — [arXiv 2602.18481](https://arxiv.org/pdf/2602.18481)

### Inferences
- Season 1's two winners (Qwen, DeepSeek) lost about 30% in the next season. Asset class and rules changed, but this fits luck better than stable skill.
- The evidence does not support letting an LLM decide entries, exits or position size in the crypto bot. If one is tested, it should run in shadow mode next to the identical rule bot, logged before the outcome, with costs and several repeated runs.
- LLMs remain plausible for development, code review and log analysis. The studies above do not measure that.

### Gaps
- No controlled live trial of "same crypto rule bot with versus without LLM" found.
- Alpha Arena trade counts, fees and a BTC benchmark could not be verified at the source.

## What gap between backtest and live performance do studies measure (e.g. Quantopian study by Wiecki et al., Suhonen/Lennkh/Perez), and which backtest metrics predict live results best?

### Takeaway
Commercially promoted strategies lost a median 73% of their backtest Sharpe ratio live. The backtest Sharpe ratio itself predicts almost nothing; fewer trials, simpler rules and several risk features combined are better guides, but still weak.

### Cited Findings
- Suhonen, Lennkh and Perez (2017), 215 promoted alternative-beta strategies [BACKTEST versus LIVE]: median Sharpe fell from **1.20 in backtest to 0.31 live, a median deterioration of 73%**. The most complex strategies lost over 30 percentage points more than the simplest — [Alpha Architect summary](https://alphaarchitect.com/2018/08/20/looking-at-alternatives-avoid-complexity-and-magical-backtests/)
- Wiecki et al. (2016), 888 Quantopian strategies with at least 6 months out-of-sample [BACKTEST versus OUT-OF-SAMPLE, mostly not real-money trading]: Sharpe ratio and similar metrics had **R² < 0.025**; machine learning on many backtest features reached **R² = 0.17** — [paper copy](https://c.mql5.com/forextsd/forum/208/All%20that%20Glitters%20Is%20Not%20Gold%20-%20Comparing%20Backtest%20and%20Out-of-Sample%20Performance%20on%20a%20Large%20Cohort%20o.pdf), [Quantpedia](https://quantpedia.com/quantopians-academic-paper-about-in-vs-out-of-sample-performance-of-trading-alg/)
- Same study: the more backtests were run on a strategy, the larger the gap to out-of-sample results — [Quantpedia](https://quantpedia.com/quantopians-academic-paper-about-in-vs-out-of-sample-performance-of-trading-alg/)
- A secondary summary says risk metrics that do not rely on average returns were more predictable out-of-sample than Sharpe-type ratios — [CXO Advisory (in the result set; attribution to this page not confirmed)](https://www.cxoadvisory.com/big-ideas/in-sample-vs-out-of-sample-performance-of-888-trading-strategies/)
- Quantpedia calls a trial-penalised measure such as the deflated Sharpe ratio promising; its calibration was left to future research — [Quantpedia](https://quantpedia.com/quantopians-academic-paper-about-in-vs-out-of-sample-performance-of-trading-alg/)
- Freqtrade's backtester assumes **no slippage**: orders fill at the requested price if it lies within the candle, and stops fill exactly at the stop price (page read) — [freqtrade docs](https://raw.githubusercontent.com/freqtrade/freqtrade/develop/docs/backtesting.md)
- Freqtrade live callbacks run about every 5 seconds, but at most once per candle in backtests, which can cause mismatches (page read) — [bot basics](https://raw.githubusercontent.com/freqtrade/freqtrade/develop/docs/bot-basics.md)
- Freqtrade recommends running lookahead-analysis and recursive-analysis before dry or live mode; a clean result is not a guarantee — [lookahead docs](https://www.freqtrade.io/en/stable/lookahead-analysis/), [recursive docs](https://www.freqtrade.io/en/stable/recursive-analysis/)

### Inferences
- Rule of thumb from the 73% median: a backtest Sharpe of 1.2 suggests about 0.3 live. The sample was bank-marketed strategies, not crypto bots, so transfer is uncertain.
- Practical ranking: (1) count and disclose every variant tried, (2) prefer few parameters, (3) check drawdown and volatility rather than return, (4) add realistic fees and slippage, (5) confirm with forward testing.
- "Improving" the bot by testing many variants on the same history will probably widen the gap unless a final untouched period is reserved.

### Gaps
- The predictive power of individual metrics (volatility, maximum drawdown, tail ratio) in Wiecki et al. was not visible in the extracts; the full paper needs checking.
- No study found that measures the backtest-to-live gap specifically for crypto trend bots.

## Which operational practices distinguish bots that ran reliably (reconciliation, idempotence, monitoring, kill switch)?

### Takeaway
No study was found that compares reliable with failed retail bots. The documentation of mature frameworks and the Knight Capital case point to the same basics: check state against the exchange before trading, make repeated messages harmless, keep the stop on the exchange, monitor actively and halt on anomalies.

### Cited Findings
- **Reconcile before trading:** NautilusTrader aligns cached orders and positions with venue reports before any strategy starts, then can keep checking in-flight orders, open orders and positions (page read) — [live docs](https://raw.githubusercontent.com/nautechsystems/nautilus_trader/develop/docs/concepts/live.md)
- **Refuse to start on a mismatch:** the node blocks startup if the local position differs from an explicit position report beyond tolerance; unresolved reports prevent strategies from starting (page read) — [reconciliation docs](https://raw.githubusercontent.com/nautechsystems/nautilus_trader/develop/docs/concepts/execution/reconciliation.md)
- **Idempotence:** duplicate order IDs are deduplicated with a warning, and replaying an unchanged fill leaves totals unchanged. The docs recommend persisting all execution events (page read) — [reconciliation docs](https://raw.githubusercontent.com/nautechsystems/nautilus_trader/develop/docs/concepts/execution/reconciliation.md)
- **Verify after shutdown:** a submission acknowledgement does not prove that a cancel completed or that positions are flat (page read) — [live docs](https://raw.githubusercontent.com/nautechsystems/nautilus_trader/develop/docs/concepts/live.md)
- **Order state first:** each freqtrade loop updates open-order state from the exchange before checking exits and entries, and handles order timeouts (page read) — [bot basics](https://raw.githubusercontent.com/freqtrade/freqtrade/develop/docs/bot-basics.md)
- **Stop on the exchange:** freqtrade places it right after the entry fills, checks it every 60 seconds by default, recreates it if cancelled, and exits at market if it cannot be placed (page read) — [stoploss docs](https://raw.githubusercontent.com/freqtrade/freqtrade/develop/docs/stoploss.md)
- **Automatic trading halts:** StoplossGuard, MaxDrawdown, LowProfitPairs and CooldownPeriod. MaxDrawdown mode "equity" is recommended for new setups. Backtests include protections only with `--enable-protections` (page read) — [protections docs](https://raw.githubusercontent.com/freqtrade/freqtrade/develop/docs/includes/protections.md)
- **Watchdog and persistence:** systemd can restart the bot if its keep-alive pings stop (this does not work in Docker). The database preserves trade state across restarts, and each instance needs its own database (page read) — [advanced setup](https://raw.githubusercontent.com/freqtrade/freqtrade/develop/docs/advanced-setup.md)
- **What failure looks like [LIVE]:** Knight Capital, 1 Aug 2012. New code was missing on one of eight servers and a reused flag activated old code. In 45 minutes over 4 million orders were sent and more than 397 million shares traded. Warning emails were sent around the market open but were not designed as system alerts and were generally not reviewed. The SEC penalty was $12M — [SEC press release](https://www.sec.gov/news/press-release/2013-222), [WilmerHale](https://www.wilmerhale.com/en/insights/client-alerts/knight-capital-settles-rule-15c3-5-violations-with-sec-agrees-to-pay-12-million)

### Inferences
- Minimum set for a small daily or 4-hour bot: atomic state file or database, a unique ID per signal and candle so that reruns cannot trade twice, reconciliation at start, stale-data check, heartbeat with an alert when a run is *missing*, drawdown halt, and a manual off switch.
- If the bot moves to a free scheduler (for example scheduled cloud jobs), runs can be late, skipped or repeated. Idempotence per candle and a missed-run alert then matter more than speed. This is engineering judgement, not a sourced finding.
- For paper trading, "reconciliation" means recomputing the balance from the trade log on every run and stopping on a mismatch.

### Gaps
- No empirical dataset on uptime or failure causes of retail bots found.
- Whether freqtrade's protection locks survive a restart was not stated on the page read.
- Knight's dollar loss is not given because the retrieved sources did not confirm it.
