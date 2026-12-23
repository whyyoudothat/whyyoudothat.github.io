# Meme-Coin-Papiertest

Beobachtet neue Solana-Coins live und simuliert Käufe mit 300 € Spielgeld.
Keine Wallet, keine Order-Funktion, keine kostenpflichtigen Dienste.

```bash
pip install -r requirements.txt
```

```bash
./run.sh 2026-12-22T18:00:00+01:00 data
```

```bash
python3 report.py data
```

- `strategy.py`: Kaufregeln (vor dem Lauf festgelegt)
- `core.py`: Gebühren, Kurseinfluss, Papier-Depot; Tests in `test_core.py`
- `bot.py`: Datenquellen und Ablauf, setzt nach einem Absturz fort
- `research.py`: vergleicht Regeln auf aufgezeichneten Daten
- `replay.py`: rechnet Lauf 1 mit Betrugsfilter nach
- `pruefung.py`: rechnet einen Lauf ohne veraltete Kurse nach
- `ergebnis/`: Berichte der Läufe (Lauf 1: 300 € → 10,51 €; Regeln in Commit 38b72b4; Lauf 2: 300 € → 191,68 €)
- `report.py`: Bericht als `data/bericht.html`

Quellen: PumpPortal (neue Coins), DexScreener (Kurse), GeckoTerminal, pump.fun.
