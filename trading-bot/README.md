# Trading-Bot (nur Spielgeld)

Handelt BTC, ETH und SOL auf dem Papier, mit echten Kursen und erfundenem Geld. Er kennt keine Börse,
kein Konto und keine Schlüssel und kann kein echtes Geld bewegen.

- Übersicht fürs Handy: https://whyyoudothat.github.io/trading-bot/
- Kosten: 0 €. Er läuft über GitHub Actions, ein Server ist nicht nötig.

## So läuft er

GitHub startet den Bot alle 4 Stunden (`.github/workflows/trading-bot.yml`). Er holt jede 5-Minuten-Kerze
seit dem letzten Lauf und spielt sie nach. Kommt ein Lauf zu spät oder fällt aus, holt der nächste alles
nach, das Ergebnis ist dasselbe. Der Kontostand liegt öffentlich sichtbar in `stand.json` im Branch `bot-daten`.

Von Hand starten: GitHub, **Actions > Trading-Bot > Run workflow**. Abschalten: dort über **… > Disable workflow**.
Schlägt ein Lauf fehl, schickt GitHub normalerweise eine E-Mail. GitHub kann Zeitpläne nach 60 Tagen ohne
Aktivität im Repo abschalten, dann dort wieder einschalten.

## Die Konten

Bot, K2 und X2 kaufen, wenn der Durchschnitt der letzten 20 Vier-Stunden-Kerzen über dem der letzten 50 liegt, und
verkaufen, wenn er darunter fällt. Stop: 2 x ATR(14) unter dem Kaufkurs.

| Konto | Besonderheit | Risiko je Trade | Deckel je Coin |
|---|---|---|---|
| K2 | nach einem Stop erst beim nächsten frischen Signal wieder kaufen | 1 % | 40 % |
| Bot | kauft nach einem Stop sofort nach | 1 % | 40 % |
| X2 | wie Bot, mit Hebel 2 und Zinsen | 2 % | 80 % |

Tagessperre bei 3 % Tagesverlust (X2: 6 %), Notaus bei 50 % unter dem Höchststand.

Ab dem 01.01.2027 laufen zwei Versuche mit, je 1.000 € Spielgeld und 0,15 % Kosten je Seite sofort abgezogen. Regeln und Auswertung stehen
vorab in `forschung/VORREGISTRIERUNG_SCHRITT39.md`:

- **K3:** wie K2, kauft erst bei 1 % Abstand der beiden Durchschnitte und verkauft erst bei -1 %.
- **Langsam:** nur BTC und ETH, einmal am Tag, Anteil nach sechs langsamen Trendsignalen und Schwankung, kein Stop.

`forschung/abgleich_neue_konten.py` prüft, dass der Bot beide Regeln genau wie die Forschungsprogramme rechnet.

## Geprüft

- Umzug vom Hetzner-Server am 26.12.2026, 22:40 UTC, mit allen Kontoständen und offenen Positionen.
- Nachspielen vom 12.11. bis 26.12.2026: dieselben Trades wie auf dem Server, Kontostand 0,03 bis 0,5 % daneben
  (`forschung/live_check.py`).
- `python3 -m unittest` prüft unter anderem: ein Lauf oder viele Läufe ergeben dasselbe, kein Blick in die Zukunft.

## Was die Regel taugt

Ehrlich: Ein Gewinn ist nicht bewiesen. Im Rückblick (10.2020 bis 08.2026, mit Gebühren) kam K2 mit
BTC/ETH/SOL auf 32 % im Jahr bei 37 % größtem Rückgang. Auf 20 anderen Coins, die das Projekt vorher nie
angefasst hatte und von denen fünf später gestrichen wurden, waren es nur **8 % im Jahr bei 39 % Rückgang**.
Einfaches Halten dieser 20 Coins brachte im selben Zeitraum −1 % im Jahr bei 93 % Rückgang. Die Regel schützt also
vor allem vor großen Verlusten.

Mehrere Verbesserungen fielen in vorab festgeschriebenen Tests durch (`forschung/`): die Mischung „Team“ (Schritt 36) und die
langsame „Abstimmung“ in zwei Varianten (Schritt 37). Die Variante mit nur BTC und ETH war knapp: gleich gut wie K2
(Sharpe 1,21 gegen 1,24) bei kleinerem Rückgang (21 % gegen 38 %). Filter mit Funding oder Open Interest haben ebenfalls nicht
geholfen (`recherche/`).

Schritt 38 prüfte zwei Vorschläge von ChatGPT. K3 (SMA 20/50 mit 1 % Sicherheitsabstand) war knapp: Sharpe 1,20 gegen 1,28 bei K2,
Rückgang 26 % gegen 35 %, abgelehnt. K4 (KAMA) handelte viel zu oft und war klar schlechter (0,50).

Bekannte Grenzen: Die drei Konten ziehen Gebühren nicht vom Bargeld ab, sie werden daneben ausgewiesen. Das echte Risiko je Trade liegt mit
Kosten etwas über 1 %. Beides bleibt so, damit der laufende Vergleich vom November gültig bleibt. Neue Konten rechnen netto.

Wichtig zur Einordnung (`forschung/ergebnis_einordnung.txt`): Ohne SOL fällt K2 von Sharpe 1,24 auf 0,97. SOL wurde gewählt, als sein
Anstieg schon bekannt war. Mit denselben zwei Coins war die langsame Regel im Rückblick besser (1,21, 21 % Rückgang gegen 33 %). Das ist
nachträglich gerechnet und deshalb kein Beweis. Ob sie wirklich besser ist, könnte nur ein Papier-Konto mit neuen Kursen zeigen.
Kein Echtgeld.

Kurse: Binance Vision (data-api.binance.vision). Rohdaten liegen nicht im Repo.

## Selbst benutzen

    python3 -m unittest
    cp start.json stand.json && python3 bot.py run

Braucht nur Python 3.9 oder neuer, keine weiteren Pakete.
