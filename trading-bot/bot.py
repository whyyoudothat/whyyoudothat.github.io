#!/usr/bin/env python3
"""Papier-Bot fuer BTC, ETH und SOL. NUR SPIELGELD: keine Boerse, kein Konto, keine Schluessel.

Der Bot muss nicht dauernd laufen. Jeder Start holt alle 5-Minuten-Kerzen seit dem letzten Lauf
und spielt sie der Reihe nach ab. Wann und wie oft er startet, aendert am Ergebnis nichts.

    python3 bot.py run       nachholen, was seit dem letzten Lauf passiert ist
    python3 bot.py status    Kontostaende anzeigen

Regel (Bot, K2, X2, K3): SMA 20 ueber SMA 50 auf 4-Stunden-Kerzen = investiert, sonst Bargeld.
Stop bei 2 x ATR(14). "Langsam" folgt einer eigenen Tagesregel. Unterschiede stehen in KONTEN. Anleitung: README.md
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
KOSTEN_NEU = 0.0015      # Konten mit "netto": sofort vom Bargeld abgezogen
ZINS_JAHR = 0.10         # X2: geliehenes Spielgeld
NOTAUS = 50.0            # Prozent unter dem Hoechststand
EINGESTELLT = 3 * TAG    # so lange keine Kerze: der Coin gilt als gestrichen
STAND = os.environ.get("BOT_STAND", os.path.join(os.path.dirname(os.path.abspath(__file__)), "stand.json"))

KONTEN = {
    "bot": {"name": "Bot", "risiko": 1.0, "deckel": 40.0, "hebel": 1.0, "tageslimit": 3.0, "nachkauf": True},
    "k2": {"name": "K2", "risiko": 1.0, "deckel": 40.0, "hebel": 1.0, "tageslimit": 3.0, "nachkauf": False},
    "x2": {"name": "X2", "risiko": 2.0, "deckel": 80.0, "hebel": 2.0, "tageslimit": 6.0, "nachkauf": True},
    # Versuch mit neuen Kursen, Regeln in forschung/VORREGISTRIERUNG_SCHRITT39.md
    "k3": {"name": "K3", "risiko": 1.0, "deckel": 40.0, "hebel": 1.0, "tageslimit": 100.0, "nachkauf": False,
           "netto": True, "abstand": 0.01, "ab": 1_798_761_600_000},           # 01.01.2027 00:00 UTC
    "langsam": {"name": "Langsam", "hebel": 1.0, "tageslimit": 100.0, "nachkauf": True, "netto": True,
                "coins": ["BTC", "ETH"], "ab": 1_798_761_600_000},
}
TAGE = 253               # Tagesschluesse fuer "Langsam"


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
    vorlauf = {c: (TAGE + 2) * 6 if c in KONTEN["langsam"]["coins"] else FENSTER + 5 for c in COINS}
    return {c: {"m5": kerzen(c, "5m", von, bis), "h4": kerzen(c, "4h", von // H4 * H4 - vorlauf[c] * H4, bis // H4 * H4)}
            for c in COINS}


# ---------------------------------------------------------------- Signal

def signal(h4, grenze):
    """Aus den 4h-Kerzen, die bei `grenze` fertig sind: (soll investiert sein?, ATR, soll K3?). None = Kerze fehlt."""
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
    k3 = False                              # mit Sicherheitsabstand: dazwischen bleibt der Zustand
    for i in range(50, len(schluss) + 1):
        d = (sum(schluss[i - 20:i]) / 20) / (sum(schluss[i - 50:i]) / 50) - 1
        k3 = True if d >= KONTEN["k3"]["abstand"] else False if d <= -KONTEN["k3"]["abstand"] else k3
    return sum(schluss[-20:]) / 20 > sum(schluss[-50:]) / 50, atr, k3


def tagesziel(h4, grenze):
    """Langsam: Zielanteil am Konto um 00:00 UTC. Sechs Stimmen, gedaempft nach Schwankung. None = Daten fehlen."""
    c = [h4[z][3] if z in h4 else None for z in range(grenze - H4 - (TAGE - 1) * TAG, grenze, TAG)]
    if c[0] is None or c[-1] is None:
        return None
    for i in range(1, len(c)):              # fehlt mittendrin ein Tag (Boersenpause), gilt der Schluss davor
        c[i] = c[i - 1] if c[i] is None else c[i]
    stimmen = sum(c[-1] > sum(c[-n:]) / n for n in (50, 100, 200)) + sum(c[-1] > c[-1 - n] for n in (63, 126, 252))
    r = [math.log(b / a) for a, b in zip(c[-31:], c[-30:])]
    mittel = sum(r) / 30
    schwankung = math.sqrt(sum((x - mittel) ** 2 for x in r) / 29 * 365)
    return stimmen / 6 * min(1, 0.25 / schwankung if schwankung else 1) / len(KONTEN["langsam"]["coins"])


# ---------------------------------------------------------------- Konto

def neues_konto(kapital=1000.0):
    return {"bargeld": kapital, "positionen": {}, "sperre": [], "hoechststand": kapital, "notaus": False,
            "tag": "", "tag_start": kapital, "tagessperre": False, "zinsen": 0.0, "gebuehren": 0.0,
            "trades": 0, "gewinner": 0, "verlauf": {}, "netto": {}, "journal": []}


def wert(z, preise):
    return z["bargeld"] + sum(p["menge"] * preise[c] for c, p in z["positionen"].items())


def verkaufen(z, coin, preis, grund, zeit, regel, menge=None):
    p = z["positionen"][coin]
    teil = {**p, "menge": min(menge or p["menge"], p["menge"])}
    p["menge"] -= teil["menge"]
    if p["menge"] <= 0:
        del z["positionen"][coin]
    p = teil
    gewinn = p["menge"] * (preis - p["einstieg"])
    kosten = p["menge"] * preis * (KOSTEN_NEU if regel.get("netto") else GEBUEHR)
    z["bargeld"] += p["menge"] * preis
    z["gebuehren"] += kosten
    if regel.get("netto"):
        z["bargeld"] -= kosten
        gewinn -= kosten + p["menge"] * p["einstieg"] * KOSTEN_NEU
    z["trades"] += 1
    z["gewinner"] += gewinn > 0
    z["journal"].append({"zeit": uhr(zeit), "art": "Verkauf", "coin": coin, "preis": round(preis, 4),
                         "menge": p["menge"], "gewinn": round(gewinn, 2), "grund": grund})


def kaufen(z, regel, coin, preis, abstand, preise, zeit):
    kapital = wert(z, preise)
    offen = kapital - z["bargeld"]
    if abstand <= 0 or kapital <= 0:
        return
    satz, verlust = GEBUEHR, abstand
    if regel.get("netto"):                  # Verlust am Stop einschliesslich Kosten und Schlupf
        satz, stop = KOSTEN_NEU, preis - abstand
        verlust = abstand + stop * STOP_SCHLUPF + satz * (preis + stop)
    menge = min(kapital * regel["risiko"] / 100 / verlust, kapital * regel["deckel"] / 100 / preis,
                (kapital * regel["hebel"] - offen) / preis / (1 + (satz if regel.get("netto") else 0)))
    menge = math.floor(menge * 1e8) / 1e8
    if menge <= 0:
        return
    z["bargeld"] -= menge * preis * (1 + (satz if regel.get("netto") else 0))
    z["gebuehren"] += menge * preis * satz
    z["positionen"][coin] = {"menge": menge, "einstieg": preis, "stop": preis - abstand}
    z["journal"].append({"zeit": uhr(zeit), "art": "Kauf", "coin": coin, "preis": round(preis, 4),
                         "menge": menge, "stop": round(preis - abstand, 4), "grund": "Aufwärtstrend"})


def grenzen_pruefen(z, regel, preise, zeit):
    kapital = wert(z, preise)
    z["hoechststand"] = max(z["hoechststand"], kapital)
    if not z["notaus"] and (1 - kapital / z["hoechststand"]) * 100 > NOTAUS:
        z["notaus"] = True
        for coin in list(z["positionen"]):
            verkaufen(z, coin, preise[coin], "Notaus", zeit, regel)
    if (1 - kapital / z["tag_start"]) * 100 > regel["tageslimit"]:
        z["tagessperre"] = True


def umschichten(z, regel, ziele, preise, zeit):
    """Langsam: Anteile an die Ziele anpassen, wenn sie um mindestens 20 % abweichen. Erst verkaufen, dann kaufen."""
    kapital, auftraege = wert(z, preise), []
    for coin, ziel in ziele.items():
        p = z["positionen"].get(coin)
        ist = p["menge"] * preise[coin] / kapital if p else 0.0
        if ziel != ist and (ziel == 0 or abs(ziel - ist) >= 0.2 * max(ziel, ist)):
            auftraege.append(((ziel - ist) * kapital, coin, ziel))
    for betrag, coin, ziel in sorted(auftraege):
        preis = preise[coin]
        if betrag < 0 and not z["notaus"]:
            verkaufen(z, coin, preis, "Trend vorbei" if ziel == 0 else "Anteil kleiner", zeit, regel, None if ziel == 0 else -betrag / preis)
        elif betrag > 0 and not z["notaus"]:
            menge = min(betrag, z["bargeld"] / (1 + KOSTEN_NEU)) / preis
            alt = z["positionen"].get(coin, {"menge": 0.0, "einstieg": 0.0})
            neu = alt["menge"] + menge
            z["positionen"][coin] = {"menge": neu, "einstieg": (alt["menge"] * alt["einstieg"] + menge * preis) / neu}
            z["bargeld"] -= menge * preis * (1 + KOSTEN_NEU)
            z["gebuehren"] += menge * preis * KOSTEN_NEU
            z["journal"].append({"zeit": uhr(zeit), "art": "Kauf", "coin": coin, "preis": round(preis, 4), "menge": menge,
                                 "grund": "Anteil größer" if alt["menge"] else "Aufwärtstrend"})


def schritt(z, regel, zeit, kerze, signale, ziele=None):
    """Eine 5-Minuten-Kerze. kerze: {coin: (o, h, l, c)}, signale: {} oder {coin: (soll, atr, soll K3)}"""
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
        if p and kurs <= p.get("stop", 0):
            verkaufen(z, coin, min(p["stop"], preise[coin]) * (1 - STOP_SCHLUPF), "Stop", zeit, regel)
            if not regel["nachkauf"]:
                z["sperre"].append(coin)

    for coin in COINS:                      # schon unter dem Stop eroeffnet?
        stop(coin, preise[coin])
    if "coins" in regel:
        umschichten(z, regel, {c: a for c, a in (ziele or {}).items() if c in regel["coins"]}, preise, zeit)
        signale = {}
    # Neue Konten: erst alle Verkaeufe, dann die Kaeufe. Die alten drei bleiben bei ihrer Reihenfolge.
    reihe = [c for c in COINS if signale.get(c)]
    if regel.get("netto"):
        reihe.sort(key=lambda c: bool(signale[c][2]))
    for coin in reihe:
        soll, atr = signale[coin][2 if "abstand" in regel else 0], signale[coin][1]
        if not soll and coin in z["sperre"]:
            z["sperre"].remove(coin)
        if coin in z["positionen"] and not soll:
            verkaufen(z, coin, preise[coin], "Trend vorbei", zeit, regel)
        elif coin not in z["positionen"] and soll and not (z["notaus"] or z["tagessperre"] or coin in z["sperre"]):
            kaufen(z, regel, coin, preise[coin], atr * ATR_MULT, preise, zeit)
    for coin in COINS:                      # Stop innerhalb der Kerze
        stop(coin, kerze[coin][2])
    preise = {c: k[3] for c, k in kerze.items()}
    grenzen_pruefen(z, regel, preise, zeit)
    z["verlauf"][datum(zeit)] = round(wert(z, preise), 2)
    # Fuer den Vergleich ab 2027: alle Konten mit denselben Kosten von 0,15 % je Seite
    z["netto"][datum(zeit)] = round(wert(z, preise) - (0 if regel.get("netto") else z["gebuehren"] * KOSTEN_NEU / GEBUEHR), 2)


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
    warten, warten_tag = stand.setdefault("warten", {}), stand.setdefault("warten_tag", {})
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
            if zeit % TAG == 0 and c in KONTEN["langsam"]["coins"]:
                ziel = tagesziel(markt[c]["h4"], zeit)
                if ziel is not None:
                    warten_tag[c] = ziel
        # In einer Handelspause kann niemand handeln: Das Signal wartet auf die erste echte Kerze.
        signale = {c: warten.pop(c) for c in list(warten) if gesehen[c] == zeit}
        ziele = {c: warten_tag.pop(c) for c in list(warten_tag) if gesehen[c] == zeit}
        for name, z in stand["konten"].items():
            if zeit < KONTEN[name].get("ab", 0):
                continue
            schritt(z, KONTEN[name], zeit, kerze, signale, ziele)
            for c in COINS:
                if zeit - gesehen[c] >= EINGESTELLT and c in z["positionen"]:
                    verkaufen(z, c, letzte[c], "Handel eingestellt", zeit, KONTEN[name])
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
        for name, regel in KONTEN.items():      # nur ein Konto, das noch nicht gestartet ist, darf neu dazukommen
            if name not in stand["konten"] and regel.get("ab", 0) >= stand["zeit"]:
                stand["konten"][name] = neues_konto()
        for z in stand["konten"].values():
            z.setdefault("netto", {})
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
        if stand["zeit"] <= KONTEN[name].get("ab", 0):
            print(f"  {KONTEN[name]['name']:7s} startet am {datum(KONTEN[name]['ab'])}")
            continue
        print(f"  {KONTEN[name]['name']:7s} {w:8.2f} EUR ({(w / 10 - 100):+6.2f} %) | {z['trades']} Trades, {z['gewinner']} mit Gewinn"
              f" | mit Gebuehren {w - (0 if KONTEN[name].get('netto') else z['gebuehren']):8.2f} EUR | offen: {', '.join(z['positionen']) or 'nichts'}"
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
