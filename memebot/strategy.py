"""Kaufregeln. VOR dem Testlauf festgelegt; waehrend des Laufs nicht anpassen."""
import random
import re

START_EUR = 300.0
EUR_USD = 1.15          # Annahme; auf das Ergebnis in Prozent hat der Kurs kaum Einfluss
STAKE_EUR = 15.0
MAX_OPEN = 10
LATENCY = 30.0          # Kursdaten sind bis zu 30 s alt -> Ausfuehrung erst >= 30 s nach Signal
STALE = 150.0
CLUSTER_WINDOW = 1800   # gleiche Idee, andere Ersteller, letzte 30 Minuten
RANDOM_P = 0.03

NAMES = {
    "meme": "Meme + Momentum",
    "momentum": "Nur Momentum",
    "sofort": "Meme sofort kaufen",
    "zufall": "Zufall (Kontrolle)",
}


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
    return ["sofort"] if c.cluster >= 2 else []


def on_quote(c, s, t, first):
    out = []
    if first and t - c.born < 900 and random.random() < RANDOM_P:
        out.append("zufall")
    if has_momentum(c, s, t):
        out.append("momentum")
        if is_meme(c):
            out.append("meme")
    return out
