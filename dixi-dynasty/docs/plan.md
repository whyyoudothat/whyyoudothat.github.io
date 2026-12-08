# Dixi Dynasty – Plan Phase 1 (Vertical Slice)

Stand: vor Projektstart. Offene Punkte stehen unten unter "Annahmen".

## Ziel von Phase 1
Ein spielbares Dorffest mit 3 Dixis, das sich schon "fertig" anfühlt:
putzen, Geld verdienen, upgraden, ersten Mitarbeiter einstellen, speichern.
Spielzeit für Phase 1: ca. 15–20 Minuten bis "alles aus Phase 1 gekauft".

## Projektstruktur (Godot 4.5, GDScript typisiert)
```
project.godot
scenes/   main_menu, game (Dorffest), player, dixi, worker, puddle, ui/*
scripts/  autoload/ (GameState, Economy, SaveSystem, Settings, Audio, Events)
          gameplay/ (player, dixi, worker, puddle, stench)
          ui/       (hud, shop, tooltip, popups, welcome_back)
data/     dixis.json, tools.json, masks.json, upgrades.json, workers.json,
          balance.json (globale Werte: Gestank-Raten, Kippe, Rutsch-Chance …)
i18n/     texts.csv  (Englisch + Deutsch, Godot-Übersetzungssystem)
assets/   nur vorhandene Assets; sonst Platzhalter-Formen
docs/     plan.md, fehlende_assets.md, balancing.md
tools/    balance_sim.gd (headless Simulation des Spieldurchlaufs)
```

## Architektur-Grundsätze
- **Events-Autoload (Signalbus):** Spiel-Ereignisse wie `dixi_cleaned`,
  `player_puked`, `poop_done`. Später hängen sich Steam-Achievements nur an
  diese Signale – kein Umbau nötig.
- **Daten getrennt vom Code:** Alle Preise/Raten in `data/*.json`,
  geladen von einem `DataDb`-Autoload. Kostenformel `base * growth^owned`.
- **Große Zahlen:** `float` + eigene Formatierung (1.2K, 3.4M …). Reicht bis
  1e308, für dieses Spiel mehr als genug.
- **Eingabe über InputMap-Actions** (nicht direkt Maus/Tasten abfragen) →
  Controller-Support später leicht.
- **Speichern:** `SaveSystem` schreibt JSON mit `version`-Feld in
  `user://save.tmp`, prüft es, benennt alte Datei zu `save.bak` um, dann
  `save.tmp → save.json`. Laden: erst `save.json`, bei Fehler `save.bak`.
  Migrationen pro Versionsnummer. Autosave alle 30 s + beim Beenden
  (`NOTIFICATION_WM_CLOSE_REQUEST`). Pfad zentral → Steam-Cloud später einfach.
- **Offline-Einnahmen:** Zeitstempel im Save, Ertrag der Mitarbeiter
  hochgerechnet, max. 8 h, Willkommen-zurück-Fenster.

## Inhalte Phase 1
| Bereich | Umfang |
|---|---|
| Dixis | 3 Stück, Dreckstufen Sauber → Benutzt → Voll → Biohazard (verdrecken mit der Zeit) |
| Putzen | Hinlaufen, Klicken/Halten, Fortschrittsbalken, Schaum-/Fliegen-Partikel, Geld-Popups |
| Gestank | Leiste füllt sich im Dixi (stärker bei mehr Dreck), voll → Kotzen ~3 s + Screen-Shake |
| Kippe | Stoppt Gestank 30 s, Cooldown, kleiner Preis |
| Maske | OP-Maske (Stufe 1), sichtbar an der Figur |
| Ausrutschen | Zufällige Pfützen, ~1 s Rutsch-Animation |
| Pissen/Kacken | Zwei Spaß-Buttons; Kacken verdreckt einen Dixi |
| Mitarbeiter | 1 Mitarbeiter mit eigener Gestank-Leiste, Raucherpause, Kotzen, Level |
| Upgrades (7) | Schrubber, OP-Maske, Gummistiefel, Bessere Seife (+Geld), Flinke Füße (Tempo), Trinkgeldglas (+Geld), Mitarbeiter-Schrubber |
| UI | HUD (Geld, Gestank, Kippe), Shop mit Tooltips, "Nächstes Ziel"-Anzeige |
| Menü | Hauptmenü, Einstellungen (Musik/Effekte, Vollbild/Fenster, Sprache) |
| Juice | Zahlen-Popups, Partikel, Tweens auf Buttons, Shake, Sound bei jeder Aktion |
| Technik | Speichern/Laden, Autosave, Backup, Offline-Einnahmen, EN/DE |

## Zielwerte (Phase 1)
- Erstes Upgrade nach ~1 Minute
- Erster Mitarbeiter nach ~8–12 Minuten
- Die Balancing-Simulation (`tools/balance_sim.gd`, headless) gibt die
  Zeitpunkte aus; Werte in `data/` werden angepasst, bis es passt.

## Testen
Nach jedem größeren Schritt: `godot --headless --import` und ein kurzer
headless Lauf, alle Fehler/Warnungen beheben. Zusätzlich die Balance-Sim.

## Annahmen (bis zur Antwort auf die Rückfragen)
- Der Ordner `assets/` existiert noch nicht → alles als saubere,
  einheitliche Platzhalter-Formen; Liste in `docs/fehlende_assets.md`.
- Seitenansicht (Dixis nebeneinander auf einer Wiese), Figur läuft per
  Klick auf einen Dixi bzw. mit A/D.
- Godot 4.5 stable.
