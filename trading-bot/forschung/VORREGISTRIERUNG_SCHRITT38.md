# Schritt 38: Zwei Vorschlaege von ChatGPT (K3 mit Sicherheitsabstand, K4 mit KAMA)

Festgeschrieben am 27.12.2026, BEVOR einer der Kandidaten gerechnet wurde. Der Commit auf GitHub ist der Zeitstempel.
Die Regeln und alle Zahlen stammen von ChatGPT (Pruefbericht vom 27.12.2026). Nichts wird nachgebessert.

## Regeln (BTC, ETH, SOL, 4h, nur Long, kein Hebel)

- **K3:** D = SMA20 / SMA50 - 1. An ab D >= 0,01, aus ab D <= -0,01, dazwischen bleibt der Zustand. Start: aus.
- **K4:** KAMA(10, 2, 30), Startwert Mittel der ersten 10 Schlusskurse. An ab Schluss >= 1,01 x KAMA, aus ab Schluss <= 0,99 x KAMA,
  dazwischen bleibt der Zustand. Start: aus.
- Gemeinsam: Stop 2 x ATR(14) unter dem Kaufkurs, nach einem Stop erst nach dem naechsten Wechsel von aus auf an wieder kaufen,
  Risiko 1 % des Kontos EINSCHLIESSLICH Gebuehren und Stop-Schlupf, hoechstens 40 % je Coin.

## Rechnung

Kosten 0,15 % je Seite, 0,1 % Schlupf auf jeden Stop. Ausfuehrung zur naechsten 4h-Eroeffnung. Korrektur gegenueber `kern.py` nach dem
Hinweis von ChatGPT: Eroeffnet eine Kerze schon unter dem Stop, gilt immer der Stop MIT Schlupf. K2 wird mit derselben Maschine und
derselben Groessenregel neu gerechnet, damit alles gleich behandelt wird. Handel ab Kerze 900 je Coin.
Fenster, Haelften, Mass und Bootstrap wie in Schritt 37 (01.10.2019 bis 26.08.2026, geteilt am 15.03.2023, Startwert 3811).

Nachbarn: Abstand 0,5 % und 2 % statt 1 % (je Regel).

## Urteil je Kandidat (wie Schritt 37)

1. Sharpe ueber null in beiden Haelften.
2. Sharpe hoeher als K2: ganz und in beiden Haelften.
3. Bootstrap: in mindestens 97,5 % hoeherer Sharpe als K2.
4. Sharpe insgesamt mindestens so hoch wie die feste Mischung aus 30 % BTC und Bargeld, auch bei allen Nachbarn.
5. Groesster Rueckgang kleiner als bei K2: ganz und in beiden Haelften.
6. Sharpe insgesamt mindestens so hoch wie K2.

ERSETZEN = 1 bis 5. MITLAUFEN = 1, 4, 5 und 6. ABGELEHNT = sonst.
MITLAUFEN heisst: neues Spielgeld-Konto ab 01.01.2027 mit neuen Kursen, erste Auswertung nach 6, zweite nach 12 Monaten.

Ohne Stimmrecht: nur BTC, nur BTC/ETH, Kosten 0,30 %, Stop-Schlupf 0,30 %, Ergebnis seit 27.08.2026.

## Vorhersagen

V1: Beide handeln seltener als K2. V2: Punkt 3 faellt bei beiden durch. V3: K3 besteht Punkt 5 nicht.
