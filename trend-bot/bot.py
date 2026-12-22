#!/usr/bin/env python3
"""Trend-Bot: handelt NUR mit Spielgeld. Es gibt keine Verbindung zu einem Broker.

Regel: Einmal im Monat wird der letzte Monatsschlusskurs mit dem Durchschnitt der
letzten 10 Monatsschlusskurse verglichen. Darüber: investiert. Darunter: Bargeld.

  python3 bot.py run                Signal prüfen und falls nötig (virtuell) handeln
  python3 bot.py status             Depotstand anzeigen
  python3 bot.py backtest [SYMBOL]  Regel mit alten Kursen prüfen, z. B. SPY
"""
import argparse
import bisect
import json
import os
import sys
import urllib.error
import urllib.parse
import urllib.request
from collections import namedtuple
from datetime import date, datetime, timedelta, timezone
from pathlib import Path

HERE = Path(__file__).resolve().parent
CONFIG = HERE / "config.json"
STATE = HERE / "state.json"

# close: Börsenkurs. adj: um Ausschüttungen bereinigt. today: Datum am Börsenplatz.
Prices = namedtuple("Prices", "dates close adj splits today currency")


class BotError(Exception):
    """Fehler, bei dem der Bot bewusst nichts tut."""


class NotYet(BotError):
    """Kein Fehler: Es ist nur noch zu früh im Monat."""


# ---------- Kurse ----------

def parse_yahoo(payload, now):
    result = (payload.get("chart") or {}).get("result")
    if not result:
        raise BotError(f"Keine Kurse erhalten: {(payload.get('chart') or {}).get('error')}")
    r = result[0]
    offset = timedelta(seconds=r["meta"].get("gmtoffset", 0))
    day = lambda ts: (datetime.fromtimestamp(ts, timezone.utc) + offset).date()
    closes = r["indicators"]["quote"][0].get("close") or []
    adjs = r["indicators"]["adjclose"][0].get("adjclose") or []
    rows = {}
    for ts, c, a in zip(r.get("timestamp") or [], closes, adjs):
        if c and a and c > 0 and a > 0:  # Yahoo liefert für einzelne Tage leere Kurse
            rows[day(ts)] = (c, a)
    if not rows:
        raise BotError("Keine verwertbaren Kurse erhalten.")
    splits = [(day(s["date"]), s["numerator"] / s["denominator"])
              for s in ((r.get("events") or {}).get("splits") or {}).values()]
    dates = sorted(rows)
    return Prices(dates, [rows[d][0] for d in dates], [rows[d][1] for d in dates],
                  sorted(splits), (now + offset).date(), r["meta"].get("currency", ""))


def fetch(symbol):
    url = ("https://query1.finance.yahoo.com/v8/finance/chart/" + urllib.parse.quote(symbol, safe="")
           + "?period1=0&period2=9999999999&interval=1d&events=div%2Csplit")
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    try:
        with urllib.request.urlopen(req, timeout=30) as resp:
            payload = json.load(resp)
    except (urllib.error.URLError, TimeoutError, ValueError) as e:
        raise BotError(f"Kurse für {symbol} konnten nicht geladen werden: {e}") from e
    return parse_yahoo(payload, datetime.now(timezone.utc))


# ---------- Regel ----------

def month_ends(dates, values, today):
    """Letzter Kurs jedes ABGESCHLOSSENEN Monats: [((jahr, monat), kurs), ...]"""
    out = {}
    for d, v in zip(dates, values):
        if (d.year, d.month) < (today.year, today.month):
            out[(d.year, d.month)] = v
    return sorted(out.items())


def signals(ends, months):
    """{(jahr, monat): (investieren?, kurs, durchschnitt)}"""
    out = {}
    for i in range(months - 1, len(ends)):
        avg = sum(v for _, v in ends[i - months + 1:i + 1]) / months
        out[ends[i][0]] = (ends[i][1] > avg, ends[i][1], avg)
    return out


def previous_month(d):
    return (d.year - 1, 12) if d.month == 1 else (d.year, d.month - 1)


# ---------- Spielgeld-Depot ----------

def buy(cash, price, cfg):
    """Alles Bargeld investieren. Gibt die Anzahl der Anteile zurück."""
    return max(cash - cfg["gebuehr_pro_order"], 0) / (price * (1 + cfg["spread_prozent"] / 200))


def sell(shares, price, cfg):
    return max(shares * price * (1 - cfg["spread_prozent"] / 200) - cfg["gebuehr_pro_order"], 0)


def step(state, prices, cfg):
    """Ein Bot-Lauf. Gibt (neuer Zustand, Meldung) zurück; mehrfach ausführen ist unschädlich."""
    if state and state["symbol"] != cfg["symbol"]:
        raise BotError(f"state.json gehört zu {state['symbol']}, eingestellt ist {cfg['symbol']}. "
                       "Zum Neustart state.json löschen.")
    day, price, today = prices.dates[-1], prices.close[-1], prices.today
    if (today - day).days > cfg["max_kursalter_tage"]:
        raise BotError(f"Letzter Kurs ist vom {day}, das ist zu alt. Es wird nicht gehandelt.")
    if (day.year, day.month) != (today.year, today.month):
        raise NotYet("Diesen Monat gab es noch keinen Börsenkurs. Bitte ab dem ersten Handelstag erneut starten.")
    month = previous_month(today)
    sig = signals(month_ends(prices.dates, prices.adj, today), cfg["monate"]).get(month)
    if sig is None:
        raise BotError(f"Kein Signal für {month[1]:02d}/{month[0]}: zu wenig Kursdaten.")
    invest, last, avg = sig

    if state is None:
        state = {"symbol": cfg["symbol"], "waehrung": prices.currency, "start": str(day),
                 "startkapital": cfg["startkapital"], "bargeld": cfg["startkapital"], "anteile": 0.0,
                 "vergleich_anteile": buy(cfg["startkapital"], price, cfg),
                 "kurs": price, "kurs_datum": str(day), "signal_monat": None,
                 "orders": [], "verlauf": []}
    else:
        state = json.loads(json.dumps(state))
        for split_day, ratio in prices.splits:
            if date.fromisoformat(state["kurs_datum"]) < split_day <= day:
                state["anteile"] *= ratio
                state["vergleich_anteile"] *= ratio

    label = f"{month[0]}-{month[1]:02d}"
    if state["signal_monat"] == label:
        msg = f"Signal für {label} ist schon bearbeitet. Nichts zu tun."
    else:
        rel = f"Monatsschluss {last:.2f}, Durchschnitt {avg:.2f}"
        if invest and not state["anteile"]:
            state["anteile"], state["bargeld"] = buy(state["bargeld"], price, cfg), 0.0
            action = "KAUF"
        elif not invest and state["anteile"]:
            state["bargeld"], state["anteile"] = sell(state["anteile"], price, cfg), 0.0
            action = "VERKAUF"
        else:
            action = None
        if action:
            state["orders"].append({"datum": str(day), "aktion": action, "kurs": price, "signal": label})
            msg = f"{action} (Spielgeld) zu {price:.2f}. {rel}."
        else:
            msg = f"Keine Änderung, bleibe {'investiert' if invest else 'in Bargeld'}. {rel}."
        state["signal_monat"] = label
    state["kurs"], state["kurs_datum"] = price, str(day)
    entry = {"datum": str(day), "bot": round(worth(state), 2),
             "halten": round(state["vergleich_anteile"] * price, 2)}
    state["verlauf"] = [v for v in state["verlauf"] if v["datum"] != str(day)] + [entry]
    return state, msg


def worth(state):
    return state["bargeld"] + state["anteile"] * state["kurs"]


def load_state():
    if not STATE.exists():
        return None
    try:
        return json.loads(STATE.read_text(encoding="utf-8"))
    except ValueError as e:
        raise BotError(f"state.json ist beschädigt: {e}") from e


def save_state(state):
    tmp = STATE.with_suffix(".json.tmp")
    tmp.write_text(json.dumps(state, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    os.replace(tmp, STATE)


def status_text(state):
    start, cur = state["startkapital"], state["waehrung"]
    bot, hold = worth(state), state["vergleich_anteile"] * state["kurs"]
    pct = lambda v: f"{(v / start - 1) * 100:+.1f} %"
    lines = [f"Spielgeld-Depot {state['symbol']}, Start {state['start']}, Kurs vom {state['kurs_datum']}",
             f"  Bot:            {bot:10.2f} {cur} ({pct(bot)}), "
             f"{'investiert' if state['anteile'] else 'in Bargeld'}",
             f"  Einfach halten: {hold:10.2f} {cur} ({pct(hold)})",
             f"  Orders bisher:  {len(state['orders'])}"]
    lines += [f"    {o['datum']}  {o['aktion']:8s} zu {o['kurs']:.2f}" for o in state["orders"][-5:]]
    return "\n".join(lines)


# ---------- Backtest ----------

def backtest(prices, cfg, months):
    """Signal am Monatsende, Ausführung zum Schlusskurs des ERSTEN Handelstags danach."""
    sig = signals(month_ends(prices.dates, prices.adj, prices.today), months)
    first = min(sig)
    begin = bisect.bisect_left(prices.dates, date(first[0] + first[1] // 12, first[1] % 12 + 1, 1))
    cash, shares, orders, done = cfg["startkapital"], 0.0, 0, None
    hold = buy(cash, prices.adj[begin], cfg)
    curve, hold_curve, days_in = [], [], 0
    for d, p in zip(prices.dates[begin:], prices.adj[begin:]):
        m = previous_month(d)
        if m != done and m in sig:
            if sig[m][0] and not shares:
                shares, cash, orders = buy(cash, p, cfg), 0.0, orders + 1
            elif not sig[m][0] and shares:
                cash, shares, orders = sell(shares, p, cfg), 0.0, orders + 1
            done = m
        days_in += shares > 0
        curve.append(cash + shares * p)
        hold_curve.append(hold * p)
    years = (prices.dates[-1] - prices.dates[begin]).days / 365.25
    return {"start": prices.dates[begin], "ende": prices.dates[-1], "orders": orders,
            "investiert": days_in / len(curve),
            "bot": measure(curve, cfg["startkapital"], years),
            "halten": measure(hold_curve, cfg["startkapital"], years)}


def measure(curve, start, years):
    peak, worst = start, 0.0
    for v in curve:
        peak = max(peak, v)
        worst = min(worst, v / peak - 1)
    return {"ende": curve[-1], "pa": (curve[-1] / start) ** (1 / years) - 1, "max_verlust": worst}


def backtest_text(symbol, prices, cfg):
    main = cfg["monate"]
    lines = []
    for months in sorted({6, 8, 10, 12, main}):
        r = backtest(prices, cfg, months)
        if not lines:
            lines = [f"Backtest {symbol}, {cfg['startkapital']:.0f} {prices.currency} Startkapital, "
                     "nach Gebühren, ohne Steuern, Bargeld ohne Zinsen",
                     f"{'':17s}{'Zeitraum':25s}{'pro Jahr':>9s}{'max. Verlust':>14s}{'Endwert':>10s}{'Orders':>8s}"]
        period = f"{r['start']} - {r['ende']}"
        row = lambda n, x, o: (f"{n:17s}{period:25s}{x['pa'] * 100:8.1f}%{x['max_verlust'] * 100:13.0f}%"
                               f"{x['ende']:10.0f}{o:8d}")
        lines.append(row(f"Trend {months:2d} Mon.{' *' if months == main else ''}", r["bot"], r["orders"]))
        if months == main:
            hold = row("Einfach halten", r["halten"], 1)
    return "\n".join(lines + [hold, "* eingestellte Regel. Vergangene Ergebnisse sind keine Garantie."])


def main(argv=None):
    ap = argparse.ArgumentParser(description="Trend-Bot (nur Spielgeld)")
    sub = ap.add_subparsers(dest="cmd", required=True)
    sub.add_parser("run", help="Signal prüfen und falls nötig virtuell handeln")
    sub.add_parser("status", help="Depotstand anzeigen")
    sub.add_parser("backtest", help="Regel mit alten Kursen prüfen").add_argument("symbol", nargs="?")
    args = ap.parse_args(argv)
    try:
        cfg = json.loads(CONFIG.read_text(encoding="utf-8"))
        if args.cmd == "backtest":
            symbol = args.symbol or cfg["symbol"]
            print(backtest_text(symbol, fetch(symbol), cfg))
        elif args.cmd == "run":
            old = load_state()
            state, msg = step(old, fetch(cfg["symbol"]), cfg)
            if not old or old["signal_monat"] != state["signal_monat"]:
                save_state(state)  # ein Eintrag pro Monat
            print(msg + "\n" + status_text(state))
        else:
            state = load_state()
            print(status_text(state) if state else "Noch kein Depot. Starte mit: python3 bot.py run")
    except NotYet as e:
        print(e)
    except BotError as e:
        print(f"Abbruch: {e}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
