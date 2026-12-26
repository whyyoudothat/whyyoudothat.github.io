# Schritt 37: "Abstimmung", langsame Trendregel mit mehreren Zeitraeumen

Festgeschrieben, BEVOR ein Kandidat gerechnet wurde. Der Commit auf GitHub ist der Zeitstempel.

## Anlass

Sechs Recherchen vom 26.12.2026 (`../recherche/`). Am besten belegt sind langsame Regeln auf Tagesbasis, die mehrere
Zeitraeume mitteln und nach Schwankung dosieren. Der heutige Bot (SMA 20/50 auf 4h) ist schneller als fast alles in der Literatur.

## Warum die Messlatte anders ist als in Schritt 32 bis 36

Mit Sharpe 0,8 gegen 1,0 und Korrelation 0,8 braucht man rund 27 Jahre Daten, um den Unterschied mit 95 % zu zeigen
(50 % Trefferchance). Unsere 7 Jahre koennen das nicht. "Besser als K2 bewiesen" ist deshalb fast unerreichbar.
Deshalb zwei Stufen: ERSETZEN verlangt weiter einen Beweis. MITLAUFEN als weiteres Papier-Konto verlangt nur, dass die
Regel in beiden Haelften ruhiger und insgesamt mindestens gleich gut ist. Mitlaufen heisst NICHT "bewiesen besser".

## Regel (aus der Literatur, keine Zahl von uns gesucht)

Jeden Tag beim Tagesschluss (UTC) je Coin sechs Stimmen: Schluss > SMA 50, > SMA 100, > SMA 200, und Rendite ueber
63, 126 und 252 Tage > 0. Zielanteil = (Ja-Stimmen / 6) x min(1, 25 % / Jahres-Schwankung der letzten 30 Tagesrenditen) / N.
Nur Long, kein Hebel. Ausfuehrung zur naechsten Tageseroeffnung. Gehandelt wird nur, wenn sich der Anteil um mindestens
20 % aendern soll (relativ zum groesseren Wert) oder das Ziel null ist. Kein Stop. Kosten 0,15 % je Seite.

- **A10:** N = 10. Am Monatsersten die 10 Coins mit dem groessten mittleren Tagesumsatz (Median 30 Tage) unter ALLEN je auf
  Binance gegen USDT gelisteten Coins mit mindestens 253 Tagen Geschichte, auch spaeter gestrichene. Ohne Stablecoins,
  Waehrungen, Gold- und Hebel-Token, verpackte Coins und Aktien-Token. Nach einer Handelsluecke ueber 2 Tage zaehlt ein Coin als neu.
  Endet ein Coin, wird zum letzten Schluss verkauft.
- **A2:** N = 2, nur BTC und ETH.

Nachbarn (nur Robustheit): A10 mit N = 5 und N = 20; beide mit Schwankung ueber 90 Tage; beide ohne Schwankungs-Teil.

## Vergleiche

- K2 mit BTC/ETH/SOL wie im Bot (0,15 % Kosten je Seite, 0,1 % Schlupf auf Stops). SOL ist im Nachhinein gewaehlt, das hilft K2.
- Feste Mischung BTC/Bargeld mit demselben durchschnittlichen Anlagegrad wie der Kandidat.

Fenster 01.10.2019 bis 26.08.2026 (Tagesschluss), Haelften geteilt am 15.03.2023. Mass: Sharpe (Tagesrenditen, x Wurzel 365).

## Urteil je Kandidat

1. Sharpe ueber null in beiden Haelften.
2. Sharpe hoeher als K2: ganz und in beiden Haelften.
3. Gepaarter Block-Bootstrap (stationaer, mittlere Laenge 20 Tage, 5000 Zuege, Startwert 3711): in mindestens 97,5 % hoeherer Sharpe als K2.
4. Sharpe insgesamt mindestens so hoch wie die feste Mischung, und alle Nachbarn ebenfalls.
5. Groesster Rueckgang kleiner als bei K2: ganz und in beiden Haelften.
6. Sharpe insgesamt mindestens so hoch wie K2.

ERSETZEN = 1 bis 5. MITLAUFEN = 1, 4, 5 und 6. ABGELEHNT = sonst.
Erfuellen beide MITLAUFEN, laeuft nur der mit dem hoeheren Sharpe in der 2. Haelfte. Kein Nachbessern, kein weiterer Kandidat
in dieser Nacht. Kein Echtgeld.

## Vorhersagen

V1: Punkt 3 faellt bei beiden durch. V2: A10 hat einen kleineren Rueckgang als K2. V3: A2 schlaegt die feste Mischung.
