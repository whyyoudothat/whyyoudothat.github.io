# Multi-asset trend following and tactical allocation (ETFs) as an addition to a small long-only crypto trend bot

**Read first – how these figures were obtained (26 Dec 2026).** This session's network blocked the source sites that were tried directly (toptradersunplugged.com, images.aqr.com, papers.ssrn.com, allocatesmartly.com, returnstacked.com, stooq.com), so further sites were not tried. Unless marked **[opened]**, every figure comes from search-engine extracts of the linked page, not from reading the full page or its tables. Treat them as "reported by", and check any figure before it becomes a design parameter. Only the yfinance README and one Yahoo request were accessed directly.

Labels: IS = in-sample/backtest, OOS = after publication or live, **[COI]** = source sells funds, data or signals.

## How did Faber's tactical allocation, dual momentum and managed futures really perform after publication, up to 2026?

### Takeaway
Drawdown protection survived publication; outperformance over US stocks mostly did not. The live trend index (net of fees) earned roughly 5% a year since 2000 with about a 21% maximum drawdown, and returned about −4%, +2.4% and +2.4% in 2023–2025 before about +11% in 2026 to November.

### Cited Findings

**Faber GTAA (10-month SMA)**
- Exact rule: five asset classes (US stocks, foreign stocks, bonds, real estate, commodities), 20% each. Each is held if its monthly price is above its 10-month simple moving average, otherwise that 20% goes to cash — [Cambria PDF](https://www.cambriainvestments.com/wp-content/uploads/2018/01/A-Quantitative-Approach-to-Tactical-Asset-Allocation.pdf) **[COI: Faber runs Cambria funds]**
- Backtest 1973–2012 (mostly IS): maximum drawdown cut from 46% to under 10%, volatility to single digits — [Cambria PDF](https://www.cambriainvestments.com/wp-content/uploads/2018/01/A-Quantitative-Approach-to-Tactical-Asset-Allocation.pdf) **[COI]**
- Faber counts everything after 2005 as OOS, because the original paper used data through 2005 — [Meb Faber 2013](https://mebfaber.com/2013/06/08/qtaa-update-global-tactical-5/) **[COI]**
- OOS as read out by Faber: buy-and-hold about 3.5% a year, 12.8% volatility, Sharpe about 0.19, drawdown 46%; timing about 4.8% a year, 6.5% volatility, Sharpe about 0.59, drawdown 9.45% — [Faber podcast transcript, Dec 2017](https://mebfaber.com/2017/12/13/episode-86-quantitative-approach-tactical-asset-allocation/) **[COI]**. The transcript has obvious errors ("0.19%"), and the end date is unclear: one extract says 2006–2012, another "the decade since publication".
- The same author's 10-year review: the model underperformed in each of the previous eight bull-market years, outperformed in 2008–2009, and so modestly outperformed over the decade — [PM Research summary](https://www.pm-research.com/content/iijpracapp/6/1/113) **[COI: author]**. The OOS advantage therefore rests largely on one crisis.
- Live fund versus paper rule: in 2011 the five-fund GTAA portfolio returned +2.49%, while the Cambria Global Tactical ETF lost 7.29% (net, live). The fund used a more complex implementation — [Canadian Couch Potato 2013](https://canadiancouchpotato.com/2013/12/30/the-failed-promise-of-market-timing/) (author favours index investing)
- Real tactical funds trailed a simple costed trend model by roughly 5–7% a year over the prior 5 to 15 years, and a 2016 study found no tactical fund beating a balanced index over three or five years — [CFA Institute blog 2016](https://blogs.cfainstitute.org/investor/2016/12/05/dumb-alpha-tactical-errors)

**Broad study of tactical strategies (best independent source found)**
- 86 systematic strategies, Jan 1995–Apr 2025, peer-reviewed, metrics with a 0.2% round-trip cost. Mean Sharpe / mean max drawdown over the full period: static portfolios including 60/40 0.61 / −23.6%; dual momentum 0.72 / −16.7%; dual momentum with breadth filter 0.78 / −15.6%; absolute momentum only: Sharpe 0.76 and lowest volatility (7.49%) — [Int. Review of Economics & Finance 2026](https://dau.url.edu/bitstream/handle/20.500.14342/7151/int_rev_eco_finan_2026-111-105748.pdf?sequence=1). The first 20 of the 30 years are backtest.
- The same study: the advantage weakens as the horizon shortens. Over the last ten years most dual, absolute and relative momentum mechanisms show "little to no improvement in central Sharpe Ratio values" — [same paper](https://www.sciencedirect.com/science/article/pii/S1059056026008610)
- The same study: simple dual momentum is not expected to be statistically significant against 60/40, and optimised weighting is associated with weaker results — [same paper](https://dau.url.edu/bitstream/handle/20.500.14342/7151/int_rev_eco_finan_2026-111-105748.pdf?sequence=1)
- Diversifying beyond US stocks cost tactical strategies about 2.1% a year from August 2010 onward; before that it was neutral to slightly helpful — [Allocate Smartly](https://allocatesmartly.com/diversification-has-been-a-huge-drag-on-taa-performance-for-15-years/) **[COI: sells strategy tracking]**

**Dual momentum (GEM, Antonacci, book 2014)**
- Jan 1980–Sep 2026, simulated, "net of trading friction": GEM +13.8% a year, max drawdown −21.9%; S&P 500 +12.0%, −51.0% (IS and OOS mixed) — [Dual Momentum Systems](https://dualmomentumsystems.com/strategies/global-equities-momentum) **[COI likely: strategy site]**
- By decade, same source: 2010s GEM +7.1% vs S&P 500 +12.9% a year; 2020s to date +10.2% vs +15.3% — [Dual Momentum Systems](https://dualmomentumsystems.com/strategies/global-equities-momentum). This is the closest proxy found for the post-publication period: a clear lag.
- A 1971–2026 replication gives 15.18% vs 11.27% a year, drawdown 21.7% vs 50.9%, about 1.5 trades a year — [Papers With Backtest](https://paperswithbacktest.com/strategies/global-equities-momentum-1971-2026) **[COI: sells backtests/data]**. Its Sharpe (0.83) is quoted from the original paper, not recomputed.
- ReSolve tested 1,226 parameter variants: the approach held up since 1950, but the original parameters were not special and "regressed to the median out of sample" — [ReSolve 2019](https://investresolve.com/inc/uploads/pdf/global-equity-momentum-a-craftsmans-perspective.pdf), [thread by an author](https://threadreaderapp.com/thread/1110908075333038081) **[COI: asset manager]**

**SG Trend Index (ten large live trend funds; live, net of fees; long/short futures)**

| Period | Return | Source |
|---|---|---|
| 2022 | +27.3% | [Return Stacked](https://www.returnstacked.com/academic-review/trend-following-and-risk-factor-diversification-in-2022-and-2023-a-tale-of-two-extremes/) **[COI]** |
| 2023 | −4.1% (another source: about −3.3%) | [Return Stacked](https://www.returnstacked.com/academic-review/trend-following-and-risk-factor-diversification-in-2022-and-2023-a-tale-of-two-extremes/); [StoneX](https://www.stonex.com/en/insights/ctas-on-course-for-positive-january-returns/) |
| 2024 | +2.42% | [Top Traders Unplugged](https://www.toptradersunplugged.com/author/niels/) **[COI: industry outlet]** |
| 2025 | +2.39% | [TTU Dec 2025](https://www.toptradersunplugged.com/trend-following-performance-report-december-2025/) **[COI]** |
| 2026 to end Nov | +11.14% (Nov −2.84%; end Oct +14.39%) | [TTU Nov 2026](https://www.toptradersunplugged.com/trend-following-performance-report-november-2026/) **[COI]** |

- Since inception (2000) to Dec 2025: 5.33% a year, maximum drawdown 20.61% — [TTU Dec 2025](https://www.toptradersunplugged.com/trend-following-performance-report-december-2025/) **[COI]**
- In EUR: Sharpe 0.28, longest drawdown March 2015 to October 2021, low −25.8%, 2025 −9.5% — [Curvo](https://curvo.eu/backtest/en/market-index/sg-trend?currency=eur). A euro investor's 2025 result differed strongly from the +2.39% in USD, presumably because of the currency.

**Managed-futures ETFs (live, net)**
- KMLM about +30% (2022), −5.7% (2023), −1.7% (2024), −3.0% (2025); DBMF about +21.5%, −8.9%, +7.3%, +13.8% — table reported via [24/7 Wall St.](https://247wallst.com/investing/etf/2026/12/09/this-managed-futures-etf-owns-no-stocks-at-all-it-has-averaged-nearly-7-a-year-since-2020-following-trends-in-commodities-currencies-and-bonds/); another source has KMLM −3.21% in 2025. The extracts did not make clear which page held the table.
- 2026: DBMF +13.06% to 28 Sept, KMLM +14.58% to end August (different dates; collated by the search from the pages listed here, exact page not identified) — [ETF Trend Trading Systems](https://etftrendtradingsystems.com/dbmf-vs-kmlm-which-managed-futures-etf-2026/)
- Worst drawdowns: DBMF −20.39% (Oct 2022–Mar 2023), KMLM −31.01% (Oct 2022–Jun 2025), CTA −20.79% (May–Aug 2026) — [Total Real Returns](https://totalrealreturns.com/n/DBMF,KMLM,CTA)

### Inferences
- The defensible claim is "smaller drawdowns at a similar or lower return", not "more return".
- Long/short futures results (SG Trend, DBMF, KMLM) do not transfer directly to a long-only bot. In 2022 short bond positions were an important profit source; a long-only bot would only have been in cash.
- The gap between DBMF and KMLM in 2024–2025 (about 9 and 17 points) shows how much depends on markets and details, even with the same basic idea.

### Gaps
- No clean GTAA figures after 2017 and no GEM figure for exactly 2014–2026.
- The 86-strategy paper compares 1995–2014 with 2015–2025 directly, but the result of that test was not in the extracts. **This is the most valuable single document to open.**
- No calendar-year returns for the CTA ETF; no USD Sharpe for the SG Trend Index.
- Whether Faber's figures include costs was not confirmed. Treat them as gross.

## How much does a small crypto-trend sleeve change Sharpe and drawdown?

### Takeaway
No study was found that measures this for a multi-asset *trend* portfolio. What exists is a very low reported correlation (about 0.07) between a crypto trend programme and the SG Trend Index, which makes a benefit plausible but unproven.

### Cited Findings
- A long-only trend programme on the 20 most liquid coins had an average rolling six-month correlation of about 7.4% with the SG Trend Index, Jan 2015–Mar 2025, near zero or negative for long stretches (2015–16, 2022–23). The authors conclude it could complement traditional trend programmes — [Zarattini, Pagani, Barbon (Concretum PDF)](https://concretumgroup.com/wp-content/uploads/2026/02/Catching-Crypto-Trends.pdf) **[COI: research/trading firm]**
- The same paper: net-of-fee Sharpe 1.57 and max drawdown 11% for the 20-coin portfolio; abstract: Sharpe above 1.5 and 10.8% annual alpha versus Bitcoin — [PDF](https://concretumgroup.com/wp-content/uploads/2026/02/Catching-Crypto-Trends.pdf), [SSRN 5209907](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=5209907). This is a backtest, i.e. IS.
- A much weaker result elsewhere: the same daily long/short trend rule gave net Sharpe 0.56 on crypto (drawdown about −41%) and 0.73 on futures — [Delphic Alpha](https://delphicalpha.substack.com/p/daily-longshort-trend-following-parameters) (blog, backtest)
- In a test on three coins (2017 to mid-2025), worst drawdown was about 15% versus 84% for Bitcoin, but a volatility-managed portfolio *without* any trend signal captured most of that and had the higher Sharpe — [Summitward](https://summitward.com/learn/crypto-trend-following) (blog)
- A *static* 5% Bitcoin share in a diversified core raised Sharpe from 0.90 to 1.10 but deepened max drawdown from 20.36% to 22.17% (risk-free rate 0%, no trend filter, IS) — [GitHub backtest](https://github.com/chriszavaro/Comprehensive-Asset-Allocation-Portfolio-Backtesting) (attribution inferred from the search listing; hobby project)
- Counter-evidence: a 2025 thesis finds that in some mean-variance portfolios Sharpe falls whenever any cryptocurrency is added — [CEU thesis](https://www.etd.ceu.edu/2025/al-hamdan_mahmoud.pdf)
- Practice: WisdomTree's managed-futures ETF put about 1.5% into Bitcoin futures in early 2022, arguing with low correlation — [WisdomTree](https://www.wisdomtree.com/us/insights/blog/wtmf-the-first-managed-futures-etf-to-hold-bitcoin-futures) **[COI]**. This is a rationale, not a result.

### Inferences
Own arithmetic (standard two-asset formula, **not an empirical result**). Sharpe of the mix, by the crypto-trend share of total *risk*:

| Assumed Sharpe: multi-asset / crypto trend | Correlation | 0% crypto | 10% | 25% | 50% | 100% crypto |
|---|---|---|---|---|---|---|
| 0.4 / 0.4 | 0.07 | 0.40 | 0.44 | 0.50 | 0.55 | 0.40 |
| 0.4 / 0.4 | 0.5 | 0.40 | 0.42 | 0.44 | 0.46 | 0.40 |
| 0.4 / 0.7 | 0.07 | 0.40 | 0.47 | 0.59 | 0.75 | 0.70 |
| 0.4 / 0.7 | 0.5 | 0.40 | 0.45 | 0.53 | 0.64 | 0.70 |

- For a bot that is 100% crypto today, read from the right: with equal quality and low correlation, half the risk in other markets lifts Sharpe from 0.40 to 0.55. If crypto trend really is better (0.7), the gain is small (0.70 to 0.75), and at correlation 0.5 it disappears (0.64).
- A lower total drawdown would come largely from ETFs being less volatile. That is not the same as a better strategy; compare at equal volatility.
- The 0.07 correlation is against a *long/short* index. A long-only ETF sleeve shares more "risk-on" exposure with crypto, so a higher correlation should be assumed (0.3–0.5 is my assumption, not a sourced figure).

### Gaps
- No study with a stated period for Sharpe and drawdown of multi-asset trend with and without crypto trend. The Concretum paper may have a combination section; the full text was not readable.
- No correlation figure for *long-only* ETF trend versus crypto trend. The project can compute it from its own data.

## Which long-only ETF trend rules have the longest and most robust evidence, and what Sharpe and drawdown are realistic?

### Takeaway
The best supported choice is a slow, simple rule: 10-month SMA or 12-month momentum per asset, checked monthly, otherwise cash. A planning Sharpe of about 0.3–0.6 net and a drawdown of 15–25% is realistic (my estimate from the figures below); fine-tuning and inverse-volatility weighting are not clearly supported.

### Cited Findings
- AQR, 67 markets, 1/3/12-month signals, long/short, 10% volatility target, 1880–2016: excess return 18.0% gross, 11.0% after costs, 7.3% after costs and 2/20 fees; Sharpe after everything 0.76; correlation with US stocks −0.01; positive in every decade — secondary summary: [Finetiq](https://ideas.finetiqsystems.com/en/papers/century-of-trend-following/); original: [AQR JPM 2017](https://www.aqr.com/-/media/AQR/Documents/Insights/Journal-Article/AQR-JPM-Fall-2017.pdf) **[COI: AQR sells trend funds]**. Simulation, not live.
- By decade, net Sharpe about 1.70 in the 1970s but only about 0.41 in 2010–2016 — [Finetiq](https://ideas.finetiqsystems.com/en/papers/century-of-trend-following/) (secondary)
- In 2010–2016 the 1-month signal had a pre-cost Sharpe of about 0.06, the 12-month signal about 0.73 — [Finetiq](https://ideas.finetiqsystems.com/en/papers/century-of-trend-following/) (secondary). Slow beat fast.
- AQR itself uses a Sharpe of 0.4 net of fees and costs as a conservative planning assumption — [AQR JPM 2017](https://www.aqr.com/-/media/AQR/Documents/Insights/Journal-Article/AQR-JPM-Fall-2017.pdf) **[COI]**
- Static 12-month trend, multi-asset, long/short: about 6.4% a year 1990–2022, but only 0.3% a year in 2009–2019 — [Harvey et al., Breaking Bad Trends](https://people.duke.edu/~charvey/Research/Published_Papers/P167_Breaking_bad_trends.pdf) (gross/net not confirmed)
- 12-month trend sign with inverse-volatility position size works across many additional markets, 1985–2017, long/short — [AQR Trends Everywhere](https://www.aqr.com/-/media/AQR/Documents/Insights/Journal-Article/AQR-Trends-Everywhere_JOIM.pdf?sc_lang=en) **[COI]**
- Long-only check, 12-month filter, Jan 2019–Jun 2026 (labelled OOS by its author): trend + equal weight Sharpe-type ratio 0.731, trend + inverse volatility 0.683. Inverse volatility lowered volatility and drawdown but also return — [GitHub haa7717](https://github.com/haa7717/multi-asset-systematic-allocation) (hobby project; the difference is far too small to be meaningful)
- Eight ETFs, vol-targeted momentum, about 19 years, after 5 bps costs: Sharpe 0.35, drawdown −14.6% vs −37.0% for equal weight; it did *not* beat buy-and-hold risk-adjusted, lagged in 2020–2025, and 2008 drives much of the benefit — one of two GitHub projects, [saakshimittalAI](https://github.com/saakshimittalAI/trend-following-backtest) or [limrongchen](https://github.com/limrongchen/trend-following-backtest) (the extract did not say which)
- Another multi-asset ETF-style trend model: 4.8% a year vs 5.3% equal weight, volatility 5.9% vs 10.3%, drawdown 7.6% vs 32.9%; period not stated in the extract — [Jared Szajkowski](https://www.jaredszajkowski.com/posts/multi-asset-trend-following-part-2/) (blog, backtest)
- On ten ETFs, a 12-month look-back did worse than 6 months in all six comparable pairs — [DEV Community replication](https://dev.to/quantstrat/multi-asset-trend-following-section-46-of-151-trading-strategies-replicated-684) (short sample). It contradicts "12 months is best"; the exact number is uncertain.
- Caveat on the 10-month SMA for US stocks: selection bias "may be material" — [CXO Advisory](https://www.cxoadvisory.com/technical-trading/long-term-outperformance-from-trends-defined-by-moving-averages). An out-of-sample test on 1927–1977 found a simple switching version not robust — [Alpha Architect](https://alphaarchitect.com/are-uber-simple-asset-allocation-systems-robust/) **[COI: asset manager]**
- Expected decay for published *stock factors*: returns 26% lower OOS and 58% lower after publication (McLean/Pontiff), average Sharpe drop about 50% — [Falck, Rej, Thesmar](https://arxiv.org/pdf/2105.01380). This is not evidence on trend following itself.

### Inferences
Candidate rule for a pre-registered paper test (parameters taken from the literature, not optimised):
1. Fixed universe chosen before looking at results: global/US equities, ex-US equities, government bonds, gold, broad commodities. Currencies can be left out: no evidence was found for long-only currency *ETF* trend.
2. On the last trading day of the month: hold if total-return price > 10-month SMA (equivalently test 12-month return > cash). Otherwise that share stays in cash.
3. Equal weights as the base case; inverse volatility only as a second, pre-registered variant.
4. Costs 0.1–0.2% per round trip; execute at the next day's price, not the signal price.
5. Judge against buy-and-hold of the same assets *at equal volatility* and against 60/40, not only on return.

- Confirmation takes a long time. At a true Sharpe of 0.5, t ≈ 2 needs about 16 years (t ≈ Sharpe × √years). A few months of paper trading cannot prove or refute the rule.
- Adding ETFs is supported as **risk diversification**, not as a proven return improvement.

### Gaps
- No long-only, peer-reviewed ETF study with clean OOS and net figures for exactly this rule was found.
- No long-only separate evidence for gold or currencies was found.

## Which free daily data sources can the bot use reliably and legally, and what are the pitfalls?

### Takeaway
Tiingo's free tier looks like the best fit (raw and adjusted prices, long history, personal use), with Yahoo only as an unofficial fallback. Stooq now reportedly needs a key. Redistribution is the main legal issue, because this bot's repository and result file are public.

### Cited Findings

| Source | Access and limits | Adjusted/dividends | Problem |
|---|---|---|---|
| Tiingo (free) | Key; 50 requests/hour, 1,000/day, 500 symbols/month, 30+ years — [AlgoGP](https://www.algogp.com/platforms/tiingo), [overview](https://dev.to/kevin_menesesgonzlez/free-stock-market-api-7-real-options-in-2026-tested-48b7) | Raw **and** adjusted | Personal use only; US listings |
| Yahoo / yfinance | No key, unofficial | `auto_adjust` option | Blocks; see below |
| Stooq | Key reportedly required since early 2026; unpublished daily limit — [apis.io](https://apis.io/providers/stooq/), [pandas-datareader issue](https://github.com/pydata/pandas-datareader/issues/1012) | Prices only, no dividends — [FinancialLiterature](https://financialliterature.com/data/stooq/) | Bulk files reportedly personal use only |
| EODHD (free) | Key; 20 calls/day, only 1 year — [deal page](https://www.saveontrading.com/deals/eodhd) | Split- and dividend-adjusted close | Barely enough for a 10–12-month signal, no backtest |
| Alpha Vantage (free) | Key; 25 requests/day, last 100 data points | Adjusted series is premium | Too short for 10–12 months — [comparison](https://dev.to/kevin_menesesgonzlez/free-stock-market-api-7-real-options-in-2026-tested-48b7) |
| Twelve Data (free) | Key; 8 credits/minute, 800/day | Not clarified | [comparison](https://dev.to/kevin_menesesgonzlez/free-stock-market-api-7-real-options-in-2026-tested-48b7) |

The limits come from third-party and partly affiliate sites, not from the vendors' own pages.

- yfinance states: not affiliated with, endorsed or vetted by Yahoo; "the Yahoo! finance API is intended for personal use only"; users must check Yahoo's terms for rights to the data — [yfinance README](https://raw.githubusercontent.com/ranaroussi/yfinance/main/README.md) **[opened]**
- Own observation, 26 Dec 2026: one plain request for SPY to Yahoo's chart endpoint (query1.finance.yahoo.com) from this cloud environment was answered with HTTP 429 "Too Many Requests". One attempt, one address.
- Stooq reports an exceeded quota as text ("Exceeded the daily hits limit") instead of CSV and *not* as HTTP 429 — [apis.io](https://apis.io/rate-limits/stooq/stooq-rate-limits/). A bot must therefore validate the content, not just the status code.

### Inferences
- GitHub Actions also runs from shared cloud addresses, so Yahoo blocks are likely there too. Do not bypass blocks with disguised headers; use a source with a key.
- **Adjusted prices are recalculated backwards** after each dividend. Consequences: compute the signal from adjusted/total-return prices, book trades at raw prices and credit dividends separately. Never mix the two; that would double-count or lose dividends. Store the values used at each decision so runs stay reproducible.
- Without dividends, bond ETFs in particular look worse than they are, and the trend signal can flip wrongly.
- Do not publish raw price series in the public repository; publish only own results (balance, positions, signals). Keep the key in GitHub Secrets. Whether even that is allowed depends on the vendor's terms, which were not read.
- ETFs trade only on exchange days. The bot needs a trading-calendar check, a "data is stale" guard, and a rule for combining 24/7 crypto with month-end ETF signals. A monthly signal needs very few requests, so all limits above except history length are uncritical.
- For a user in Germany, US ETFs are generally not purchasable for retail clients (no EU key information document; background knowledge, not checked here). For paper trading this does not matter, but results would then be in USD.

### Gaps
- The original terms of Tiingo, Stooq and Yahoo were not readable. Read the chosen vendor's terms before use.
- Free data for European (UCITS/Xetra) ETFs was not investigated.
