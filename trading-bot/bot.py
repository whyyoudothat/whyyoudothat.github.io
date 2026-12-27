#!/usr/bin/env python3
"""Papier-Bot fuer BTC, ETH und SOL. NUR SPIELGELD: keine Boerse, kein Konto, keine Schluessel.

Der Bot muss nicht dauernd laufen. Jeder Start holt alle 5-Minuten-Kerzen seit dem letzten Lauf
und spielt sie der Reihe nach ab. Wann und wie oft er startet, aendert am Ergebnis nichts.

    python3 bot.py run       nachholen, was seit dem letzten Lauf passiert ist
    python3 bot.py status    Kontostaende anzeigen

Regel (alle Konten): SMA 20 ueber SMA 50 auf 4-Stunden-Kerzen = investiert, sonst Bargeld.
Stop bei 2 x ATR(14). Unterschiede stehen in KONTEN. Anleitung: README.md
"""
import http.client
import json
import math
import os
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime, timezone

QUELLE = "https://data-api.binance.vision/api/v3/klines"  # oeffentliche Kurse, ohne Schluessel
COINS = ["BTC", "ETH", "SOL"]
M5, H4, TAG = 300_000, 14_400_000, 86_400_000
FENSTER = 299            # so viele fertige 4h-Kerzen sah auch der alte Bot
ATR_MULT = 2.0
STOP_SCHLUPF = 0.001     # Stops werden 0,1 % schlechter ausgefuehrt (am alten Bot gemessen: rund 0,13 %)
GEBUEHR = 0.001          # wird mitgezaehlt, aber getrennt ausgewiesen (der alte Bot kannte keine)
ZINS_JAHR = 0.10         # X2: geliehenes Spielgeld
NOTAUS = 50.0            # Prozent unter dem Hoechststand
EINGESTELLT = 3 * TAG    # so lange keine Kerze: der Coin gilt als gestrichen
STAND = os.environ.get("BOT_STAND", os.path.join(os.path.dirname(os.path.abspath(__file__)), "stand.json"))

KONTEN = {
    "bot": {"name": "Bot", "risiko": 1.0, "deckel": 40.0, "hebel": 1.0, "tageslimit": 3.0, "nachkauf": True},
    "k2": {"name": "K2", "risiko": 1.0, "deckel": 40.0, "hebel": 1.0, "tageslimit": 3.0, "nachkauf": False},
    "x2": {"name": "X2", "risiko": 2.0, "deckel": 80.0, "hebel": 2.0, "tageslimit": 6.0, "nachkauf": True},
}


class Fehler(Exception):
    pass


def datum(ms):
    return datetime.fromtimestamp(ms / 1000, timezone.utc).strftime("%Y-%m-%d")


def uhr(ms):
    return datetime.fromtimestamp(ms / 1000, timezone.utc).strftime("%Y-%m-%d %H:%M")


# ---------------------------------------------------------------- Kurse

def _abruf(parameter):
    url = QUELLE + "?" + urllib.parse.urlencode(parameter)
    for versuch in range(5):
        try:
            with urllib.request.urlopen(url, timeout=20) as antwort:
                return json.load(antwort)
        except (OSError, ValueError, http.client.HTTPException) as fehler:
            if isinstance(fehler, urllib.error.HTTPError) and fehler.code == 400:
                return []                   # Coin gibt es nicht mehr
            letzter = fehler
            time.sleep(2 ** versuch)
    raise Fehler(f"Kurse nicht erreichbar: {letzter}")


def kerzen(coin, intervall, von, bis):
    """Fertige Kerzen mit Beginn in [von, bis): {beginn: (open, high, low, close)}"""
    schritt, raus = {"5m": M5, "4h": H4}[intervall], {}
    while von < bis:
        teil = _abruf({"symbol": coin + "USDT", "interval": intervall, "startTime": von,
                       "endTime": bis - 1, "limit": 1000})
        for k in teil:
            werte = tuple(float(x) for x in k[1:5])
            if not all(math.isfinite(w) and w > 0 for w in werte) or not werte[2] <= min(werte) <= max(werte) <= werte[1]:
                raise Fehler(f"Unplausible Kerze bei {coin}: {k[:5]}")
            raus[int(k[0])] = werte
        if len(teil) < 1000:
            break
        von = int(teil[-1][0]) + schritt
    return raus


def markt_laden(von, bis):
    return {c: {"m5": kerzen(c, "5m", von, bis), "h4": kerzen(c, "4h", von // H4 * H4 - (FENSTER + 5) * H4, bis // H4 * H4)}
            for c in COINS}


# ---------------------------------------------------------------- Signal

def signal(h4, grenze):
    """Aus den 4h-Kerzen, die bei `grenze` fertig sind: (soll investiert sein?, ATR). None = Kerze fehlt."""
    if grenze - H4 not in h4:
        return None
    zeiten = sorted(z for z in h4 if z < grenze)[-FENSTER:]
    if len(zeiten) < 60:
        return None
    k = [h4[z] for z in zeiten]
    schluss = [x[3] for x in k]
    spannen = [max(k[i][1] - k[i][2], abs(k[i][1] - schluss[i - 1]), abs(k[i][2] - schluss[i - 1]))
               for i in range(1, len(k))]
    atr = sum(spannen[:14]) / 14
    for s in spannen[14:]:
        atr = (atr * 13 + s) / 14
    return sum(schluss[-20:]) / 20 > sum(schluss[-50:]) / 50, atr


# ---------------------------------------------------------------- Konto

def neues_konto(kapital=1000.0):
    return {"bargeld": kapital, "positionen": {}, "sperre": [], "hoechststand": kapital, "notaus": False,
            "tag": "", "tag_start": kapital, "tagessperre": False, "zinsen": 0.0, "gebuehren": 0.0,
            "trades": 0, "gewinner": 0, "verlauf": {}, "journal": []}


def wert(z, preise):
    return z["bargeld"] + sum(p["menge"] * preise[c] for c, p in z["positionen"].items())


def verkaufen(z, coin, preis, grund, zeit):
    p = z["positionen"].pop(coin)
    gewinn = p["menge"] * (preis - p["einstieg"])
    z["bargeld"] += p["menge"] * preis
    z["gebuehren"] += p["menge"] * preis * GEBUEHR
    z["trades"] += 1
    z["gewinner"] += gewinn > 0
    z["journal"].append({"zeit": uhr(zeit), "art": "Verkauf", "coin": coin, "preis": round(preis, 4),
                         "menge": p["menge"], "gewinn": round(gewinn, 2), "grund": grund})


def kaufen(z, regel, coin, preis, abstand, preise, zeit):
    kapital = wert(z, preise)
    offen = kapital - z["bargeld"]
    if abstand <= 0 or kapital <= 0:
        return
    menge = min(kapital * regel["risiko"] / 100 / abstand, kapital * regel["deckel"] / 100 / preis,
                (kapital * regel["hebel"] - offen) / preis)
    menge = math.floor(menge * 1e8) / 1e8
    if menge <= 0:
        return
    z["bargeld"] -= menge * preis
    z["gebuehren"] += menge * preis * GEBUEHR
    z["positionen"][coin] = {"menge": menge, "einstieg": preis, "stop": preis - abstand}
    z["journal"].append({"zeit": uhr(zeit), "art": "Kauf", "coin": coin, "preis": round(preis, 4),
                         "menge": menge, "stop": round(preis - abstand, 4), "grund": "Aufwärtstrend"})


def grenzen_pruefen(z, regel, preise, zeit):
    kapital = wert(z, preise)
    z["hoechststand"] = max(z["hoechststand"], kapital)
    if not z["notaus"] and (1 - kapital / z["hoechststand"]) * 100 > NOTAUS:
        z["notaus"] = True
        for coin in list(z["positionen"]):
            verkaufen(z, coin, preise[coin], "Notaus", zeit)
    if (1 - kapital / z["tag_start"]) * 100 > regel["tageslimit"]:
        z["tagessperre"] = True


def schritt(z, regel, zeit, kerze, signale):
    """Eine 5-Minuten-Kerze. kerze: {coin: (o, h, l, c)}, signale: {} oder {coin: (soll, atr)}"""
    preise = {c: k[0] for c, k in kerze.items()}
    if regel["hebel"] > 1 and z["bargeld"] < 0:
        zins = -z["bargeld"] * ZINS_JAHR * M5 / (365 * TAG)
        z["bargeld"] -= zins
        z["zinsen"] += zins
    if datum(zeit) != z["tag"]:
        z["tag"], z["tag_start"], z["tagessperre"] = datum(zeit), wert(z, preise), False
    grenzen_pruefen(z, regel, preise, zeit)

    def stop(coin, kurs):
        p = z["positionen"].get(coin)
        if p and kurs <= p["stop"]:
            verkaufen(z, coin, min(p["stop"], preise[coin]) * (1 - STOP_SCHLUPF), "Stop", zeit)
            if not regel["nachkauf"]:
                z["sperre"].append(coin)

    for coin in COINS:                      # schon unter dem Stop eroeffnet?
        stop(coin, preise[coin])
    for coin in COINS:
        if not signale.get(coin):
            continue
        soll, atr = signale[coin]
        if not soll and coin in z["sperre"]:
            z["sperre"].remove(coin)
        if coin in z["positionen"] and not soll:
            verkaufen(z, coin, preise[coin], "Trend vorbei", zeit)
        elif coin not in z["positionen"] and soll and not (z["notaus"] or z["tagessperre"] or coin in z["sperre"]):
            kaufen(z, regel, coin, preise[coin], atr * ATR_MULT, preise, zeit)
    for coin in COINS:                      # Stop innerhalb der Kerze
        stop(coin, kerze[coin][2])
    preise = {c: k[3] for c, k in kerze.items()}
    grenzen_pruefen(z, regel, preise, zeit)
    z["verlauf"][datum(zeit)] = round(wert(z, preise), 2)


def luecke(m, zeit, bis, letzter):
    """Ersatz fuer eine fehlende 5-Minuten-Kerze: der letzte Kurs. Zeigt die 4h-Kerze ein tieferes Tief als alle
    vorhandenen 5-Minuten-Kerzen, lag es in der Luecke. Dann zaehlt es, damit kein Stop uebersehen wird."""
    start = zeit // H4 * H4
    gross = m["h4"].get(start) if start + H4 <= bis else None
    tiefs = [m["m5"][z][2] for z in range(start, start + H4, M5) if z in m["m5"]]
    tief = gross[2] if gross and tiefs and gross[2] < min(tiefs) else letzter
    return letzter, letzter, min(letzter, tief), letzter


def abspielen(stand, markt, bis):
    """Spielt alle 5-Minuten-Kerzen von stand['zeit'] bis `bis` ab."""
    letzte = stand["preise"]
    gesehen = stand.setdefault("gesehen", {c: stand["zeit"] for c in COINS})
    warten = stand.setdefault("warten", {})
    for zeit in range(stand["zeit"], bis, M5):
        kerze = {}
        for c in COINS:                     # fehlt eine Kerze (Handelspause), gilt der letzte Kurs
            echt = markt[c]["m5"].get(zeit)
            kerze[c] = echt or luecke(markt[c], zeit, bis, letzte[c])
            letzte[c] = kerze[c][3]
            if echt:
                gesehen[c] = zeit
            if zeit % H4 == 0:
                neu = signal(markt[c]["h4"], zeit)
                if neu:
                    warten[c] = list(neu)
        # In einer Handelspause kann niemand handeln: Das Signal wartet auf die erste echte Kerze.
        signale = {c: warten.pop(c) for c in list(warten) if gesehen[c] == zeit}
        for name, z in stand["konten"].items():
            schritt(z, KONTEN[name], zeit, kerze, signale)
            for c in COINS:
                if zeit - gesehen[c] >= EINGESTELLT and c in z["positionen"]:
                    verkaufen(z, c, letzte[c], "Handel eingestellt", zeit)
        stand["btc"][datum(zeit)] = letzte["BTC"]
    stand["zeit"] = bis


def grenze_finden(stand, markt, bis):
    """Nur so weit spielen, wie die Kurse aller Coins vollstaendig sind. Den Rest holt der naechste Lauf."""
    ende = {c: max(markt[c]["m5"], default=stand.get("gesehen", {}).get(c, stand["zeit"]) - M5) + M5 for c in COINS}
    aktiv = [c for c in COINS if ende[c] > max(ende.values()) - EINGESTELLT]
    bis = min([bis] + [ende[c] for c in aktiv])
    for c in aktiv:                         # Luecke in der laufenden 4h-Kerze: erst aufloesen, wenn diese fertig ist
        bis = next((z for z in range(max(bis // H4 * H4, stand["zeit"]), bis, M5) if z not in markt[c]["m5"]), bis)
    grenze = (bis - 1) // H4 * H4            # letzte 4h-Grenze, an der noch gehandelt wuerde
    if grenze >= stand["zeit"] and any(grenze - H4 not in markt[c]["h4"] and
                                       any(grenze - H4 <= z < grenze for z in markt[c]["m5"]) for c in aktiv):
        bis = grenze                        # die Boerse liefert die 4h-Kerze noch nicht
    return bis


# ---------------------------------------------------------------- Datei und Start

def laden(pfad=STAND):
    """Eine fehlende oder kaputte Datei ist ein Fehler. Es wird NIE still ein neues Konto angelegt."""
    try:
        with open(pfad, encoding="utf-8") as f:
            stand = json.load(f)
        if set(stand["konten"]) != set(KONTEN) or stand["zeit"] % M5 or not isinstance(stand["btc"], dict):
            raise ValueError("Inhalt passt nicht")
        if stand["zeit"] > time.time() * 1000 or not all(0 < stand["preise"][c] < math.inf for c in COINS):
            raise ValueError("Zeit oder Kurse passen nicht")
        for z in stand["konten"].values():
            if set(neues_konto()) - set(z) or not math.isfinite(wert(z, stand["preise"])):
                raise ValueError("Ein Konto ist beschaedigt")
        return stand
    except (OSError, ValueError, KeyError, TypeError) as fehler:
        raise Fehler(f"{pfad} ist nicht lesbar ({fehler}). Es wird nicht gehandelt.")


def speichern(stand, pfad=STAND):
    with open(pfad + ".neu", "w", encoding="utf-8") as f:
        json.dump(stand, f, ensure_ascii=False, indent=1, allow_nan=False)
    os.replace(pfad + ".neu", pfad)


def anzeigen(stand):
    print(f"Stand {uhr(stand['zeit'])} UTC, nur Spielgeld")
    for name, z in stand["konten"].items():
        w = wert(z, stand["preise"])
        print(f"  {KONTEN[name]['name']:4s} {w:8.2f} EUR ({(w / 10 - 100):+6.2f} %) | {z['trades']} Trades, {z['gewinner']} mit Gewinn"
              f" | mit Gebuehren {w - z['gebuehren']:8.2f} EUR | offen: {', '.join(z['positionen']) or 'nichts'}"
              + (" | NOTAUS" if z["notaus"] else ""))


def main(befehl):
    stand = laden()
    if befehl == "run":
        bis = int(time.time() * 1000 - 20_000) // M5 * M5      # nur fertige Kerzen
        if bis > stand["zeit"]:
            markt = markt_laden(stand["zeit"], bis)
            if not any(m["m5"] for m in markt.values()):
                raise Fehler("Keine neuen Kurse. Der naechste Lauf holt alles nach.")
            bis = grenze_finden(stand, markt, bis)
            if bis > stand["zeit"]:
                abspielen(stand, markt, bis)
                speichern(stand)
    elif befehl != "status":
        raise Fehler(__doc__)
    anzeigen(stand)


if __name__ == "__main__":
    try:
        main(sys.argv[1] if len(sys.argv) > 1 else "status")
    except Fehler as fehler:
        sys.exit(f"FEHLER: {fehler}")
