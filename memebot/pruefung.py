"""Rechnet einen Lauf nach und laesst dabei veraltete Kurse weg.

python3 pruefung.py data [lauf1]

DexScreener liefert zwischendurch aeltere Kurse (A, B, wieder exakt A). Als veraltet gilt ein Kurs, der exakt
einem frueher gesehenen gleicht, nachdem schon ein neuerer da war. Nachtraeglich geschrieben (23.12.2026),
nachdem der Fehler im Ergebnis von Lauf 2 auffiel; die Kaufregeln bleiben unveraendert.
Mit "roh" wird zuerst geprueft, ob die Nachrechnung das Live-Ergebnis ueberhaupt trifft.
"""
import sys

import replay as R
import strategy as S
from core import Book, Exit


def clean(snaps):
    seen, last, out = {}, {}, []
    for x in snaps:
        m, p = x[0], x[2]
        old = seen.setdefault(m, set())
        if p != last.get(m) and p in old:
            continue
        old.add(p)
        last[m] = p
        out.append(x)
    return out


def run(s, snaps, zufall):
    usd, sol, coins = S.EUR_USD, s["sol"], s["coins"]
    books = {b: Book(S.START_EUR * usd, S.STAKE_EUR * usd, S.MAX_OPEN, S.LATENCY, S.STALE, exit=S.EXITS.get(b, Exit())) for b in S.NAMES}
    last, prev, peak, fired, beat = {}, {}, {}, set(), 0
    for m, t, price, mcap, res, b5, s5, v5 in snaps:
        c = coins.get(m)
        if not c:
            continue
        while beat and t - beat >= 10:      # unveraenderte Kurse sind nicht gespeichert: letzten Kurs wiederholen
            beat += 10
            for b in books.values():
                for k in {*b.orders, *b.open}:
                    if k in last:
                        b.tick(k, beat, *last[k])
                b.expire(beat)
        beat = beat or t
        if mcap > S.MAX_RATIO * res:
            last[m] = (price, 0)
            for b in books.values():
                b.tick(m, t, b.open[m].entry if m in b.open else price, 0)
            continue
        last[m] = (price, res)
        if m not in prev:
            prev[m], peak[m] = (t, price), price
        elif t - prev[m][0] >= 20:
            peak[m] = max(peak[m], min(price, prev[m][1]))
            prev[m] = (t, price)
        for b in books.values():
            b.tick(m, t, price, res)
        c.peak = peak[m]
        q = dict(price=price, mcap=mcap, b5=b5, s5=s5, v5=v5, reserve=res, curve=R.on_curve(mcap, res, sol))
        sig = [b for b in S.on_quote(c, q, t, False)]
        if m in zufall and ("zufall", m) not in fired:
            sig.append("zufall")
        for b in sig:
            idea = (b, m if b == "zufall" else S.key(c.name) or m)
            if idea not in fired:
                fired.add(idea)
                books[b].signal(m, c.symbol, t)
    return {b: (k.equity(last) / usd, len(k.closed) + len(k.open), sum(x["pnl"] > 0 for x in k.closed),
                max((x["pnl"] for x in k.closed), default=0) / usd) for b, k in books.items()}


def climbs(s, snaps):
    """Anstieg gegenueber dem ersten handelbaren Kurs (mind. 1.000 $ Liquiditaet), hoechstens 15 min nach Start."""
    first, prev, top = {}, {}, {}
    for m, t, p, mc, r, *_ in snaps:
        c = s["coins"].get(m)
        if not c or r < 1000 or mc > S.MAX_RATIO * r:
            prev.pop(m, None)
            continue
        if m not in first:
            first[m] = (p, t - c.born)
        if m not in prev:
            prev[m] = (t, p)
        elif t - prev[m][0] >= 20:
            top[m] = max(top.get(m, 0), min(p, prev[m][1]))
            prev[m] = (t, p)
    k = {m: max(1, top.get(m, 0) / p) for m, (p, a) in first.items() if a < 900}
    out = {}
    for g, f in (("Meme-Hinweis", lambda m: S.is_meme(s["coins"][m])), ("Alle", lambda m: True)):
        v = [x for m, x in k.items() if f(m)]
        out[g] = [len(v)] + [sum(x >= n for x in v) for n in (2, 5, 10, 50)]
    return out, sorted(((round(x, 1), s["coins"][m].symbol) for m, x in k.items()), reverse=True)[:8]


if __name__ == "__main__":
    s, raw = R.load(sys.argv[1])
    good = clean(raw)
    print(f"Kurse {len(raw)}, veraltet {len(raw) - len(good)}")
    for name, snaps in (("roh", raw), ("bereinigt", good)):
        print(name)
        if "lauf1" in sys.argv[2:]:
            for r, v in R.replay(s, snaps).items():
                print(f"  {r:16s} {v['eur']:7.2f} EUR  Trades {v['trades']:3d}  im Plus {v['plus']:3d}")
        else:
            import sqlite3
            db = sqlite3.connect(f"file:{sys.argv[1]}/run.sqlite?mode=ro", uri=True)
            z = {m for m, in db.execute("SELECT mint FROM signals WHERE book='zufall'")}
            for b, v in run(s, snaps, z).items():
                print(f"  {b:16s} {v[0]:7.2f} EUR  Trades {v[1]:3d}  im Plus {v[2]:3d}  bester {v[3]:+.2f}")
        print("  Anstiege ab 2/5/10/50x:", *climbs(s, snaps))
