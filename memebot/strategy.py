"""Kaufregeln fuer Lauf 2 (Nacht 22./23.12.2026), VOR dem Start festgelegt; waehrend des Laufs nicht anpassen.

Lauf 1 (Regeln in Commit 38b72b4) endete bei 10,51 EUR von 300 EUR. Die Regeln hier stammen aus research.py;
auf den Daten von Lauf 1 war keine davon ueberzeugend.
"""
import random
import re

from core import Exit

START_EUR = 300.0
EUR_USD = 1.15          # Annahme; auf das Ergebnis in Prozent hat der Kurs kaum Einfluss
STAKE_EUR = 15.0
MAX_OPEN = 10
LATENCY = 30.0          # Kursdaten sind bis zu 30 s alt -> Ausfuehrung erst >= 30 s nach Signal
STALE = 150.0
CLUSTER_WINDOW = 1800   # gleiche Idee, andere Ersteller, letzte 30 Minuten
RANDOM_P = 0.03

MAIN = "fertig"
NAMES = {
    "fertig": "Kurve abgeschlossen",
    "dip": "Rücksetzer kaufen",
    "schnell": "Schneller Gewinn",
    "zufall": "Zufall (Kontrolle)",
}
EXITS = {"schnell": Exit(stop=-.2, tp1=.3, tp1_frac=.99, trail=.15, trail_from=.2, max_age=600)}
MAX_RATIO = 500         # Marktwert ueber dem 500-fachen der Liquiditaet = Scheinkurs, nicht handelbar


def key(name):
    return re.sub(r"[^\w]", "", (name or "").lower())


def is_meme(c):
    """Meme-Hinweis: mehrere Leute launchen dieselbe Idee, oder ein frischer Tweet ist verlinkt."""
    fresh = c.tweet_ts and -3600 < c.born - c.tweet_ts < 86400
    return c.cluster >= 2 or bool(fresh)


def has_momentum(c, s, t):
    return (30 <= t - c.born <= 900 and 6_000 <= s["mcap"] <= 100_000 and s["b5"] >= 40
            and s["b5"] >= 1.3 * s["s5"] and s["v5"] >= 3_000 and s["price"] >= 0.8 * c.peak)


def on_create(c):
    return []


def on_quote(c, s, t, first):
    out, age = [], t - c.born
    if first and age < 900 and random.random() < RANDOM_P:
        out.append("zufall")
    if s["reserve"] < 1000:
        return out
    if (c.graduated and t > c.graduated and age < 7200 and not s["curve"] and s["reserve"] >= 8000
            and s["mcap"] < 60 * s["reserve"] and s["b5"] >= 40):
        out.append("fertig")
    if s["curve"]:          # auf der Kurve kann niemand Liquiditaet abziehen
        if (age <= 3600 and s["mcap"] >= 6000 and s["price"] <= .6 * c.peak and s["b5"] >= 40
                and s["b5"] >= 1.3 * s["s5"]):
            out.append("dip")
        if has_momentum(c, s, t):
            out.append("schnell")
    return out
