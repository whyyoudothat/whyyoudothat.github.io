"""Einmalig: baut start.json aus dem Stand des Hetzner-Servers vom 26.12.2026, 22:40 UTC."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import bot
from datetime import datetime, timezone
ZEIT = int(datetime(2026, 12, 26, 22, 40, tzinfo=timezone.utc).timestamp() * 1000)
PREISE = {"BTC": 49155.33, "ETH": 1572.12, "SOL": 59.83}
def pos(m, e, s): return {"menge": m, "einstieg": e, "stop": s}
def konto(bar, hoch, start, trades, gew, umsatz, p=None, sperre=(), zinsen=0.0):
    z = bot.neues_konto(); z.update(bargeld=bar, hoechststand=hoch, tag="2026-12-26", tag_start=start, trades=trades,
        gewinner=gew, gebuehren=umsatz * bot.GEBUEHR, positionen=p or {}, sperre=list(sperre), zinsen=zinsen); return z
K = {"bot": konto(258.1041164041998, 1031.2701750364, 830.8900867381998, 44, 5, 24349.3, {
        "BTC": pos(0.00428756, 45148.76, 43306.32960130414), "ETH": pos(0.10869157, 1479.44, 1406.954023432308),
        "SOL": pos(3.03489654, 57.21, 54.624534479311926)}),
     "k2": konto(944.2607902811001, 1004.2833871271001, 944.2607902811001, 9, 1, 4130.13, sperre=("BTC", "ETH", "SOL")),
     "x2": konto(-296.1758934416855, 1008.9273212702565, 952.0525846842839, 12, 1, 11291.4, {
        "BTC": pos(0.00937357, 45130.99, 43288.559601304136), "ETH": pos(0.2369813, 1480.03, 1407.544023432308),
        "SOL": pos(6.58466543, 57.19, 54.60453447931192)}, zinsen=0.545166111684539)}
V = {"bot": ("2026-11-12", "845.98 "*16 + "842.94 841.02 845.91 845.45 836.62 820.12 820.12 820.12 820.12 820.12 820.12 820.12 820.12 820.19 824.59 825.71 812.99 810.60 810.60 810.60 810.60 812.35 803.30 787.04 815.91 804.44 823.29 830.78 821.31"),
     "k2": ("2026-11-12", "1000 "*16 + "995.89 994.79 999.84 999.49 989.02 983.11 983.11 983.11 983.11 983.11 983.11 983.11 983.11 983.04 988.45 989.64 974.63 974.63 974.63 974.63 974.63 976.57 965.97 944.26 944.26 944.26 944.26 944.26 944.26"),
     "x2": ("2026-11-12", "1000 "*16 + "992.14 988.68 999.91 999.09 986.39 932.02 932.02 932.02 932.02 932.02 932.02 932.02 932.02 931.85 941.02 944.14 915.84 910.38 910.38 910.38 910.38 914.23 893.48 855.76 919.77 894.76 936.12 951.81 931.11")}
# Vom alten Bot protokolliert (Zeit UTC); aeltere Trades liegen auf dem PC des Nutzers
J = {"bot": """19 12:01 Kauf ETH 1562.34 0.09999041|19 20:00 Kauf SOL 59.86 3.01132643|20 20:01 Kauf BTC 46890.05 0.00451072
21 11:05 Verkauf BTC 45065.49 0.00451072 -8.23|21 12:01 Kauf BTC 45148.76 0.00428756|21 13:53 Verkauf ETH 1481.04 0.09999041 -8.13
21 16:01 Kauf ETH 1479.44 0.10869157|21 19:23 Verkauf SOL 57.16 3.01132643 -8.13|21 20:00 Kauf SOL 57.21 3.03489654""",
     "k2": """19 12:00 Kauf ETH 1561.99 0.1202239|19 20:00 Kauf SOL 59.9 3.62133044|20 20:01 Kauf BTC 46890.04 0.00542294
21 11:32 Verkauf BTC 44980.46 0.00542294 -10.36|21 14:30 Verkauf ETH 1479.26 0.1202239 -9.95|21 19:24 Verkauf SOL 57.12 3.62133044 -10.07""",
     "x2": """19 12:00 Kauf ETH 1562.11 0.22459701|19 20:00 Kauf SOL 59.89 6.74989897|20 20:00 Kauf BTC 46891.81 0.01014106
21 11:04 Verkauf BTC 45070.32 0.01014106 -18.47|21 12:01 Kauf BTC 45130.99 0.00937357|21 14:31 Verkauf ETH 1479.25 0.22459701 -18.61
21 16:00 Kauf ETH 1480.03 0.2369813|21 19:25 Verkauf SOL 57.13 6.74989897 -18.63|21 20:01 Kauf SOL 57.19 6.58466543"""}
start = int(datetime(2026, 11, 12, tzinfo=timezone.utc).timestamp() * 1000)
for n, z in K.items():
    w = V[n][1].split(); assert len(w) == 45, (n, len(w))
    z["verlauf"] = {bot.datum(start + i * bot.TAG): float(x) for i, x in enumerate(w)}
    assert abs(bot.wert(z, PREISE) - float(w[-1])) < 0.02, (n, bot.wert(z, PREISE))
    for t in J[n].replace("\n", "|").split("|"):
        x = t.split(); e = {"zeit": f"2026-12-{x[0]} {x[1]}", "art": x[2], "coin": x[3], "preis": float(x[4]), "menge": float(x[5]),
                            "grund": "Stop" if x[2] == "Verkauf" else "Aufwärtstrend"}
        if len(x) > 6: e["gewinn"] = float(x[6])
        z["journal"].append(e)
h4 = bot.kerzen("BTC", "4h", start, ZEIT // bot.H4 * bot.H4)
btc = {}
for t in sorted(h4): btc[bot.datum(t)] = h4[t][3]
# Kurs beim gemeinsamen Start (12.11., 20:00 UTC)
btc["2026-11-12"] = h4[start + 5 * bot.H4][0]
bot.speichern({"hinweis": "Nur Spielgeld", "zeit": ZEIT, "preise": PREISE, "btc": btc, "konten": K},
              os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "start.json"))
