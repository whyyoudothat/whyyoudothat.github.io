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
- `report.py`: Bericht als `data/bericht.html`

Quellen: PumpPortal (neue Coins), DexScreener (Kurse), GeckoTerminal, pump.fun.
