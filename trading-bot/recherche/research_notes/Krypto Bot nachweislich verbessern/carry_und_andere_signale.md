# Carry und andere Nicht-Trend-Signale (Stand 26.12.2026)

**How to read the evidence labels**
- **[OWN]** = computed by this researcher on 26.12.2026 from raw files of the public Binance archive (self-written script, no third-party code). Definitions are given so it can be repeated. Not peer reviewed.
- **[SNIPPET]** = the search engine's summary of the page was read, NOT the full text. bis.org, arxiv.org and github.io could not be opened from this session (network block), so the tables of those papers were not checked.
- **[FULL]** = full text read. Only the first ~6 sections of the Binance Vision terms qualify.
- **[COMMERCIAL]** = source has a commercial interest. **IS/OOS** = in-sample/out-of-sample.
- Binance itself is a commercial source; its funding data are the exchange's own settlement records.

## What did BTC/ETH funding carry earn per year 2020-2026 net of fees, how far has it compressed, and what are the tail risks?

### Takeaway
Holding spot and shorting the perpetual earned roughly 17-38 % of notional in 2020/21, 12-13 % in 2024, about 5 % in 2025 and only 2-3 % in Jan-Nov 2026. On the capital actually tied up, 2026 was below the ECB deposit rate, so as of December 2026 it is a weak return source with real exchange and auto-deleveraging risk.

### Cited Findings

**Yearly funding received by the short side, Binance USDT perpetuals [OWN]**

Historical record, no fitted parameter, so IS/OOS does not apply. "Gross" = sum of all 8h funding payments, % of notional, not compounded. "Net" = minus 0.30 % for one round trip per year (spot 0.10 % x 2, perp 0.05 % x 2). "On capital" = net / 1.5 (spot paid in full plus 50 % margin). No slippage, tax or interest on idle margin.

| Year | BTC gross | BTC net | BTC net on capital | ETH gross | ETH net | ETH net on capital | SOL gross |
|---|---|---|---|---|---|---|---|
| 2020 | 17.24 % | 16.94 % | 11.3 % | 27.49 % | 27.19 % | 18.1 % | -3.75 % (from listing in Sept.) |
| 2021 | 30.61 % | 30.31 % | 20.2 % | 37.54 % | 37.24 % | 24.8 % | 28.59 % |
| 2022 | 4.16 % | 3.86 % | 2.6 % | 0.79 % | 0.49 % | 0.3 % | **-38.00 %** |
| 2023 | 7.87 % | 7.57 % | 5.0 % | 8.26 % | 7.96 % | 5.3 % | 1.30 % |
| 2024 | 11.96 % | 11.66 % | 7.8 % | 13.00 % | 12.70 % | 8.5 % | 13.66 % |
| 2025 | 5.13 % | 4.83 % | 3.2 % | 4.93 % | 4.63 % | 3.1 % | 0.35 % |
| 2026 (Jan-Nov) | 3.10 % | 2.80 % | 1.9 % | 2.00 % | 1.70 % | 1.1 % | -0.28 % |

— [Binance archive, example file BTCUSDT 2026-11](https://data.binance.vision/data/futures/um/monthly/fundingRate/BTCUSDT/BTCUSDT-fundingRate-2026-11.zip) (7,578 settlements each for BTC and ETH, 01.01.2020-30.11.2026)

- 2026 by quarter, BTC gross: Q1 0.30 %, Q2 0.26 %, Q3 1.64 %, Oct-Nov 0.90 %. ETH: 0.01 %, 0.20 %, 1.23 %, 0.56 %. Share of negative settlements: BTC 8 % (2024), 13 % (2025), 23 % (2026); ETH 4 %, 16 %, 29 % [OWN] — [same archive](https://data.binance.vision/data/futures/um/monthly/fundingRate/ETHUSDT/ETHUSDT-fundingRate-2026-11.zip)
- Including the daily spot-minus-perp price change, results barely move (BTC 2025 5.13 %, 2026 3.09 %). Annualised volatility 0.3 % in 2025/26; largest drawdown in the year BTC -0.07 % / -0.43 %, ETH -0.23 % / -0.63 %; worst of all years was 2020 (BTC -2.33 %, ETH -1.66 %). Daily closes only, so this hides intraday stress [OWN] — [spot klines](https://data.binance.vision/data/spot/monthly/klines/BTCUSDT/1d/BTCUSDT-1d-2026-11.zip), [futures klines](https://data.binance.vision/data/futures/um/monthly/klines/BTCUSDT/1d/BTCUSDT-1d-2026-11.zip)
- "Only collect when it pays" did not help BTC/ETH: enter if trailing 7-day funding > 10 % p.a., leave if < 0 (thresholds set before looking, one variant tried). Net of fees on notional: BTC 2024 11.15 %, 2025 2.77 %, 2026 1.33 %; ETH 11.77 %, 1.40 %, 0.23 %. Lower than always-on in every year for BTC and ETH. For SOL it avoided the 2022 disaster (+0.98 % instead of -38 %) [OWN] — [same archive](https://data.binance.vision/data/futures/um/monthly/fundingRate/SOLUSDT/SOLUSDT-fundingRate-2022-11.zip)

**Published estimates**
- arXiv review "Cryptocurrency as an Investable Asset Class": carry Sharpe 6.45 over 2020-2025, 4.06 from 2024, **negative in 2025**; mean funding return about 8 %, volatility 0.8 % over the full sample. Gross/net status not confirmed; historical backtest, no OOS split seen [SNIPPET] — [arXiv 2510.14435](https://arxiv.org/pdf/2510.14435)
- BIS Working Paper 1087 (Schmeling, Schrimpf, Todorov; first April 2023, revised October 2025): carry up to 60 % p.a.; driven by trend-chasing smaller investors and scarce arbitrage capital; high carry predicts future price crashes [SNIPPET] — [BIS WP 1087](https://www.bis.org/publications/working-paper-1087-crypto-carry). Same paper: annualised Sharpe of cash-and-carry about **0.6 before transaction costs and financing spreads**, about twice that of buy-and-hold bitcoin, but with a lower mean return [SNIPPET] — [BIS PDF](https://www.bis.org/publications/working-paper-1087-crypto-carry.pdf)
- **Conflict:** 0.6 (BIS) versus 6.45 (arXiv review). Likely different instruments, periods and volatility measures, not verified. A non-reviewed backtest says daily Sharpe (4.3) overstates several-fold because daily returns are autocorrelated; adjusted about 0.5 before fees [SNIPPET, private project] — [GitHub](https://github.com/scotankboi/crypto-carry-share-classes)
- Christin et al., "The Crypto Carry Trade": Sharpe 7-10, explicitly **in-sample**, Binance data 2020-2023 [SNIPPET] — [CMU PDF](https://www.andrew.cmu.edu/user/azj/files/CarryTrade.v1.0.pdf)
- He, Manela, Ross, von Wachter, "Fundamentals of Perpetual Futures": arbitrage Sharpe about 1.8 for BTC **net at retail fees**, up to 3.5 for market makers without fees (historical backtest, OOS split not confirmed) [SNIPPET] — [arXiv 2212.06888v5](https://arxiv.org/pdf/2212.06888v5)
- Independent private backtest BTC/ETH Binance: always-on carry Sharpe **-0.70 for 2022-2025** after trading costs and capital charges; conditional version 2.60 (2021-2025) [SNIPPET, private project] — [GitHub](https://github.com/6309-lcy/crypto-carry)
- Ethena sUSDe, the largest public version of this trade [COMMERCIAL product]: Aave supply APY about 7 % (Sept/Oct 2025), 4.29 % (Nov), 5.14 % (Dec), 3.74 % (March 2026) [SNIPPET] — [Aavescan](https://aavescan.com/rates/ethena-susde). USDe value locked fell from $14.8bn to $7.6bn as yields compressed [SNIPPET] — [The Block](https://www.theblock.co/post/380210/yield-compression-triggers-50-tvl-drop-in-usde-despite-rising-onchain-usage)
- Yardstick: ECB deposit facility rate raised to 2.75 % from 23.12.2026 [SNIPPET] — [Banco de España copy of ECB release](https://www.bde.es/f/webbe/GAP/Secciones/SalaPrensa/ComunicadosBCE/DecisionesPoliticaMonetaria/26/mp261217en.pdf)

**Fees and access**
- Binance regular user: spot 0.10 % maker/taker, USDT futures 0.02 % maker / 0.05 % taker; futures not available to EU residents [SNIPPET, COMMERCIAL comparison sites; sources disagree on German dates] — [cryptoticker](https://cryptoticker.io/en/binance-fees-spot-futures/), [brokersandexchanges](https://brokersandexchanges.com/compare/binance-vs-bybit/)

**Tail risks**
- 10.10.2025, perp price versus index within minutes: BTC -1.33 % (21:20 UTC) to +1.03 %, ETH -1.68 % to +2.23 %, SOL **-7.88 %** to +3.20 % [OWN, 1-minute premium index] — [SOL file](https://data.binance.vision/data/futures/um/daily/premiumIndexKlines/SOLUSDT/1m/SOLUSDT-1m-2025-10-10.zip)
- Auto-deleveraging (exchange force-closes winning shorts): about $2.05bn notional closed on Hyperliquid in five minutes that day [SNIPPET] — [arXiv 2603.15963](https://arxiv.org/pdf/2603.15963). It also occurred on Binance [SNIPPET] — [arXiv 2512.01112](https://arxiv.org/pdf/2512.01112). Hedged spot-long/perp-short books lost their short leg and were left unhedged [SNIPPET, industry commentary, no loss totals] — [Bitcoin Insider](https://www.bitcoininsider.org/article/296830/state-crypto-perpetual-swaps-2025)
- Funding can stay negative for long: SOL 2022 cost the short side 38 % of notional (table above) [OWN] — [archive](https://data.binance.vision/data/futures/um/monthly/fundingRate/SOLUSDT/SOLUSDT-fundingRate-2022-11.zip)

### Inferences
- Compression from 2021 to 2026 is about 90 % for BTC and 95 % for ETH (gross, 2026 being 11 months).
- On 1,000 EUR, 2026 BTC carry would have made about 19 EUR, less than a deposit at the ECB rate. For a German user it was not practically executable on Binance.
- As a paper-only account, carry is the one candidate here with a mechanical, observable income source. It would show small numbers, and a paper bot will not capture forced closure or exchange failure, so it would look safer than it is. Use BTC/ETH only, never SOL.
- Reopening triggers are plausible (funding jumped in 2024 after three quieter years), but nothing here shows this can be timed.

### Gaps
- BIS and arXiv full texts were not reachable; year-by-year tables of those papers are missing.
- Dated-futures (CME/Deribit) basis by year: no reliable free yearly series found.
- Current US T-bill yield not found. December 2026 funding not yet in the archive (monthly files only).

## Which signals have failed replication, or lost their effect?

### Takeaway
No alternative signal showed convincing after-cost evidence on BTC/ETH after 2022. Turn-of-month, buy-the-dip and ETH/BTC pairs trading failed in this researcher's own later-period check; ETF flows and Fear & Greed mostly follow price rather than lead it.

### Cited Findings

**Own check on daily closes [OWN]**: early period 2017.9-2021 versus later period 2022-2026.11. Rules are textbook versions fixed beforehand, not tuned. Net = 0.15 % per side (fee + slippage). — [Binance spot daily klines BTC](https://data.binance.vision/data/spot/monthly/klines/BTCUSDT/1d/BTCUSDT-1d-2026-11.zip), [ETH](https://data.binance.vision/data/spot/monthly/klines/ETHUSDT/1d/ETHUSDT-1d-2026-11.zip)

| Signal | 2017.9-2021 | 2022-2026.11 | Verdict |
|---|---|---|---|
| Turn of month (last day + first 3), BTC gross | +73 bp/day vs 17 (t 2.0) | **-9 bp vs +7 (t -0.9)** | sign flipped |
| Turn of month, ETH gross | +113 bp vs 18 (t 2.6) | **-16 bp vs +5 (t -0.9)** | sign flipped |
| Buy after a day below -5 %, hold 1 day, BTC / ETH net Sharpe | 0.46 / 0.75 | -0.02 / -0.07 | gone |
| Buy after 3 down days, hold 1 day, BTC / ETH net Sharpe | 0.80 / 1.07 | -0.19 / -0.29 | gone |
| RSI(2)<10, exit above SMA5, BTC / ETH net Sharpe | 0.27 / 0.16 | 0.10 / -0.09 | nothing |
| Same, only above SMA200, BTC / ETH net Sharpe | 0.12 / 0.27 | 0.63 / 0.22 | best survivor, but weak early and about 4-10 %/yr |
| ETH/BTC pair, z>2, 30 days (0.10 %/side per leg) net Sharpe | -0.85 | -0.49 | loses even gross |
| ETH/BTC pair, 60 days, net Sharpe | -0.30 | -0.25 | loses even gross |
| Buy and hold BTC / ETH Sharpe | 1.08 / 1.08 | 0.35 / 0.10 | yardstick |

- Weekdays (UTC, gross): Thursday was the weakest day in both periods for BTC (-20 bp t -1.2; -32 bp t -2.1) and ETH (-40 bp t -1.7; -42 bp t -1.8). Seven days x two coins were tested, so one t of -2.1 is within what chance produces [OWN] — [same data](https://data.binance.vision/data/spot/monthly/klines/BTCUSDT/1d/BTCUSDT-1d-2026-11.zip)

**Calendar**
- Baur et al. 2019, seven exchanges: time-varying calendar effects, no consistent or persistent pattern [SNIPPET] — [via Quantpedia, COMMERCIAL](https://quantpedia.com/are-there-any-simple-calendar-effects-in-bitcoin-market/)

**Spot-ETF flows** (data exist only since January 2024)
- DWF Labs, October 2026, 694 trading days [COMMERCIAL, market maker]: correlation of flows with the prior week's return 0.54, with the next five days 0.03, with the next day 0.08 [SNIPPET; gross correlations, no strategy] — [Cointelegraph](https://cointelegraph.com/news/bitcoin-etf-flows-follow-price-trends-dwf-labs)
- Contradicted by FalconX [COMMERCIAL], whose VAR reports short-term predictive power [SNIPPET, IS] — [FalconX](https://www.falconx.io/newsroom/what-can-spot-etf-flows-tell-us-about-the-trajectory-of-bitcoin-prices-a-preliminary-statistical-investigation)

**Fear & Greed**
- He et al. 2023 (Finance Research Letters): index predicts returns one day to one week, IS and OOS [SNIPPET of abstract; effect size and costs not seen] — [IDEAS](https://ideas.repec.org/a/eee/finlet/v58y2023ipas154461232300778x.html)
- Contradicted in practice by QuantInsti [COMMERCIAL, course seller], 2018-2026: holding only on Extreme Fear days -21.4 % **after costs** versus +415.2 % buy-and-hold; index "mostly tells you what Bitcoin has already done" [SNIPPET, backtest] — [QuantInsti](https://blog.quantinsti.com/crypto-sentiment-analysis/)

**Stablecoin supply**
- Wei (2018), as reported in a literature review: Tether issuance affects volume but not subsequent bitcoin returns [SNIPPET, secondary] — [MDPI review](https://www.mdpi.com/2674-1032/2/1/3)
- Ante, Fiedler, Strehle: positive abnormal returns in the 24 h around 565 issuances (April 2019-March 2020), size of issuance insignificant [SNIPPET, IS event study, gross] — [SSRN](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=3626969)
- Griffin & Shams 2020 link Tether flows to bitcoin returns; effect driven by one account holder in the 2017/18 boom [SNIPPET, IS] — [Journal of Finance](https://onlinelibrary.wiley.com/doi/10.1111/jofi.12903)

**On-chain**
- Stock-to-flow: OOS failure shown by Shelton (2024), as cited in a review; same review: ML/DL models rarely beat simple benchmarks OOS and edges often vanish after costs [SNIPPET, secondary] — [arXiv 2606.00071](https://arxiv.org/pdf/2606.00071)
- Guidolin & Ionta 2026: active users, hashrate and Google searches have OOS predictive power across 40 coins, for long-short portfolios; no statement on trading costs found [SNIPPET] — [IDEAS](https://ideas.repec.org/a/eee/intfin/v107y2026ics1042443126000016.html)
- No rigorous OOS after-cost test of MVRV or SOPR found.

**Funding / open interest as direction signal**
- Master's thesis: funding significant for BTC returns before 2024 (t -2.04), not after (t 0.69) [SNIPPET, unreviewed] — [SMU](https://ink.library.smu.edu.sg/cgi/viewcontent.cgi?article=1885&context=etd_coll)
- Inan: funding rates themselves are forecastable OOS (Jan 2024-March 2025, last 384 observations held out), direction hit rate 49-63 % depending on method and exchange [SNIPPET] — [SSRN 5576424](https://papers.ssrn.com/sol3/papers.cfm?abstract_id=5576424); trading fees reverse the profit according to a secondary write-up [SNIPPET, COMMERCIAL] — [securities.io](https://www.securities.io/bitcoin-funding-rates-forecasting-trading-costs/)

**Short-term reversal**
- Weekly reversal only in small illiquid coins; large liquid coins show momentum [SNIPPET] — [Prague working paper](https://ideas.repec.org/p/prg/jnlwps/v5y2023id5.003.html)
- 2026 preprint: gross edge about 1.3 bp per trade versus about 5 bp round-trip cost [SNIPPET] — [arXiv 2608.21888](https://arxiv.org/pdf/2608.21888)

**Pairs trading**
- Audit of 210 pairs that passed cointegration IS: OOS Sharpe -0.87 gross, -0.89 net [SNIPPET, private research page] — [Alpha Research](https://bryanvine.github.io/alpha-research/paper3.html)
- Contradicted by a 2026 Quantitative Finance paper: 229 pairs, best strategy OOS Sharpe 0.69 per pair, costs not visible [SNIPPET] — [EconPapers](https://econpapers.repec.org/RePEc:taf:quantf:v:26:y:2026:i:5:p:799-821)

### Inferences
- Published "it works" results cluster before 2022 and are often gross or in-sample. The own check shows the same break.
- For BTC/ETH/SOL (large, liquid), short-term reversal is the wrong side of the literature.

### Gaps
- Fear & Greed, stablecoin supply, ETF flows and on-chain data could not be downloaded here (hosts blocked), so no own test on them.
- Yearly effect sizes 2024/2025/2026 for these signals are not published in anything found.

## Which free data endpoints exist without a key, and what restrictions apply?

### Takeaway
The Binance archive is the best free source: no account, no key, funding from January 2020 and open interest from September 2020. It is licensed non-commercial, forbids re-hosting, and funding arrives only monthly, so a live signal needs another source.

### Cited Findings
Tested directly on 26.12.2026 from this cloud session, without login or key:

| Data | Path under data.binance.vision/data/ | First file | Update |
|---|---|---|---|
| Funding rates | `futures/um/monthly/fundingRate/BTCUSDT/` | 2020-01 | monthly only; December 2026 daily files return 404 |
| Open interest, long/short ratios, 5-min | `futures/um/daily/metrics/BTCUSDT/` | 2020-09-01 (ETH and SOL: 1,826 daily files, about since Dec. 2021) | daily, file for 25.12.2026 present |
| Futures klines | `futures/um/monthly/klines/BTCUSDT/1d/` | 2020-01 | monthly tested |
| Premium index (perp vs spot) | `futures/um/monthly/premiumIndexKlines/BTCUSDT/1d/`, also `daily/.../1m/` | 2020-01 | monthly, daily |
| Spot klines | `spot/monthly/klines/BTCUSDT/1d/` | 2017-08 | monthly tested |

— [example metrics file](https://data.binance.vision/data/futures/um/daily/metrics/BTCUSDT/BTCUSDT-metrics-2026-12-25.zip)

- Data quirks: timestamps in newer spot files are in microseconds, older ones in milliseconds; some open-interest rows are 0 and must be dropped [OWN] — [archive](https://data.binance.vision/data/spot/monthly/klines/BTCUSDT/1d/BTCUSDT-1d-2026-11.zip)
- Terms, version 1.1 of 21.12.2026: CC BY-NC-SA 4.0; personal trading with own funds and self-developed automated strategies allowed; **no hosting or redistribution of the datasets, no signal selling, no commercial bot platform**; shared derived work needs attribution to Binance Vision and the same licence [FULL for these sections] — [Binance Vision terms](https://data.binance.vision/Binance_Vision-Terms_of_Use.pdf)
- FAQ: automated download allowed, but geographic/IP blocks must not be circumvented [SNIPPET] — [Binance FAQ](https://github.com/binance/binance-public-data/blob/master/FAQ.md)
- The live futures API `fapi.binance.com` returned HTTP 451 (blocked location) from GitHub runners [SNIPPET, third-party report] — [GitHub PR](https://github.com/eltonaguiar/antigravity_review_Nov192026/pull/107)
- Fear & Greed: `https://api.alternative.me/fng/?limit=0` returns full history; attribution next to the display required, commercial use allowed; key requirement not stated in what was read [SNIPPET] — [alternative.me](https://alternative.me/crypto/fear-and-greed-index/)
- Stablecoin supply: `https://stablecoins.llama.fi/stablecoincharts/all`, public tier without key; official docs not seen, rate limit unknown [SNIPPET, secondary] — [apis.io](https://apis.io/apis/defillama/defillama-stablecoins-api/)
- Coin Metrics community API: no key, 10 requests per 6 s per IP, CC BY-NC 4.0 [SNIPPET] — [rate limits](https://docs.coinmetrics.io/cm-api-spec/rate-limits). One result says community access has limited assets and only **30 days of history** [SNIPPET, scope unclear] — [Coin Metrics docs](https://docs.coinmetrics.io/packages/coin-metrics-community-data)

### Inferences
- For a bot on GitHub Actions, archive open interest works with a one-day delay; current funding does not. Do not route around the 451 block.
- The repo and dashboard are public: do not commit raw Binance files there, and name Binance Vision as source for derived results.

### Gaps
- Live endpoints of OKX, Bybit, Kraken, Deribit, alternative.me, DefiLlama, Coin Metrics and Farside (ETF flows) were blocked in this session, so not verified. Whether they answer from GitHub runners is unknown.
- No free, documented ETF-flow API without key found.

## Is there robust evidence that such a signal improves a trend rule?

### Takeaway
No. No published study was found that adds funding, on-chain or sentiment filters to a crypto trend rule and shows an out-of-sample gain after costs. On the bot's own SMA20/50 4h rule, none of six fixed funding/open-interest filters beat the plain rule in 2024-2026; all six had a lower Sharpe.

### Cited Findings

**Own filter test [OWN]**: long/flat, SMA20 > SMA50 on 4h closes, BTC/ETH/SOL at one third each, no stop-loss or sizing (differs from the live bot), net of 0.15 % per side. Decision at bar close, return from the next bar. Six filters fixed before running, all reported. Last column: 95 % block-bootstrap interval (30-day blocks) for the Sharpe difference to the plain rule, 2024-2026.11. The base rule itself was chosen on 2020-2026 data, so its absolute returns are IS. — data: [spot 4h](https://data.binance.vision/data/spot/monthly/klines/BTCUSDT/4h/BTCUSDT-4h-2026-11.zip), [funding](https://data.binance.vision/data/futures/um/monthly/fundingRate/BTCUSDT/BTCUSDT-fundingRate-2026-11.zip), [open interest](https://data.binance.vision/data/futures/um/daily/metrics/BTCUSDT/BTCUSDT-metrics-2026-11-30.zip)

| Rule | 2021-2023 return p.a. / Sharpe / max drawdown | 2024-2026.11 return p.a. / Sharpe / max drawdown | Sharpe difference 2024-26 |
|---|---|---|---|
| **Plain trend rule** | 87.1 % / 1.40 / -62 % | **3.7 % / 0.28 / -40 %** | - |
| No long if 7-day funding > 30 % p.a. | 42.9 % / 1.02 / -62 % | 0.9 % / 0.19 / -39 % | -0.52 to +0.18 |
| No long if funding in top 10 % of past year | 82.4 % / 1.46 / -62 % | -6.3 % / -0.05 / -40 % | -1.01 to +0.07 |
| Half size if funding in top 10 % | 85.7 % / 1.45 / -62 % | -1.2 % / 0.13 / -40 % | -0.43 to +0.04 |
| Long only if 7-day funding > 0 | 38.5 % / 0.91 / -67 % | 0.6 % / 0.18 / -42 % | -0.34 to +0.13 |
| Long only if open interest rose over 7 days | 54.7 % / 1.17 / -57 % | -12.9 % / -0.43 / -36 % | -1.60 to +0.05 |
| Long only if open interest fell over 7 days | 65.8 % / 1.36 / -49 % | -8.3 % / -0.38 / -51 % | -1.73 to +0.21 |

- Plain rule by year (net): 2021 +382 %, 2022 -47 %, 2023 +156 %, 2024 +25 %, 2025 -9 %, 2026 (to Nov) -3 % [OWN] — [same data](https://data.binance.vision/data/spot/monthly/klines/BTCUSDT/4h/BTCUSDT-4h-2026-11.zip)
- The "overheated funding" filter is the textbook trap: slightly better in 2021-2023 (Sharpe 1.46 vs 1.40), worse in 2024-2026 (-0.05 vs 0.28) [OWN] — [same data](https://data.binance.vision/data/futures/um/monthly/fundingRate/BTCUSDT/BTCUSDT-fundingRate-2026-11.zip)
- Over the whole 2021-2026.11 period, "long only if funding > 0" was worse than the plain rule with an interval below zero (-0.54 to -0.04) [OWN] — [same data](https://data.binance.vision/data/futures/um/monthly/fundingRate/BTCUSDT/BTCUSDT-fundingRate-2026-11.zip)
- Bitcoin Century post: ETF-flow filter plus price confirmation gave smaller drawdowns, but in the single available cycle; the author calls it a candidate signal, not a conclusion [SNIPPET, IS, exact figures not seen] — [Substack](https://thebitcoincentury.substack.com/p/did-spot-etf-flow-give-bitcoin-a)
- Large test of about 15,000 technical rules: no positive OOS returns for bitcoin, positive for other coins [SNIPPET] — [Hudson & Urquhart](https://centaur.reading.ac.uk/85715/8/Hudson-Urquhart2019_Article_TechnicalTradingAndCryptocurre.pdf)

### Inferences
- Do not add a funding, open-interest, sentiment or calendar filter to the bot. The honest reading is "no evidence of benefit"; most intervals include zero, so harm is not proven either (except funding > 0 over the full period).
- If something is to be tried, run it as a separate paper account with the rule written down first: (a) BTC/ETH carry, expected 2-5 % on notional, (b) nothing else from this list has earned a slot.
- The plain trend rule itself was close to flat after costs in 2024-2026. A filter from this list does not fix that.

### Gaps
- Not tested with the bot's stop-loss, position sizing or daily lock.
- Sentiment, stablecoin, on-chain and ETF filters untested here for lack of data access.
- No multiple-testing correction applied; not needed for the conclusion because no filter won.
