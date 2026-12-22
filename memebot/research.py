"""Sucht Regeln auf aufgezeichneten Daten: mittlerer Ertrag je Trade, getrennt nach erster und zweiter Haelfte.

Jeder Coin wird einzeln gerechnet (ohne Kapitalgrenze). Eine Variante taugt nur etwas, wenn BEIDE Haelften
im Plus sind und das nicht an einem einzelnen Glueckstreffer haengt.
"""
import collections
import statistics as st
import sys

import replay
import strategy as S
from core import Book, Costs, Exit

s, snaps = replay.load(sys.argv[1] if len(sys.argv) > 1 else "data")
sol, coins = s["sol"], s["coins"]
P = collections.defaultdict(list)
for m, *x in snaps:
    P[m].append(x)
mid = (snaps[0][0 + 1] + snaps[-1][1]) / 2

def curve(x):
    return replay.on_curve(x[2], x[3], sol)
def mom(lo, hi, buys, ratio, age=900, vol=3000):
    return lambda c, x, pk: (30 <= x[0] - c.born <= age and lo <= x[2] <= hi and x[4] >= buys and x[4] >= ratio * x[5]
                             and x[6] >= vol and x[1] >= .8 * pk and x[3] >= 1000 and x[2] < 500 * x[3])
def on(f):
    return lambda c, x, pk: f(c, x, pk) and curve(x)
def dip(c, x, pk):    # Rueckkehr nach Einbruch
    return x[0] - c.born <= 3600 and x[2] >= 6000 and x[1] <= .6 * pk and x[4] >= 40 and x[4] >= 1.3 * x[5] and x[3] >= 1000
def migrated(c, x, pk):  # hat die Kurve abgeschlossen und hat echte Liquiditaet
    return bool(c.graduated) and x[0] > c.graduated and x[0] - c.born < 7200 and x[3] >= 8000 and x[2] < 60 * x[3] and x[4] >= 40
ENTRY = {
    "live-regel": mom(6e3, 1e5, 40, 1.3), "kurve": on(mom(6e3, 1e5, 40, 1.3)),
    "kurve frueh 3-8k": on(mom(3e3, 8e3, 30, 1.5)), "kurve spaet 12k+": on(mom(12e3, 1e5, 100, 1.2)),
    "kurve viel vol": on(mom(6e3, 1e5, 150, 1.5, 900, 10000)), "kurve alt 1h": on(lambda c, x, p: x[0] - c.born > 600 and mom(6e3, 1e5, 60, 1.2, 3600)(c, x, p)),
    "dip kurve": on(dip), "abgeschlossen": migrated,
}
EXIT = {
    "wie live": Exit(), "weit, 4h": Exit(stop=-.6, tp1=3, tp1_frac=.4, trail=.5, trail_from=1, max_age=14400, dead_after=1800),
    "schnell +30%": Exit(stop=-.2, tp1=.3, tp1_frac=.99, trail=.15, trail_from=.2, max_age=600), "halten 4h": Exit(stop=-.95, tp1=1e9, trail=.99, trail_from=1e9, max_age=14400, dead_after=1800),
}

def run(m, i, ex, lat=30.0, costs=Costs()):
    b = Book(1e6, 17.25, 9, lat, 150, costs, ex)
    xs = P[m]; b.signal(m, "", xs[i][0]); last = None
    for t, pr, _, res, *_ in xs[i:]:
        while last and t - last[0] > 40 and (b.open or b.orders):    # unveraenderter Kurs gilt weiter
            last = (last[0] + 30, *last[1:]); b.tick(m, *last)
        b.tick(m, t, pr, res); last = (t, pr, res)
        if b.closed: break
    while last and (b.open or b.orders) and last[0] < snaps[-1][1]:
        last = (last[0] + 60, *last[1:]); b.tick(m, *last)
        if b.orders and last[0] - xs[i][0] > 200: break
    if b.closed: return b.closed[0]["pnl"] / 17.25
    if b.open:
        return b.equity({m: last[1:]}) / 17.25 - 1e6 / 17.25
    return None

def signals(rule):
    out, seen = [], set()
    for m, xs in P.items():
        c = coins.get(m)
        if not c: continue
        pk = 0
        for i, x in enumerate(xs):
            pk = max(pk, x[1])
            if rule(c, x, pk): out.append((x[0], m, i)); break
    for t, m, i in sorted(out):
        k = S.key(coins[m].name) or m
        if k not in seen: seen.add(k); yield t, m, i

print(f"{'Einstieg':18s} {'Ausstieg':14s} {'n':>4s} {'Mittel':>7s} {'1.Haelfte':>9s} {'2.Haelfte':>9s} {'ohne Top3':>9s} {'Median':>7s} {'Plus%':>5s}")
for en, rule in ENTRY.items():
    sig = list(signals(rule))
    for exn, ex in EXIT.items():
        r = [(t, v) for t, m, i in sig if (v := run(m, i, ex)) is not None]
        if len(r) < 8: print(en, exn, "zu wenige", len(r)); continue
        a, b, v = [v for t, v in r if t < mid], [v for t, v in r if t >= mid], sorted(v for _, v in r)
        f = lambda z: f"{st.mean(z) * 100:+8.1f}%" if z else "       -"
        print(f"{en:18s} {exn:14s} {len(v):4d} {f(v)} {f(a)} {f(b)} {f(v[:-3])} {f([st.median(v)])} {sum(x > 0 for x in v) / len(v) * 100:4.0f}")
