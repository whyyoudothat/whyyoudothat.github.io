"""Live-Papiertest: liest oeffentliche Daten, simuliert Kaeufe. Gibt nie Geld aus.

python3 bot.py --until 2026-12-22T18:00:00+01:00 --data data
"""
import argparse
import asyncio
import collections
import datetime as dt
import json
import os
import pickle
import sqlite3
import time
from dataclasses import dataclass

import aiohttp

import strategy as S
from core import Book, Exit, curve_reserve_usd, tweet_ref

DEX = "https://api.dexscreener.com"
GT = "https://api.geckoterminal.com/api/v2/networks/solana/new_pools?include=base_token&page=%d"
PUMP = "https://frontend-api-v3.pump.fun"
SOL = "So11111111111111111111111111111111111111112"
STABLE = {SOL, "EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v"}


@dataclass
class Coin:
    mint: str
    symbol: str
    name: str
    born: float
    src: str
    creator: str = ""
    cluster: int = 1
    tweet: str = ""
    tweet_ts: float = 0
    first: float = 0        # erster Kurs
    first_t: float = 0
    price: float = 0
    mcap: float = 0
    reserve: float = 0
    b5: int = 0
    peak: float = 0         # bestaetigter Hoechstkurs (zwei Beobachtungen, mind. 20 s Abstand)
    peak_t: float = 0
    peak_mcap: float = 0
    prev: tuple = (0, 0, 0)
    graduated: float = 0
    due: float = 0


class Bot:
    def __init__(self, data, until):
        os.makedirs(data, exist_ok=True)
        self.dir, self.until = data, until
        self.db = sqlite3.connect(f"{data}/run.sqlite")
        self.db.executescript("""
          PRAGMA journal_mode=WAL;
          CREATE TABLE IF NOT EXISTS snaps(mint,t,price,mcap,reserve,b5,s5,v5);
          CREATE TABLE IF NOT EXISTS signals(t,book,mint,symbol,taken,mcap,age,cluster,tweet);
          CREATE TABLE IF NOT EXISTS equity(t,book,usd);
          CREATE TABLE IF NOT EXISTS gaps(t0,t1);""")
        self.coins, self.sol, self.start = {}, 0.0, time.time()
        self.ideas = collections.defaultdict(list)
        self.tweets, self.fired = {}, set()
        self.stats = collections.Counter()
        usd = S.EUR_USD
        self.books = {b: Book(S.START_EUR * usd, S.STAKE_EUR * usd, S.MAX_OPEN, S.LATENCY, S.STALE,
                              exit=S.EXITS.get(b, Exit())) for b in S.NAMES}
        self.pause, self.old = 0.0, collections.defaultdict(set)     # old: fruehere Kurse je Coin
        p = f"{data}/state.pkl"
        if os.path.exists(p):
            with open(p, "rb") as f:   # nur eigene Datei
                st = pickle.load(f)
            self.__dict__.update({k: st[k] for k in ("coins", "ideas", "tweets", "stats", "books", "start", "sol", "fired")})
            self.db.execute("INSERT INTO gaps VALUES(?,?)", (st["saved"], time.time()))
            self.log(f"fortgesetzt nach {time.time() - st['saved']:.0f}s Pause")

    def log(self, *a):
        print(dt.datetime.now().strftime("%H:%M:%S"), *a, flush=True)

    def save(self):
        st = {k: getattr(self, k) for k in ("coins", "ideas", "tweets", "stats", "books", "start", "sol", "fired")}
        st["saved"] = time.time()
        with open(f"{self.dir}/state.tmp", "wb") as f:
            pickle.dump(st, f)
        os.replace(f"{self.dir}/state.tmp", f"{self.dir}/state.pkl")
        self.db.commit()

    # ---- Ereignisse -------------------------------------------------------
    def add(self, mint, symbol, name, born, src, creator=""):
        if mint in self.coins:
            return
        now = time.time()
        c = self.coins[mint] = Coin(mint, symbol or "?", name or "", born, src, creator, due=now + 20)
        k = S.key(name) or S.key(symbol)
        if k:
            seen = self.ideas[k] = [x for x in self.ideas[k] if now - x[0] < S.CLUSTER_WINDOW]
            seen.append((now, creator or mint))
            c.cluster = len({x[1] for x in seen})
        if mint in self.tweets:
            self.link(mint, self.tweets[mint])
        self.stats["coins_" + src] += 1
        if now - born < 120:
            for b in S.on_create(c):
                self.signal(b, c, now)

    def link(self, mint, url):
        r = tweet_ref(url)
        if not r:
            return
        self.tweets[mint] = url
        c = self.coins.get(mint)
        if c and not c.tweet:
            c.tweet, c.tweet_ts = url, r[2]
            self.stats["tweets"] += 1

    def signal(self, book, c, t):
        b = self.books[book]
        # Spam-Schutz: jede Idee (gleicher Name) hoechstens einmal; Zufall zaehlt je Coin
        idea = c.mint if book == "zufall" else S.key(c.name) or c.mint
        if c.mint in b.orders or c.mint in b.open or (book, idea) in self.fired:
            return
        self.fired.add((book, idea))
        ok = b.signal(c.mint, c.symbol, t)
        self.db.execute("INSERT INTO signals VALUES(?,?,?,?,?,?,?,?,?)",
                        (t, book, c.mint, c.symbol, int(ok), c.mcap, t - c.born, c.cluster, c.tweet))
        c.due = min(c.due, t + 5)

    def quote(self, c, pairs, t):
        best = None
        for x in pairs:
            for so in (x.get("info") or {}).get("socials") or []:
                self.link(c.mint, so.get("url"))
            for w in (x.get("info") or {}).get("websites") or []:
                self.link(c.mint, w.get("url"))
            if not x.get("priceUsd") or x["quoteToken"]["address"] not in STABLE:
                continue
            liq = (x.get("liquidity") or {}).get("usd") or 0
            if best is None or liq > best[0]:
                best = (liq, x)
        if not best:
            return
        liq, x = best
        price, mcap = float(x["priceUsd"]), float(x.get("marketCap") or x.get("fdv") or 0)
        if price <= 0 or mcap <= 0:
            return
        if price != c.price and price in self.old[c.mint]:      # Quelle liefert zwischendurch alte Kurse
            self.stats["veraltet"] += 1
            return
        self.old[c.mint].add(price)
        reserve = liq / 2 if "liquidity" in x else curve_reserve_usd(mcap, self.sol)
        m5 = (x.get("txns") or {}).get("m5") or {}
        s = dict(price=price, mcap=mcap, b5=m5.get("buys", 0), s5=m5.get("sells", 0),
                 v5=(x.get("volume") or {}).get("m5") or 0, reserve=reserve,
                 curve=x["dexId"] == "pumpfun" and "liquidity" not in x)
        phantom = mcap > S.MAX_RATIO * reserve
        first = not c.first and not phantom
        if first:
            c.first, c.first_t = price, t
        if (price, s["b5"]) != (c.price, c.b5):
            self.db.execute("INSERT INTO snaps VALUES(?,?,?,?,?,?,?,?)",
                            (c.mint, round(t, 1), price, mcap, round(reserve, 1), s["b5"], s["s5"], s["v5"]))
        if phantom:             # Kurs steht nur auf dem Papier: Position ist unverkaeuflich
            c.price, c.mcap, c.reserve, c.b5 = price, mcap, 0, s["b5"]
            for b in self.books.values():
                p = b.open.get(c.mint)
                b.tick(c.mint, t, p.entry if p else price, 0)
            return
        c.price, c.mcap, c.reserve, c.b5 = price, mcap, reserve, s["b5"]
        if first:
            c.prev, c.peak, c.peak_mcap, c.peak_t = (t, price, mcap), price, mcap, t
        elif t - c.prev[0] >= 20:
            lo = min(price, c.prev[1])
            if lo > c.peak:
                c.peak, c.peak_mcap, c.peak_t = lo, min(mcap, c.prev[2]), t
            c.prev = (t, price, mcap)
        for b in self.books.values():
            b.tick(c.mint, t, price, reserve)
        for b in S.on_quote(c, s, t, first):
            self.signal(b, c, t)

    def interval(self, c, t):
        age = t - c.born
        if any(c.mint in b.open or c.mint in b.orders for b in self.books.values()):
            return 8
        if age < 900:
            return 10 if c.b5 >= 20 else 20 if age < 600 else 60
        if c.graduated and age < 7200:
            return 10
        if age < 3600:
            return 60 if c.mcap > 5000 else 300
        return 120 if c.mcap > 10_000 else 900

    # ---- Quellen ----------------------------------------------------------
    async def get(self, url):
        async with self.http.get(url) as r:
            self.stats["http"] += 1
            if r.status == 429:
                self.stats["http_429"] += 1
                raise RuntimeError("429")
            r.raise_for_status()
            return await r.json(content_type=None)

    async def forever(self, name, fn, every):
        while True:
            try:
                await fn()
                wait = every
            except asyncio.CancelledError:
                raise
            except Exception as e:
                self.stats["err_" + name] += 1
                if self.stats["err_" + name] % 20 == 1:
                    self.log("FEHLER", name, repr(e)[:200])
                wait = max(every, 15 if "429" in str(e) else 3)
            await asyncio.sleep(wait)

    async def stream(self):
        proxy = os.environ.get("HTTPS_PROXY")
        async with self.http.ws_connect("wss://pumpportal.fun/api/data", heartbeat=20, proxy=proxy) as ws:
            await ws.send_json({"method": "subscribeNewToken"})
            await ws.send_json({"method": "subscribeMigration"})
            while True:
                m = await ws.receive(timeout=180)
                if m.type != aiohttp.WSMsgType.TEXT:
                    raise RuntimeError(f"stream zu: {m.type}")
                d = json.loads(m.data)
                if d.get("txType") == "create":
                    self.add(d["mint"], d.get("symbol"), d.get("name"), time.time(), "stream", d.get("traderPublicKey", ""))
                elif d.get("mint") in self.coins:
                    self.coins[d["mint"]].graduated = time.time()
                    self.stats["graduated"] += 1

    async def discover(self):
        for page in (1, 2):
            j = await self.get(GT % page)
            names = {x["id"]: x["attributes"] for x in j.get("included", []) if x["type"] == "token"}
            for x in j["data"]:
                i = x["relationships"]["base_token"]["data"]["id"]
                a = names.get(i) or {}
                born = dt.datetime.fromisoformat(x["attributes"]["pool_created_at"].replace("Z", "+00:00")).timestamp()
                if i[7:] not in STABLE:
                    self.add(i[7:], a.get("symbol"), a.get("name"), born, "gecko")
            await asyncio.sleep(8)

    async def profiles(self):
        for x in await self.get(DEX + "/token-profiles/latest/v1"):
            if x["chainId"] == "solana":
                for u in x.get("links") or []:
                    self.link(x["tokenAddress"], u.get("url"))

    async def pump(self):
        for x in await self.get(PUMP + "/coins/currently-live?offset=0&limit=50&sort=created_timestamp&order=DESC"):
            self.link(x["mint"], x.get("twitter"))

    async def solprice(self):
        self.sol = float((await self.get(PUMP + "/sol-price"))["solPrice"])

    async def quotes(self):
        t = time.time()
        if t < self.pause or not self.sol:
            return
        due = sorted((c for c in self.coins.values() if c.due <= t), key=lambda c: c.due)
        hot = [c for c in due if self.interval(c, t) <= 10]
        batch = (hot + [c for c in due if self.interval(c, t) > 10])[:90]
        self.stats["rueckstand"] = len(due) - len(batch)

        async def one(cs):
            for c in cs:
                c.due = t + self.interval(c, t)
            by = collections.defaultdict(list)
            try:
                for x in await self.get(DEX + "/tokens/v1/solana/" + ",".join(c.mint for c in cs)):
                    by[x["baseToken"]["address"]].append(x)
            except Exception as e:
                self.pause = time.time() + (10 if "429" in str(e) else 1)
                self.stats["err_quotes"] += 1
                return
            now = time.time()
            for c in cs:
                if c.mint in by:
                    self.quote(c, by[c.mint], now)
        await asyncio.gather(*(one(batch[i:i + 30]) for i in range(0, len(batch), 30)))
        for b in self.books.values():
            b.expire(time.time())

    async def minute(self):
        t = time.time()
        if not self.sol:
            return
        q = {m: (self.coins[m].price, self.coins[m].reserve) for b in self.books.values() for m in b.open}
        eq = {n: b.equity(q) for n, b in self.books.items()}
        self.db.executemany("INSERT INTO equity VALUES(?,?,?)", [(t, n, v) for n, v in eq.items()])
        self.save()
        seen = [c for c in self.coins.values() if c.first]
        st = dict(zeit=dt.datetime.now().isoformat(timespec="seconds"), coins=len(self.coins), mit_kurs=len(seen),
                  x2=sum(c.peak >= 2 * c.first for c in seen), x10=sum(c.peak >= 10 * c.first for c in seen),
                  eur={n: round(v / S.EUR_USD, 2) for n, v in eq.items()},
                  trades={n: [len(b.closed), len(b.open)] for n, b in self.books.items()}, stats=dict(self.stats))
        with open(f"{self.dir}/status.json", "w") as f:
            json.dump(st, f, indent=1)

    async def run(self):
        to = aiohttp.ClientTimeout(total=20)
        async with aiohttp.ClientSession(trust_env=True, timeout=to, headers={"User-Agent": "paper-sim/1.0"}) as self.http:
            jobs = [("sol", self.solprice, 30), ("stream", self.stream, 1), ("gecko", self.discover, 50),
                    ("profiles", self.profiles, 10), ("pump", self.pump, 60), ("quotes", self.quotes, 1),
                    ("minute", self.minute, 60)]
            tasks = [asyncio.create_task(self.forever(*j)) for j in jobs]
            self.log("laeuft bis", dt.datetime.fromtimestamp(self.until))
            await asyncio.sleep(max(0, self.until - time.time()))
            for x in tasks:
                x.cancel()
            await asyncio.gather(*tasks, return_exceptions=True)
            await self.minute()
            self.log("FERTIG")


if __name__ == "__main__":
    a = argparse.ArgumentParser()
    a.add_argument("--until", required=True)
    a.add_argument("--data", default="data")
    a = a.parse_args()
    asyncio.run(Bot(a.data, dt.datetime.fromisoformat(a.until).timestamp()).run())
