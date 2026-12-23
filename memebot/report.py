"""Auswertung des Papiertests: python3 report.py data  -> data/bericht.html + Text."""
import datetime as dt
import html
import json
import pickle
import sqlite3
import statistics as st
import sys
import zoneinfo

import bot
import strategy as S

sys.modules["__main__"].Coin = bot.Coin     # im Lauf unter __main__ gespeichert
D = sys.argv[1] if len(sys.argv) > 1 else "data"
TZ = zoneinfo.ZoneInfo("Europe/Berlin")
s = pickle.load(open(f"{D}/state.pkl", "rb"))
db = sqlite3.connect(f"{D}/run.sqlite")
esc = lambda x: html.escape(str(x))
de = lambda x, n=0: f"{x:,.{n}f}".replace(",", "_").replace(".", ",").replace("_", ".")
hm = lambda t: dt.datetime.fromtimestamp(t, TZ).strftime("%H:%M")
coins, books = list(s["coins"].values()), s["books"]
eq = {b: [(t, v / S.EUR_USD) for t, v in db.execute("SELECT t,usd FROM equity WHERE book=? ORDER BY t", (b,))] for b in S.NAMES}
final = {b: v[-1][1] for b, v in eq.items()}
t0, t1 = s["start"], s["saved"]
gaps = [(a, b) for a, b in db.execute("SELECT * FROM gaps")]

# Echter Anstieg: zwei Beobachtungen (>= 20 s Abstand) mit mind. 1.000 $ Liquiditaet auf der SOL-Seite.
# Ohne diese Bedingung zaehlen Coins mit, deren Kurs nach Abzug der Liquiditaet nur noch auf dem Papier steht.
# Ein Marktwert vom ueber 500-fachen der Liquiditaet ist ein Scheinkurs (z. B. 864 Mrd. $ bei 1.903 $).
MIN_RES, MAX_RATIO = 1000, 500
# Vergleichswert ist der erste handelbare Kurs, nicht der erste Kurs ueberhaupt (sonst z. B. 42.022x bei USDT).
real, prev, had, last, base = {}, {}, set(), {}, {}
for m, t, price, mcap, res in db.execute("SELECT mint,t,price,mcap,reserve FROM snaps ORDER BY t"):
    last[m] = res
    if res < MIN_RES or mcap > MAX_RATIO * res:
        prev.pop(m, None)
        continue
    had.add(m)
    base.setdefault(m, (price, t))
    if m not in prev:
        prev[m] = (t, price, mcap)
    elif t - prev[m][0] >= 20:
        lo = min((price, mcap), prev[m][1:])
        real[m] = max(real.get(m, (0, 0)), lo)
        prev[m] = (t, price, mcap)
quoted = [c for c in coins if c.first and c.first_t - c.born < 900]
seen = [c for c in coins if c.mint in base and base[c.mint][1] - c.born < 900]
meme, rest = [c for c in seen if S.is_meme(c)], [c for c in seen if not S.is_meme(c)]
mult = lambda c: max(1, real.get(c.mint, (0, 0))[0] / base[c.mint][0]) if c.mint in base else 1
rugged = {m for m in had if last[m] < 100}
fake = [c for c in quoted if c.peak / c.first >= 2 and mult(c) < 2]
groups = {"Meme-Hinweis": meme, "Übrige Coins": rest, "Alle": seen}
steps = [2, 5, 10, 50]
def row(cs):
    return [len(cs)] + [sum(mult(c) >= k for c in cs) for k in steps] + [sum(c.mint in rugged for c in cs)]
rows = {g: row(cs) for g, cs in groups.items()}
delays = sorted(c.born - c.tweet_ts for c in coins if c.tweet_ts and 0 < c.born - c.tweet_ts < 86400)
bot_first = {(b, m): t for t, b, m in db.execute("SELECT t,book,mint FROM signals WHERE taken=1")}

summary = {}
for b, k in books.items():
    c = k.closed
    w = [x for x in c if x["pnl"] > 0]
    summary[b] = dict(eur=final[b], pct=final[b] / S.START_EUR * 100 - 100, trades=len(c), offen=len(k.open), gewinner=len(w),
                      best=max((x["pnl"] for x in c), default=0) / S.EUR_USD, worst=min((x["pnl"] for x in c), default=0) / S.EUR_USD,
                      tief=min(v for _, v in eq[b]))
print(json.dumps(dict(von=hm(t0), bis=hm(t1), coins=len(coins), gruppen=rows, buecher=summary,
      scheinanstiege=len(fake), ideen=len({S.key(c.name) for c in meme}), tweets=len(delays), delay_median=st.median(delays) if delays else None, delay_20s=sum(d <= 20 for d in delays),
      luecken=[round(b - a) for a, b in gaps], stats=dict(s["stats"])), indent=1, ensure_ascii=False))

# ---- Diagramm ---------------------------------------------------------------
W, H, L, R, T, B = 880, 320, 52, 150, 14, 28
lo = min(min(v for _, v in e) for e in eq.values()); hi = max(max(v for _, v in e) for e in eq.values())
step = next(k for k in (10, 25, 50, 100, 200, 500, 1000, 5000) if (hi - lo) / k <= 6)
lo, hi = int(lo // step) * step, (int(hi // step) + 1) * step
X = lambda t: L + (t - t0) / max(1, t1 - t0) * (W - L - R)
Y = lambda v: T + (hi - v) / (hi - lo) * (H - T - B)
svg = []
for v in range(lo, hi + 1, step):
    svg.append(f'<line x1="{L}" x2="{W-R}" y1="{Y(v):.1f}" y2="{Y(v):.1f}" class="grid"/><text x="{L-8}" y="{Y(v)+4:.1f}" text-anchor="end">{de(v)} €</text>')
if lo < 300 < hi:
    svg.append(f'<line x1="{L}" x2="{W-R}" y1="{Y(300):.1f}" y2="{Y(300):.1f}" class="ref"/>')
h = dt.datetime.fromtimestamp(t0, TZ).replace(minute=0, second=0, microsecond=0) + dt.timedelta(hours=1)
while h.timestamp() < t1:
    svg.append(f'<text x="{X(h.timestamp()):.1f}" y="{H-8}" text-anchor="middle">{h:%H:%M}</text>'); h += dt.timedelta(hours=1)
ends = sorted(((Y(final[b]), b) for b in S.NAMES)); y = -99
for i, b in enumerate(S.NAMES, 1):
    pts = eq[b][:: max(1, len(eq[b]) // 400)] + eq[b][-1:]
    svg.append(f'<polyline class="l s{i}" points="' + " ".join(f"{X(t):.1f},{Y(v):.1f}" for t, v in pts) + '"/>')
    svg.append(f'<circle class="d s{i}" r="4.5" cx="{X(t1):.1f}" cy="{Y(final[b]):.1f}"/>')
for yy, b in ends:
    y = max(yy + 4, y + 16)
    svg.append(f'<text class="lab" x="{X(t1)+10:.1f}" y="{y:.1f}">{S.NAMES[b]}</text>')
hover = json.dumps({"t": [round(X(t), 1) for t, _ in eq[S.MAIN]], "z": [hm(t) for t, _ in eq[S.MAIN]],
                    "v": [[round(v, 2) for _, v in eq[b]] for b in S.NAMES], "n": list(S.NAMES.values())}, ensure_ascii=False)

def table(head, body):
    return '<div class="scroll"><table><tr>' + "".join(f"<th>{x}</th>" for x in head) + "</tr>" + \
        "".join("<tr>" + "".join(f"<td>{x}</td>" for x in r) + "</tr>" for r in body) + "</table></div>"
eur = lambda v: f"{'+' if v > 0 else '−' if v < 0 else ''}{de(abs(v), 2)} €"
link = lambda m, sym: f'<a href="https://gmgn.ai/sol/token/{esc(m)}" rel="noopener noreferrer nofollow">{esc(sym)[:24]}</a>'
main = summary[S.MAIN]
short = lambda d: f"{de(d)} Sekunden" if d < 120 else f"{de(d/60)} Minuten" if d < 7200 else f"{de(d/3600, 1)} Stunden"
top = sorted(seen, key=mult, reverse=True)[:15]
import pruefung as P
import replay as R
snaps = db.execute("SELECT mint,t,price,mcap,reserve,b5,s5,v5 FROM snaps ORDER BY t").fetchall()
good = P.clean(snaps)
rnd = {m for m, in db.execute("SELECT mint FROM signals WHERE book='zufall'")}
a, b_ = P.run(s, snaps, rnd), P.run(s, good, rnd)
print("Nachrechnung alle Kurse:", {k: round(v[0], 2) for k, v in a.items()}, "ohne veraltete:", {k: round(v[0], 2) for k, v in b_.items()})
check = f"""<h2>Nachprüfung: veraltete Kurse</h2>
<p>Die Datenquelle lieferte zwischendurch alte Kurse ({de((1 - len(good) / len(snaps)) * 100, 1)} % aller Werte). Das fiel erst nach dem Lauf auf. Deshalb wurde der Lauf mit denselben Regeln nachgerechnet, einmal mit allen Kursen und einmal ohne die alten.</p>
{table(["Strategie", "Live", "Nachgerechnet, alle Kurse", "Nachgerechnet, ohne alte Kurse"], [[S.NAMES[k], de(final[k], 2) + " €", de(a[k][0], 2) + " €", de(b_[k][0], 2) + " €"] for k in S.NAMES])}
<p>Die Nachrechnung trifft den Live-Lauf nicht exakt. Beim Zufall ist die Abweichung groß, sein Endwert ist deshalb nicht belastbar.</p>
"""
page = f"""<!DOCTYPE html><html lang="de"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Meme-Coin-Papiertest</title><style>
:root{{color-scheme:light;--bg:#fff;--ink:#191919;--mut:#666;--grid:#e6e6e6;--s1:#257de0;--s2:#f47230;--s3:#00b894;--s4:#f2a600}}
@media(prefers-color-scheme:dark){{:root{{color-scheme:dark;--bg:#191919;--ink:#efefef;--mut:#9c9c9c;--grid:#333;--s1:#338ced;--s2:#e76624;--s3:#00a888;--s4:#d28e05}}}}
body{{background:var(--bg);color:var(--ink);font:16px/1.55 system-ui,sans-serif;max-width:920px;margin:0 auto;padding:32px 20px}}
h1{{font-size:26px;margin:0 0 4px}}h2{{font-size:19px;margin:38px 0 8px}}p{{margin:8px 0;max-width:70ch}}.mut{{color:var(--mut)}}
.hero{{font-size:54px;font-weight:650;line-height:1.1;margin:22px 0 4px}}a{{color:inherit}}.scroll{{overflow-x:auto}}
table{{border-collapse:collapse;width:100%;font-size:14px;font-variant-numeric:tabular-nums}}th{{text-align:right;font-weight:500;color:var(--mut)}}
td{{text-align:right}}th,td{{padding:7px 10px;border-bottom:1px solid var(--grid);white-space:nowrap}}th:first-child,td:first-child{{text-align:left;padding-left:0}}
svg text{{font-size:12px;fill:var(--mut)}}svg .lab{{fill:var(--ink)}}.grid{{stroke:var(--grid)}}.ref{{stroke:var(--mut);stroke-width:1.5;stroke-dasharray:6 4}}
.l{{fill:none;stroke-width:2;stroke-linejoin:round}}.d{{stroke:var(--bg);stroke-width:2}}
{"".join(f".l.s{i}{{stroke:var(--s{i})}}.d.s{i}{{fill:var(--s{i})}}.k.s{i}{{background:var(--s{i})}}" for i in range(1,5))}
.k{{display:inline-block;width:14px;height:3px;vertical-align:middle;margin-right:6px}}.leg span{{margin-right:18px;font-size:14px}}
#tip{{position:absolute;display:none;pointer-events:none;background:var(--bg);border:1px solid var(--grid);padding:8px 10px;font-size:13px;white-space:pre;top:10px}}
.wrap{{position:relative}}</style>
<h1>Meme-Coin-Papiertest</h1><p class="mut">{dt.datetime.fromtimestamp(t0, TZ):%d.%m.%Y}, {hm(t0)} bis {hm(t1)} Uhr. Spielgeld, es wurde nichts gekauft.</p>
<div class="hero">300 € → {de(main['eur'], 2)} €</div>
<p>Ergebnis der Hauptstrategie „{S.NAMES[S.MAIN]}“ ({'+' if main['pct'] >= 0 else '−'}{de(abs(main['pct']), 1)} %) nach Gebühren. Sie stand vor dem Start fest.</p>
<h2>Verlauf der vier Strategien</h2><div class="leg">{"".join(f'<span><i class="k s{i}"></i>{n}</span>' for i, n in enumerate(S.NAMES.values(), 1))}</div>
<div class="wrap"><svg id="c" viewBox="0 0 {W} {H}" width="100%" role="img" aria-label="Depotwert der vier Strategien über den Tag">{"".join(svg)}<line id="x" y1="{T}" y2="{H-B}" class="ref" visibility="hidden"/></svg><div id="tip"></div></div>
<p class="mut">Gestrichelt: Startwert 300 €.</p>
{table(["Strategie", "Endwert", "Trades", "davon im Plus", "Bester", "Schlechtester", "Tiefststand"],
 [[S.NAMES[b], de(v['eur'], 2) + " €", v['trades'] + v['offen'], v['gewinner'], eur(v['best']), eur(v['worst']), de(v['tief'], 2) + " €"] for b, v in summary.items()])}
{check}<h2>Wie viele Coins sind wirklich gestiegen?</h2>
<p>{de(len(coins))} neue Coins entdeckt, {de(len(seen))} davon waren in den ersten 15 Minuten handelbar (mindestens 1.000 $ Liquidität). Gezählt wird der Höchststand gegenüber dem ersten handelbaren Kurs, und nur, solange man noch hätte verkaufen können. Die Meme-Hinweise verteilen sich auf {de(len({S.key(c.name) for c in meme}))} verschiedene Ideen.</p>
{table(["Gruppe", "Coins", "ab 2×", "ab 5×", "ab 10×", "ab 50×", "Keine Liquidität mehr"], [[g] + [de(x) + (f' <span class="mut">({de(x/r[0]*100, 1)} %)</span>' if i and r[0] else '') for i, x in enumerate(r)] for g, r in rows.items()])}
<p>Weitere {de(len(fake))} Coins zeigten auf dem Papier mindestens 2×, waren aber beim Start- oder Höchstkurs kaum handelbar: Die Liquidität fehlte ganz oder weitgehend.</p>
<h2>Größte echte Anstiege</h2>
{table(["Coin", "Entdeckt", "Höchststand", "Marktwert am Hoch", "Jetzt gegenüber Hoch", "Meme-Hinweis", "Gekauft von"],
 [[link(c.mint, c.symbol), hm(c.first_t), de(mult(c), 1) + "×", de(real.get(c.mint, (0, 0))[1]) + " $", "wertlos" if c.mint in rugged else "−" + de(max(0, 1 - c.price / (base[c.mint][0] * mult(c))) * 100) + " %", "ja" if S.is_meme(c) else "nein",
   ", ".join(S.NAMES[b] for b in S.NAMES if (b, c.mint) in bot_first) or "–"] for c in top])}
<h2>Vom Tweet zum Coin</h2>
<p>{f"Bei {de(len(delays))} Coins war ein Tweet verlinkt, der höchstens 24 Stunden alt war. Die Hälfte davon erschien innerhalb von {short(st.median(delays))} nach dem Tweet, {de(sum(d <= 20 for d in delays))} innerhalb von 20 Sekunden." if delays else "Kein Coin mit einem frischen Tweet-Link gefunden."}</p>
<h2>Alle Trades der Hauptstrategie</h2>
{table(["Coin", "Kauf", "Verkauf", "Höchststand", "Grund", "Ergebnis"],
 [[link(x['mint'], x['symbol']), hm(x['opened']), hm(x['closed']), (de(x['peak'] / x['entry'], 1) + "×" if x['peak'] / x['entry'] < 1000 else "Scheinkurs"), dict(stop="Verlustgrenze", trailing="Rückgang vom Hoch", zeit="60 Minuten um", tot="keine Kurse mehr").get(x['reason'], x['reason']), eur(x['pnl'] / S.EUR_USD)] for x in books[S.MAIN].closed]) if books[S.MAIN].closed else "<p>Keine abgeschlossenen Trades.</p>"}
<h2>So wurde gerechnet</h2>
<p>„Kurve abgeschlossen“ kauft Coins, die von pump.fun in den freien Handel gewechselt sind. „Rücksetzer kaufen“ kauft nach mindestens 40 % Rückgang, wenn wieder mehr gekauft als verkauft wird. „Schneller Gewinn“ kauft bei hohem Andrang. „Zufall“ kauft blind.</p>
<p>Einsatz 15 € je Coin, höchstens 10 gleichzeitig. Verkauf bei 35 % Verlust, zur Hälfte bei +100 %, der Rest bei 35 % unter dem Hoch oder nach 60 Minuten. „Schneller Gewinn“ verkauft dagegen fast alles bei +30 %, bei 20 % Verlust oder nach 10 Minuten. Kosten: 2,25 % je Kauf und Verkauf, dazu 0,30 $ je Transaktion und der eigene Einfluss auf den Kurs. Umrechnung mit angenommenen 1,15 $ je Euro.</p>
<p>Die kostenlosen Kurse sind bis zu 30 Sekunden alt. Gekauft und verkauft wird deshalb erst zu einem Kurs, der mindestens 30 Sekunden nach dem Signal kam. Fehlgeschlagene Transaktionen und Steuern sind nicht enthalten. Ein einzelner Tag sagt wenig über andere Tage aus.</p>
<p>Twitter/X wurde nicht direkt durchsucht, weil der Zugang Geld kosten kann. „Meme-Hinweis“ heißt: Mehrere Ersteller launchen dieselbe Idee innerhalb von 30 Minuten, oder ein Tweet von höchstens 24 Stunden ist verlinkt. Der Link kann auch erst später bekannt geworden sein.</p>
<p>{f"Unterbrechungen im Lauf: {len(gaps)}, zusammen {short(sum(b - a for a, b in gaps))}." if gaps else "Der Lauf hatte keine Unterbrechung."}</p>
<script>const d={hover},c=document.getElementById('c'),x=document.getElementById('x'),t=document.getElementById('tip');
c.onpointermove=e=>{{const r=c.getBoundingClientRect(),p=(e.clientX-r.left)*{W}/r.width;let i=0;d.t.forEach((v,j)=>{{if(Math.abs(v-p)<Math.abs(d.t[i]-p))i=j}});
x.setAttribute('x1',d.t[i]);x.setAttribute('x2',d.t[i]);x.setAttribute('visibility','visible');t.style.display='block';
t.textContent=d.z[i]+' Uhr\\n'+d.n.map((n,k)=>n+': '+(d.v[k][i]??0).toFixed(2).replace('.',',')+' €').join('\\n');
const l=d.t[i]*r.width/{W};t.style.left=(l>r.width/2?l-t.offsetWidth-12:l+12)+'px'}};c.onpointerleave=()=>{{t.style.display='none';x.setAttribute('visibility','hidden')}};</script></html>"""
open(f"{D}/bericht.html", "w").write(page)
