"""Spielt aufgezeichnete Kurse erneut durch, um Regeln zu vergleichen, ohne den Live-Lauf anzufassen.

python3 replay.py data [ab_unixzeit]

Betrugsfilter "kurve": nur Coins kaufen, die beim Signal noch auf der pump.fun-Bonding-Kurve liegen.
Dort kann der Ersteller keine Liquiditaet abziehen. Festgelegt am 22.12.2026 nach ca. 2 h Lauf;
aussagekraeftig sind deshalb nur Daten NACH diesem Zeitpunkt.
"""
import pickle
import sqlite3
import sys

import bot
import strategy as S
from core import Book, curve_reserve_usd

FILTER_SINCE = 1797936900   # 2026-12-22 11:55 MEZ


def load(d):
    sys.modules["__main__"].Coin = bot.Coin
    with open(f"{d}/state.pkl", "rb") as f:
        s = pickle.load(f)
    db = sqlite3.connect(f"file:{d}/run.sqlite?mode=ro", uri=True)
    return s, db.execute("SELECT mint,t,price,mcap,reserve,b5,s5,v5 FROM snaps ORDER BY t").fetchall()


def on_curve(mcap, reserve, sol):
    return abs(reserve / max(1, curve_reserve_usd(mcap, sol)) - 1) < 0.08   # Spielraum fuer SOL-Kurs


def replay(s, snaps, since=0, latency=S.LATENCY):
    usd, sol = S.EUR_USD, s["sol"]
    rules = {"momentum": (False, False), "meme": (True, False), "momentum+kurve": (False, True), "meme+kurve": (True, True)}
    books = {r: Book(S.START_EUR * usd, S.STAKE_EUR * usd, S.MAX_OPEN, latency, S.STALE) for r in rules}
    last, fired, peak, prev, beat = {}, set(), {}, {}, 0
    for m, t, price, mcap, res, b5, s5, v5 in snaps:
        c = s["coins"].get(m)
        if not c:
            continue
        # unveraenderte Kurse werden nicht gespeichert: letzten Kurs alle 10 s wiederholen
        if t - beat >= 10:
            beat = t
            for b in books.values():
                for k in {*b.orders, *b.open}:
                    if k in last:
                        b.tick(k, t, *last[k])
        last[m] = (price, res)
        if m not in prev:
            prev[m], peak[m] = (t, price), price
        elif t - prev[m][0] >= 20:
            peak[m] = max(peak[m], min(price, prev[m][1]))
            prev[m] = (t, price)
        for b in books.values():
            b.tick(m, t, price, res)
        c.peak = peak[m]
        if t < since or not S.has_momentum(c, dict(price=price, mcap=mcap, b5=b5, s5=s5, v5=v5), t):
            continue
        for r, (need_meme, need_curve) in rules.items():
            idea = (r, S.key(c.name) or m)
            if idea in fired or (need_meme and not S.is_meme(c)) or (need_curve and not on_curve(mcap, res, sol)):
                continue
            fired.add(idea)
            books[r].signal(m, c.symbol, t)
    return {r: dict(eur=b.equity(last) / usd, trades=len(b.closed) + len(b.open), plus=sum(x["pnl"] > 0 for x in b.closed),
                    total=sum(x["proceeds"] < 0.1 * x["cost"] for x in b.closed)) for r, b in books.items()}


if __name__ == "__main__":
    s, snaps = load(sys.argv[1])
    for name, since in (("ganzer Lauf", 0), ("seit Filterfestlegung", FILTER_SINCE)):
        print(name)
        for r, v in replay(s, snaps, since).items():
            print(f"  {r:16s} {v['eur']:7.2f} EUR  Trades {v['trades']:3d}  im Plus {v['plus']:3d}  Totalverlust {v['total']:3d}")
