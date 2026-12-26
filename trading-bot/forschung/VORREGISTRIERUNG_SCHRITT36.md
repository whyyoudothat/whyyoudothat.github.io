# Schritt 36: "Team" gegen K2

Festgeschrieben, BEVOR der Kandidat gerechnet wurde. Der Commit auf GitHub ist der Zeitstempel.

## Anlass

Der Server geht zu Ende, der Bot wird neu gebaut. Der Nutzer will einen besseren Bot.
Bisher 38 gerechnete Zellen mit Krypto (Schritte 29 und 31 bis 34): Keine Regel schlug K2 verlaesslich.
Auffaellig war: K2 war in der 2. Haelfte stark, das Donchian-Ensemble K6 in der 1. Haelfte.

## Schwaeche, vorher benannt

Der Kandidat besteht aus zwei schon gerechneten Regeln. Auf BTC/ETH/SOL ist das Ergebnis deshalb
KEINE frische Pruefung. Frisch ist nur Gruppe C.

## Kandidat K10 "Team" (genau einer, kein Nachbessern)

Ein Konto, BTC ETH SOL, kein Hebel, nie mehr als das Bargeld.
- Haelfte 1: K2 mit halber Groesse (Risiko 0,5 %, Deckel 20 % je Position).
- Haelfte 2: K6 mit Schwankungs-Steuerung und halber Groesse
  (9 Rueckblicke 5/10/20/30/60/90/150/250/360 Tage, je Coin und Teilsystem 1/54 des Kontos
  mal min(1, 25 % / Jahres-Schwankung der letzten 90 Tagesrenditen)).

Nachbarn: (a) 1/3 K2 + 2/3 K6-Vol, (b) 2/3 K2 + 1/3 K6-Vol, (c) 1/2 K2 + 1/2 K6 ohne Schwankungs-Steuerung.

## Gemeinsam

Wie Schritt 33: Binance 4h, Gebuehr 0,1 % je Seite, 0,1 % Schlupf auf Stops in der Kerze, Start 1.000,
Zeitfenster 01.10.2020 bis 27.08.2026 00:00 UTC, je Coin ab Kerze 2200, Haelften geteilt am 21.11.2023.
M = Jahresrendite / groesster Rueckgang. Rechner: `kern.py`, trifft Bot, K2, K4, K5, K6 aus Schritt 32/33.

## Gruppe C (frisch)

Alle USDT-Paare auf Binance mit Handel seit spaetestens 01.07.2020, ohne die 13 bekannten Coins, ohne
Stablecoins, Waehrungen und Hebel-Token. Daraus die 20 mit dem groessten Umsatz im 3. Quartal 2020.
Auch spaeter gestrichene Coins bleiben drin (kein Ueberlebenden-Fehler). Start je Coin: 01.10.2020,
fruehestens Kerze 2200. Endet ein Coin, wird zum letzten Kurs verkauft.
- C1: 20 Einzelkonten, Groessen wie bei Gruppe B in Schritt 33 (K6-Teil je Teilsystem 1/18, K2-Teil 0,5 % / 20 %).
- C2: ein gemeinsames Konto, alle Groessen mal 3/20.

## Urteil gegen K2

1. Rendite ueber null: ganz und beide Haelften.
2. M groesser als K2: ganz und beide Haelften.
3. 2000 Zuege von Vierteljahren (Startwert 3611): in mindestens 97,5 % besser als K2.
4. Gruppe C: C1 bei mindestens 13 von 20 Coins besser als K2 UND C2 mit groesserem M als K2.
5. Alle drei Nachbarn mit groesserem M als K2.
6. Rendite mindestens halb so gross wie beim Bot.

GRUEN = alle. GELB = Punkt 2 ganz UND Punkt 4. ROT = sonst.

## Folge, vorher festgelegt

- GRUEN: Team wird Haupt-Konto. GELB: Team laeuft als zusaetzliches Papier-Konto, Beschriftung "nicht bewiesen".
  ROT: Team laeuft nicht. Bot, K2 und X2 laufen in jedem Fall unveraendert weiter.
- Kein Echtgeld, egal wie es ausgeht.

## Vorhersagen

V1: Punkt 3 faellt durch. V2: Team hat einen kleineren Rueckgang als K2. V3: Endfarbe GELB.
