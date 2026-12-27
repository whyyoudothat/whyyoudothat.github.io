"""Offline-Tests, ohne Internet: python3 -m unittest"""
import json
import os
import random
import tempfile
import unittest
import bot
from bot import COINS, H4, M5

START = 1_800_000_000_000 // H4 * H4


def welt(tage=12, saat=1, vorlauf=310):
    """Erfundene, in sich stimmige Kurse: 4h-Kerzen genau aus den 5m-Kerzen gebaut."""
    zufall, m = random.Random(saat), {}
    for c in COINS:
        p, m5, h4 = 100.0, {}, {}
        for i in range(vorlauf):
            o = p; p *= 1 + zufall.gauss(0, 0.012)
            h4[START - (vorlauf - i) * H4] = (o, max(o, p) * 1.002, min(o, p) * 0.998, p)
        for z in range(START, START + tage * 6 * H4, M5):
            o = p; p *= 1 + zufall.gauss(0, 0.0025)
            m5[z] = (o, max(o, p) * 1.0005, min(o, p) * 0.9995, p)
        for z in range(START, START + tage * 6 * H4, H4):
            k = [m5[z + i * M5] for i in range(48)]
            h4[z] = (k[0][0], max(x[1] for x in k), min(x[2] for x in k), k[-1][3])
        m[c] = {"m5": m5, "h4": h4}
    return m


def frisch(m, zeit=START):
    return {"zeit": zeit, "preise": {c: m[c]["m5"][zeit][0] for c in COINS}, "btc": {},
            "konten": {k: bot.neues_konto() for k in bot.KONTEN}}


def flach(preis):
    return {c: (preis,) * 4 for c in COINS}


class Nachspielen(unittest.TestCase):
    def test_ein_lauf_oder_viele_ist_egal(self):
        for saat in range(4):
            m = welt(saat=saat); ende = START + 72 * H4
            a, b = frisch(m), frisch(m)
            bot.abspielen(a, m, ende)
            z, r = START, random.Random(saat)
            while z < ende:
                z = min(ende, z + r.randrange(1, 400) * M5)
                bot.abspielen(b, m, z)
                b = json.loads(json.dumps(b))      # wie Speichern und Laden
            self.assertEqual(a, b)
            self.assertGreater(a["konten"]["bot"]["trades"], 3)

    def test_kein_blick_in_die_zukunft(self):
        m = welt(); mitte, ende = START + 30 * H4 + 7 * M5, START + 72 * H4
        a, b = frisch(m), frisch(m); bot.abspielen(a, m, mitte)
        for c in COINS:                              # alles ab der Mitte verfaelschen
            for art, laenge in (("m5", M5), ("h4", H4)):
                for z in m[c][art]:
                    if z + laenge > mitte:
                        m[c][art][z] = tuple(x * 3 for x in m[c][art][z])
        bot.abspielen(b, m, mitte)
        self.assertEqual(a, b)

    def test_geld_geht_nicht_verloren(self):
        for saat in range(4):
            m = welt(saat=saat); s = frisch(m); bot.abspielen(s, m, START + 72 * H4)
            for name, z in s["konten"].items():
                kauf = bot.KOSTEN_NEU if bot.KONTEN[name].get("netto") else 0        # Kaufkosten offener Positionen
                offen = sum(p["menge"] * (s["preise"][c] - p["einstieg"] * (1 + kauf)) for c, p in z["positionen"].items())
                gewinne = sum(j.get("gewinn", 0) for j in z["journal"])
                self.assertAlmostEqual(bot.wert(z, s["preise"]), 1000 + gewinne + offen - z["zinsen"], delta=0.5)

    def test_ohne_hebel_nie_mehr_als_das_bargeld(self):
        m = welt(saat=3); s = frisch(m)
        for z in range(START, START + 72 * H4, M5):
            bot.abspielen(s, m, z + M5)
            for name in ("bot", "k2"):
                self.assertGreaterEqual(s["konten"][name]["bargeld"], -1e-6)

    def test_fehlende_kerze_zaehlt_nicht_als_absturz(self):
        m = welt(); s = frisch(m); luecke = START + 40 * M5
        del m["ETH"]["m5"][luecke]
        bot.abspielen(s, m, START + H4)
        self.assertTrue(all(z["hoechststand"] >= 1000 and not z["notaus"] for z in s["konten"].values()))


    def test_spaete_4h_kerze_aendert_nichts(self):
        for g in range(START + 5 * H4, START + 60 * H4, 5 * H4):
            m = welt(saat=2); a, b = frisch(m), frisch(m); jetzt = g + 2 * M5
            kurse = lambda bis, ohne=None: {c: {"m5": {z: k for z, k in m[c]["m5"].items() if z < bis},
                                                "h4": {z: k for z, k in m[c]["h4"].items() if z + H4 <= bis and (c, z) != ohne}} for c in COINS}
            luecke = kurse(jetzt, ("SOL", g - H4)); bis = bot.grenze_finden(a, luecke, jetzt); self.assertEqual(bis, g)
            bot.abspielen(a, luecke, bis); voll = kurse(g + H4); self.assertEqual(bot.grenze_finden(a, voll, g + H4), g + H4)
            bot.abspielen(a, voll, g + H4); bot.abspielen(b, voll, g + H4); self.assertEqual(a, b)

    def test_gestrichener_coin_haelt_die_anderen_nicht_auf(self):
        m = welt(saat=1); schluss = START + 5 * 6 * H4; ende = START + 70 * H4
        for art in ("m5", "h4"):
            m["SOL"][art] = {z: k for z, k in m["SOL"][art].items() if z < schluss}
        s = frisch(m)
        for z in range(START + 7 * H4, ende + 1, 7 * H4):
            bis = bot.grenze_finden(s, m, z)
            if bis > s["zeit"]: bot.abspielen(s, m, bis)
        self.assertEqual(s["zeit"], ende)
        self.assertTrue(all("SOL" not in k["positionen"] for k in s["konten"].values()))

    def test_absturz_in_einer_datenluecke_loest_den_stop_aus(self):
        n = 0
        for saat in range(6):
            m = welt(saat=saat); s = frisch(m); z = START + 6 * H4
            while z < START + 60 * H4 and "ETH" not in s["konten"]["bot"]["positionen"]:
                z += H4; bot.abspielen(s, m, z + M5)
            if "ETH" not in s["konten"]["bot"]["positionen"]: continue
            n += 1; stop = s["konten"]["bot"]["positionen"]["ETH"]["stop"]; b = json.loads(json.dumps(s))
            for i in (20, 21): del m["ETH"]["m5"][z + i * M5]
            o, h, _, c = m["ETH"]["h4"][z]; m["ETH"]["h4"][z] = (o, h, stop * 0.9, c); ende = z + H4
            fertig = lambda bis: {c: {"m5": {t: k for t, k in m[c]["m5"].items() if t < bis},
                                      "h4": {t: k for t, k in m[c]["h4"].items() if t + H4 <= bis}} for c in COINS}
            bot.abspielen(s, fertig(ende), bot.grenze_finden(s, fertig(ende), ende))
            for t in range(z + 5 * M5, ende + 1, M5):                   # viele kleine Laeufe: dasselbe Ergebnis
                bis = bot.grenze_finden(b, fertig(t), t)
                if bis > b["zeit"]: bot.abspielen(b, fertig(t), bis)
            self.assertEqual(s, b)
            self.assertTrue([j for j in s["konten"]["bot"]["journal"] if j["coin"] == "ETH" and j["grund"] == "Stop" and j["zeit"] >= bot.uhr(z)])
        self.assertGreater(n, 2)

    def test_in_einer_handelspause_wird_nicht_gehandelt(self):
        m = welt(saat=5); pause = range(START + 20 * H4 - 6 * M5, START + 20 * H4 + 12 * M5, M5)
        for z in pause: del m["ETH"]["m5"][z]
        s = frisch(m); bot.abspielen(s, m, START + 60 * H4)
        zeiten = {bot.uhr(z) for z in pause}
        self.assertFalse([j for k in s["konten"].values() for j in k["journal"] if j["coin"] == "ETH" and j["zeit"] in zeiten])


class Regeln(unittest.TestCase):
    def konto(self, name="bot", **mehr):
        z = bot.neues_konto(); z.update(tag=bot.datum(START), **mehr); return z, bot.KONTEN[name]

    def test_groesse_und_stop(self):
        z, r = self.konto(); bot.kaufen(z, r, "BTC", 100.0, 5.0, {c: 100.0 for c in COINS}, START)
        self.assertAlmostEqual(z["positionen"]["BTC"]["menge"], 2.0); self.assertEqual(z["positionen"]["BTC"]["stop"], 95.0)
        z, r = self.konto(); bot.kaufen(z, r, "BTC", 100.0, 0.5, {c: 100.0 for c in COINS}, START)
        self.assertAlmostEqual(z["positionen"]["BTC"]["menge"] * 100, 400)      # Deckel 40 %

    def test_stop_wird_zum_schlechteren_kurs_ausgefuehrt(self):
        for eroeffnung, soll in ((100.0, 95.0), (90.0, 90.0)):
            z, r = self.konto(bargeld=800.0, positionen={"BTC": {"menge": 2.0, "einstieg": 100.0, "stop": 95.0}})
            k = flach(100.0); k["BTC"] = (eroeffnung, eroeffnung, 89.0, 92.0)
            bot.schritt(z, r, START + M5, k, {})
            self.assertAlmostEqual(z["bargeld"], 800 + 2 * soll * 0.999); self.assertFalse(z["positionen"])

    def test_k2_kauft_nach_stop_erst_bei_neuem_signal(self):
        for name, erwartet in (("bot", True), ("k2", False)):
            z, r = self.konto(name, bargeld=800.0, positionen={"BTC": {"menge": 2.0, "einstieg": 100.0, "stop": 95.0}})
            k = flach(100.0); k["BTC"] = (100.0, 100.0, 94.0, 96.0); bot.schritt(z, r, START + M5, k, {})
            an, aus = {"BTC": (True, 2.0)}, {"BTC": (False, 2.0)}
            bot.schritt(z, r, START + 2 * M5, flach(96.0), an); self.assertEqual("BTC" in z["positionen"], erwartet)
            bot.schritt(z, r, START + 3 * M5, flach(96.0), aus); self.assertNotIn("BTC", z["positionen"])
            bot.schritt(z, r, START + 4 * M5, flach(96.0), an); self.assertIn("BTC", z["positionen"])

    def test_tagessperre_gilt_bis_mitternacht(self):
        z, r = self.konto(bargeld=960.0, tag_start=1000.0)
        bot.schritt(z, r, START + M5, flach(100.0), {"ETH": (True, 2.0)}); self.assertNotIn("ETH", z["positionen"])
        bot.schritt(z, r, START + bot.TAG, flach(100.0), {"ETH": (True, 2.0)}); self.assertIn("ETH", z["positionen"])

    def test_notaus_verkauft_alles_und_kauft_nie_wieder(self):
        z, r = self.konto(bargeld=0.0, positionen={"BTC": {"menge": 10.0, "einstieg": 100.0, "stop": 1.0}})
        bot.schritt(z, r, START + M5, flach(49.0), {}); self.assertTrue(z["notaus"]); self.assertFalse(z["positionen"])
        bot.schritt(z, r, START + 9 * bot.TAG, flach(49.0), {"ETH": (True, 2.0)}); self.assertFalse(z["positionen"])

    def test_signal_nur_mit_vollstaendiger_kerze(self):
        m = welt()["BTC"]["h4"]; self.assertIsNotNone(bot.signal(m, START)); del m[START - H4]; self.assertIsNone(bot.signal(m, START))


class NeueKonten(unittest.TestCase):
    AB = bot.KONTEN["k3"]["ab"]

    def test_starten_erst_am_ersten_januar(self):
        global START
        alt, START = START, self.AB - 2 * 6 * H4
        try: m = welt(tage=4, saat=2, vorlauf=1600)
        finally: START = alt
        s = frisch(m, self.AB - 2 * 6 * H4); bot.abspielen(s, m, self.AB)
        self.assertEqual([s["konten"][k]["verlauf"] for k in ("k3", "langsam")], [{}, {}])
        bot.abspielen(s, m, self.AB + bot.TAG)
        self.assertEqual([list(s["konten"][k]["verlauf"]) for k in ("k3", "langsam")], [["2027-01-01"]] * 2)

    def test_nach_dem_start_fehlend_ist_ein_fehler(self):
        with tempfile.TemporaryDirectory() as d:
            p = os.path.join(d, "stand.json")
            with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "start.json"), encoding="utf-8") as f: s = json.load(f)
            s["zeit"] = self.AB + M5; echt = bot.time.time; bot.time.time = lambda: (self.AB + bot.TAG) / 1000
            try:
                with open(p, "w") as f: json.dump(s, f)
                self.assertRaises(bot.Fehler, bot.laden, p)
            finally: bot.time.time = echt

    def test_kosten_gehen_sofort_vom_bargeld_ab(self):
        z, r, p = bot.neues_konto(), bot.KONTEN["k3"], {c: 100.0 for c in COINS}
        bot.kaufen(z, r, "BTC", 100.0, 5.0, p, START); m = z["positionen"]["BTC"]["menge"]
        self.assertAlmostEqual(z["bargeld"], 1000 - m * 100 * 1.0015)
        bot.verkaufen(z, "BTC", 95 * 0.999, "Stop", START, r)
        self.assertAlmostEqual(z["bargeld"], 990, places=3)            # genau 1 % Risiko, Kosten eingeschlossen
        self.assertAlmostEqual(z["journal"][-1]["gewinn"], -10, places=1)

    def test_langsam_verkauft_zuerst_und_handelt_erst_ab_20_prozent(self):
        z, r, p = bot.neues_konto(), bot.KONTEN["langsam"], {c: 100.0 for c in COINS}
        bot.umschichten(z, r, {"BTC": 0.5, "ETH": 0.4}, p, START); n = len(z["journal"])
        bot.umschichten(z, r, {"BTC": 0.45, "ETH": 0.42}, p, START); self.assertEqual(len(z["journal"]), n)
        bot.umschichten(z, r, {"BTC": 0.0, "ETH": 0.6}, p, START)
        self.assertEqual([j["art"] for j in z["journal"][n:]], ["Verkauf", "Kauf"]); self.assertNotIn("BTC", z["positionen"])
        self.assertGreaterEqual(z["bargeld"], 0)


class Datei(unittest.TestCase):
    def test_kaputt_oder_weg_legt_kein_neues_konto_an(self):
        with tempfile.TemporaryDirectory() as d:
            p = os.path.join(d, "stand.json"); self.assertRaises(bot.Fehler, bot.laden, p)
            with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "start.json"), encoding="utf-8") as f: gut = json.load(f)
            kaputt = json.loads(json.dumps(gut)); kaputt["konten"]["k2"]["bargeld"] = float("nan")
            ohne = json.loads(json.dumps(gut)); del ohne["konten"]["k2"]["sperre"]
            for inhalt in ("{", "{}", '{"konten": {}, "zeit": 0}', json.dumps(kaputt), json.dumps(ohne), json.dumps({**gut, "zeit": 9 * 10**15})):
                with open(p, "w") as f: f.write(inhalt)
                self.assertRaises(bot.Fehler, bot.laden, p)
                with open(p) as f: self.assertEqual(f.read(), inhalt)

    def test_startstand_vom_server(self):
        s = bot.laden(os.path.join(os.path.dirname(os.path.abspath(__file__)), "start.json"))
        w = {n: round(bot.wert(z, s["preise"]), 2) for n, z in s["konten"].items()}
        self.assertEqual(w, {"bot": 821.31, "k2": 944.26, "x2": 931.11, "k3": 1000.0, "langsam": 1000.0})

    def test_unplausible_kurse_werden_abgelehnt(self):
        alt, bot._abruf = bot._abruf, lambda p: [[START, "100", "90", "95", "99"]]
        try: self.assertRaises(bot.Fehler, bot.kerzen, "BTC", "5m", START, START + M5)
        finally: bot._abruf = alt


if __name__ == "__main__":
    unittest.main()
