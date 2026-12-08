# Dixi Dynasty – Plan

## Entscheidungen
- **Godot 4.5**, typisiertes GDScript, Renderer "Kompatibilität" (läuft auch
  auf schwacher Hardware und auf dem Steam Deck).
- **Realistischer, ernster Look** (Änderung nach Phase-1-Feedback):
  - echte Bilder statt Comic
  - **Seitenansicht** mit leichter Tiefe: hinten etwas kleiner (`data/art.json`)
  - dunkle, schlichte Oberfläche
- **Bilder:** KI-generiert (vom Nutzer erlaubt) und in `assets/sprites/`
  abgelegt. Das Spiel lädt sie automatisch (`scripts/view/art.gd`). Solange
  ein Bild fehlt, wird der alte Platzhalter gezeichnet. Liste mit Prompts:
  `docs/fehlende_assets.md`.
- **Projekt im Unterordner `dixi-dynasty/`.** Die Website im Repo bleibt
  unberührt.
- 1920×1080. Skaliert mit `canvas_items` und `expand`. Bei 1280×800
  (Steam Deck) wird die Spielwelt etwas breiter oder höher angezeigt, und die
  Oberfläche bleibt an den Rändern.

## Struktur
```
project.godot
scenes/        main_menu.tscn, game.tscn
scripts/core/      Spiel-Logik ohne Grafik: World, Actor, Dixi, Gäste,
                   Mitarbeiter-KI, Shop, Ziele, Speichern, Formatierung
scripts/view/      Zeichnen der Spielwelt, Partikel, Kamera
scripts/ui/        HUD, Shop, Ziel-Karte, Menüs, Fenster, Theme
scripts/audio/     Synthesizer für Effekte und Musik
scripts/autoload/  Events (Signalbus), Settings, Audio, Game
data/          alle Zahlen (JSON)
i18n/          texts.csv (EN/DE) → Godot-Übersetzungen
tools/         balance_sim, smoke_test, flow_test, capture
docs/          plan, balancing, fehlende_assets
```

## Architektur
- **`World` ist reine Logik** (`RefCounted`, ohne Nodes). Dieselbe Klasse
  läuft im Spiel und in der Balance-Simulation. Die Ansicht (`scripts/view`)
  hört nur auf Signale.
- **Events-Autoload als Signalbus:** Erfolge, Ziele, Käufe, Speichern.
  Steam-Achievements hängen sich später nur an `Events.achievement_unlocked`.
  Die IDs in `data/achievements.json` sind schon Steam-API-Namen.
- **Eingabe nur über InputMap-Actions** (`InputSetup`), nie direkt über
  Tasten. Für den Controller kommen später nur Bindings dazu.
- **Speichern (`SaveSystem`):**
  - Hülle mit Magic, Version, Zeitstempel, MD5-Prüfsumme.
  - Schreiben: `save.tmp` → prüfen → altes `save.json` wird `save.bak` →
    `tmp` umbenennen.
  - Laden: das neueste gültige von main und tmp, sonst das Backup.
  - `migrate()` für spätere Versionen.
  - Autosave alle 30 s, beim Schließen und beim Verlust des Fensterfokus.
  - Pfade zentral, damit Steam-Cloud später einfach ist.
- **Offline-Einnahmen:** gleitender Durchschnitt des passiven Einkommens,
  maximal 8 h. Dazu ein Willkommen-zurück-Fenster.

## Phase 1 (fertig): Dorffest
| Bereich | Umgesetzt |
|---|---|
| Dixis | 3 Stück, 4 Dreckstufen. Gäste benutzen sie und stellen sich an |
| Putzen | Klicken/Halten, Fortschrittsbalken, Schaum, Funkeln, Geld-Popups, Münzflug |
| Gestank | Leiste, wird im Dixi voll. Voll → Kotzen (3 s, Bildschirm wackelt) |
| Kippe | Stoppt den Gestank 30 s. Cooldown 60 s, kostet 2 € |
| Maske | OP-Maske, sichtbar an der Figur |
| Rutschen | Pfützen von Gästen. Gummistiefel senken die Chance |
| Pissen/Kacken | Knöpfe 2/3. Kacken macht ein Dixi dreckiger. Mit Erfolgen |
| Mitarbeiter | 1 Mitarbeiter: KI, eigener Gestank, Raucherpause, Kotzen, Level, eigenes Werkzeug und eigene Maske |
| Upgrades | Schrubber, OP-Maske, Gummistiefel, Seife, Turnschuhe, Kippenschachtel, Trinkgeldglas, Freibier, Duftbaum, Mitarbeiter-Schrubber, Mitarbeiter-Maske |
| Ziele | "Nächstes Ziel" mit Fortschritt und Tipp. Pfeil beim allerersten Putzen |
| Erfolge | 14 Erfolge (Steam-fähig) |
| Menü | Hauptmenü, Weiterspielen/Neues Spiel, Einstellungen, Pause |
| Einstellungen | Musik, Effekte, Vollbild, Sprache (EN/DE) |
| Technik | Speichern mit Backup, Offline-Einnahmen, Balance-Simulation, automatische Tests |

## Nächste Phasen (noch nicht gebaut)
2. **Baustellen:** Vermietung (passives Einkommen pro Dixi), mehr
   Mitarbeiter, Hochdruckreiniger, Baumarkt-Atemschutz.
3. **Stadtfest:** Saugwagen, Militär-Gasmaske, Teams.
4. **Festival:** riesige Dixi-Reihen, Astronautenhelm.
5. **Biogas:** Dreck wird zu Geld, volle Automatisierung → Yacht-Ende mit
   Abspann. Danach geht das Spiel weiter.

Werkzeug- und Masken-Stufen für diese Phasen stehen schon in `data/`
(`phase`-Feld) und werden im Shop als "Gesperrt" angezeigt.

## Später
- **GodotSteam:** Achievements über `Events`. Cloud-Saves über die Pfade im
  `SaveSystem`.
- **Controller:** Bindings in `InputSetup`, Fokus-Navigation in der UI.
- **Export-Presets** für Windows, Linux und Steam Deck.

## Testen
```
godot --headless --import
godot --headless -s res://tools/smoke_test.gd     # Logik, Speichern, Shop, Übersetzungen, Audio
godot --headless -s res://tools/flow_test.gd      # Menü → Spiel → Pause → Menü → Weiterspielen
godot --headless -s res://tools/balance_sim.gd -- --minutes=50
```
