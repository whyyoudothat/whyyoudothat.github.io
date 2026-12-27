# Schritt 39: Versuch mit neuen Kursen, K3 und "Langsam" gegen K2

Festgeschrieben am 27.12.2026, vor dem Start am 01.01.2027 00:00 UTC. Der Commit auf GitHub ist der Zeitstempel.

Beide Regeln sind im Rueckblick knapp durchgefallen (Schritt 37: A2, Schritt 38: K3). Sie laufen als Versuch auf Wunsch des Nutzers,
nicht als bessere Regel. Nur Spielgeld, je 1.000 Euro.

## Konten

- **K3:** wie in Schritt 38 (SMA 20/50 auf 4h, an ab +1 % Abstand, aus ab -1 %, Stop 2 x ATR(14), nach Stop erst beim naechsten
  Wechsel auf an, 1 % Risiko inklusive Kosten, hoechstens 40 % je Coin, BTC/ETH/SOL). Der Zustand wird aus den letzten 299 fertigen
  4h-Kerzen bestimmt, Start aus. Stops werden auf 5-Minuten-Kerzen geprueft.
- **Langsam:** A2 aus Schritt 37 (BTC und ETH, taeglich um 00:00 UTC, sechs Stimmen, 25 % Schwankungsziel, 20 % Handelsschwelle, kein Stop).
- Beide: 0,15 % Kosten je Seite, sofort vom Bargeld abgezogen, keine Tagessperre. Notaus bei 50 %.

## Vergleich

Alle ab Tagesschluss 31.12.2026: K3, Langsam, K2 (Kosten auf 0,15 % je Seite hochgerechnet), Bitcoin halten,
feste Mischung 30 % Bitcoin und 70 % Bargeld. Mass: Rendite nach Kosten, groesster Rueckgang, Sharpe (Tageswerte).

- Zwischenstand: 01.07.2027. Auswertung: 01.01.2028.
- Bis dahin wird an keiner Regel gedreht. Programmfehler duerfen behoben werden und werden hier vermerkt.
- Zwoelf Monate reichen nicht fuer einen Beweis. Eine Regel gilt nur dann als weiter interessant, wenn sie nach 12 Monaten einen kleineren
  Rueckgang als K2 hat und beim Sharpe nicht hinter der festen Mischung liegt. Sonst wird sie beendet.
- Kein Echtgeld, egal wie es ausgeht.
