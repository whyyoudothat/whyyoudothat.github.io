# Trend-Bot (nur Spielgeld)

Der Bot prüft einmal im Monat, ob ein Welt-ETF im Aufwärtstrend ist:

- Letzter Monatsschluss **über** dem Durchschnitt der letzten 10 Monate: investiert.
- **Darunter:** Bargeld.

Er ist mit keinem Broker verbunden und kann kein echtes Geld bewegen.

## Benutzen

Du brauchst nur Python 3.9 oder neuer.

```bash
python3 bot.py run
```

Prüft das Signal und handelt virtuell. Mehrfach starten schadet nicht: Pro Monat wird höchstens
einmal gehandelt. Der Depotstand liegt in `state.json`. Zum Neustart diese Datei löschen.

```bash
python3 bot.py status
```

```bash
python3 bot.py backtest
```

Der Backtest geht auch mit anderen Werten, zum Beispiel `python3 bot.py backtest SPY`.

## Ergebnisse (Stand 22.12.2026)

Nach Gebühren, ohne Steuern, Bargeld ohne Zinsen:

| | Trend-Bot | Einfach halten |
|---|---|---|
| Welt-ETF seit Juli 2010, pro Jahr | 8,9 % | 12,6 % |
| Größter Verlust | -21 % | -34 % |
| S&P 500 (SPY) seit November 1993, pro Jahr | 8,9 % | 10,6 % |
| Größter Verlust | -28 % | -55 % |

Der Bot hat also große Verluste verkleinert, aber weniger verdient als einfaches Halten.

## Einstellungen (`config.json`)

`symbol` ist das Kürzel bei Yahoo Finance. Nimm am besten einen thesaurierenden ETF, denn
Ausschüttungen werden im Spielgeld-Depot nicht gutgeschrieben. Die Kurse stammen aus einer
inoffiziellen Yahoo-Schnittstelle, die ausfallen kann. Dann bricht der Bot ab, ohne zu handeln.

## Tests

```bash
python3 -m unittest
```

Keine Anlageberatung. Vergangene Ergebnisse sind keine Garantie.
