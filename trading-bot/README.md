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

## Die drei Konten

Alle kaufen, wenn der Durchschnitt der letzten 20 Vier-Stunden-Kerzen über dem der letzten 50 liegt, und
verkaufen, wenn er darunter fällt. Stop: 2 x ATR(14) unter dem Kaufkurs.

| Konto | Besonderheit | Risiko je Trade | Deckel je Coin |
|---|---|---|---|
| K2 | nach einem Stop erst beim nächsten frischen Signal wieder kaufen | 1 % | 40 % |
| Bot | kauft nach einem Stop sofort nach | 1 % | 40 % |
| X2 | wie Bot, mit Hebel 2 und Zinsen | 2 % | 80 % |

Tagessperre bei 3 % Tagesverlust (X2: 6 %), Notaus bei 50 % unter dem Höchststand.

## Geprüft

- Umzug vom Hetzner-Server am 26.12.2026, 22:40 UTC, mit allen Kontoständen und offenen Positionen.
- Nachspielen vom 12.11. bis 26.12.2026: dieselben Trades wie auf dem Server, Kontostand 0,03 bis 0,5 % daneben
  (`forschung/live_check.py`).
- `python3 -m unittest` prüft unter anderem: ein Lauf oder viele Läufe ergeben dasselbe, kein Blick in die Zukunft.

## Was die Regel taugt

Ehrlich: Ein Gewinn ist nicht bewiesen. Im Rückblick (10.2020 bis 08.2026, mit Gebühren) kam K2 mit
BTC/ETH/SOL auf 32 % im Jahr bei 37 % größtem Rückgang. Auf 20 anderen Coins, die das Projekt vorher nie
angefasst hatte und von denen vier später gestrichen wurden, waren es nur **8 % im Jahr bei 39 % Rückgang**.
Einfaches Halten dieser 20 Coins brachte im selben Zeitraum −1 % im Jahr bei 93 % Rückgang. Die Regel schützt also
vor allem vor großen Verlusten.
Die neue Mischung „Team“ fiel im vorab festgeschriebenen Test durch (`forschung/`). Kein Echtgeld.

## Selbst benutzen

    python3 -m unittest
    cp start.json stand.json && python3 bot.py run

Braucht nur Python 3.9 oder neuer, keine weiteren Pakete.
