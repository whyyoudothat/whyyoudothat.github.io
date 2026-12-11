# Dixi Dynasty – Plan

## Entscheidungen
- **Godot 4.5**, typisiertes GDScript, Renderer **Forward+** (Vulkan; nötig für
  realistisches Licht, Schatten, SSAO, Nebel). Mobil bleibt "Kompatibilität".
- **Realistischer, ernster Look** (Änderung nach Phase-1-Feedback):
  - echte Bilder und echte Foto-Texturen statt Comic
  - dunkle, schlichte Oberfläche
- **Ich-Perspektive in 3D** (zweite Änderung nach Feedback):
  - Man sieht durch die Augen der Spielfigur, läuft mit WASD, schaut mit der Maus.
  - Rechts unten die Hand mit dem aktuellen Werkzeug (Bürste, Schrubber,
    Hochdruckreiniger, Saugwagen-Schlauch), links die Kippe beim Rauchen.
  - Beim Runterschauen sieht man die eigenen Beine und Schuhe.
  - Maske, Gestank, Übelkeit und das dunkle Dixi-Innere sind Bild-Overlays
    (`shaders/view_overlay.gdshader`).
  - Putzen: Dixi ins Fadenkreuz nehmen (max. 2,4 m) und Maustaste halten.
  - Die Logik bleibt 2D in Pixeln (100 px = 1 m). `Space.to3/to2` rechnet um:
    x bleibt x, 2D-y wird 3D-z.
- **3D-Grafik:**
  - Himmel/Licht: HDRI `meadow_2` (Poly Haven), Sonne passend zum HDRI.
  - Boden: Gras- und Matsch-Fotos; Matsch dort, wo viel gelaufen wird.
  - Modelle von Poly Haven (CC0): Tische, Stühle, Mülltonnen, Fässer,
    Warnschild, Generator, Gras, Löwenzahn usw. (`tools/art/polyhaven.py`).
  - Dixis, Bauzaun, Festzelt und Wimpel baut der Code (`scripts/world3d/`).
  - Ausstattung (`fest_dressing.gd`): Gummimatten und Bohlenweg vor den
    Kabinen, WC-Schildbrücke mit Strahlern, Kabel zum Generator,
    Handwaschbecken, Lichterketten, Bierausschank und Bratwurstbude (mit
    Grillrauch, Personal und Schlange).
  - Menschen: Microsoft Rocketbox (MIT), 37 Figuren mit Skelett.
    `Human3D` spielt die Animationen (gehen, warten, klopfen, putzen, sitzen,
    reden, trinken). Aufbereitung: `tools/art/rocketbox.py` (Modelle,
    Texturen) und `tools/rocketbox_anims.gd` (Animationen ohne Vorwärtsdrift,
    gespeichert in `assets/people/anims/`). Fehlen die Figuren, nimmt das
    Spiel die alten KI-Fotos als Billboards.
  - Hochdruckreiniger: dünne Wasserfäden (Partikel in Flugrichtung
    ausgerichtet) und Sprühnebel am Aufprallpunkt.
  - Kantenglättung: MSAA 2x + SMAA, weiche Schatten (project.godot).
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
scripts/world3d/   3D-Welt: FestWorld, FestivalEnv, FestDressing, Dixi3D,
                   Human3D (3D-Menschen), Person3D (Foto-Ersatz), Loft,
                   FpsPlayer (Ich-Perspektive), ViewModel (Hände/Beine)
scripts/view/      Bild-Lader (Art), 2D-Hilfen für Menü und Icons
shaders/       Boden, Dixi-Plastik mit Dreck, Bauzaun, Pfützen, Overlay
assets/3d/     Poly-Haven-Dateien (HDRI, Texturen, Modelle)
assets/people/ Rocketbox-Figuren (FBX + Texturen) und anims/ (Animationen)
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
  läuft im Spiel und in der Balance-Simulation. Die 3D-Ansicht
  (`scripts/world3d`) hört nur auf Signale.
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

## Offene Welt „Unterpinkelbach“ (gebaut)
- **Story „Durchmarsch-Pils"** (`data/story.json`): Meldungen als Titelseite
  des „Unterpinkelbacher Anzeigers" (`scripts/ui/story_paper.gd`). Kein
  Level-System: man kauft Gebiete und Dixis im Shop (Reiter „Welt").
- **7 Gebiete** (`data/locations.json`): Festwiese (Start, 3 Dixis),
  Dorfplatz, Baustelle, Festival „Matschrock", Stadion an der Kläranlage,
  Rastplatz „Pinkelpause" an der Autobahn, Yachthafen. Jedes Gebiet hat eigene
  Dixi-Plätze, Gäste und Mitarbeiter-Plätze. Werte in `docs/balancing.md`.
- **Finale:** Bierkanone kaufen → im Hafen an der Kanone F drücken →
  Zeitlupe: Braumeister Hopfinger trinkt sein eigenes Pils, bläht sich auf und
  platzt zu Bierschaum. Danach läuft das Spiel weiter. Laut Simulation nach
  gut 3 Stunden erreichbar. Kanone: Edelstahlfass mit Messingrohr auf
  Fahrgestell; Bierstrahl als Schlauch-Mesh mit Fließ-Shader; Schaum aus
  weichen Partikeln; Kamera über die Kanone, dann vom Bug der Yacht.
- **Gelände:** Höhenkarte 2,5 × 2,5 km (4-m-Raster) + Bodenmaske (1-m-Raster)
  werden beim Start berechnet (`terrain_data.gd`, ca. 2 s). Die Grafikkarte
  verschiebt flache Gitter nach der Höhenkarte (`terrain.gdshader`). Böden:
  Gras (2 Fotos gemischt), Waldboden, Äcker (gepflügt, junges Getreide,
  Weizen, Raps), Schotter, Matsch, Uferstreifen. Wo das Gelände unter dem
  Wasserspiegel liegt, stehen Weiher (eine große Wasserfläche, das Gelände
  verdeckt sie sonst); an den Ufern wächst Schilf.
- **Bäume:** eigener Generator (Linde, Eiche, Birke, Fichte), ~66 000 Bäume,
  nah echtes 3D, mittel vereinfacht, weit weg als Bild (Impostor).
- **Gras:** echte Halme in 12-m-Kacheln um den Spieler, wiegen im Wind.
- **Straßen:** Asphalt mit Markierungen, Autobahn mit Leitplanken und Verkehr.
- **Transporter „Scheiß-Manfred":** fährt auf dem Gelände, prallt ab, zählt
  gefahrene Meter (Erfolg „Asphalt-Cowboy"), Tuning-Upgrade, Plüschwürfel.
- **Yacht und Boote:** Rumpf aus Querschnitten (`Sites3D._hull`) mit
  Wasserlinie, Zierstreifen, Spiegelheck, Holzdeck, Bordwand und Reling.
- **Ekel-Stufen am Dixi** (`dixi_3d.gd`, `gross.gd`): ab „Voll“ ein brauner
  Handabdruck an der Tür, bei „Biohazard“ Haufen vor der Tür, Schuhspuren,
  Handabdrücke, Schmiere außen, braune Laufspuren im Kunststoff-Shader,
  Klopapier-Schleppe und Fliegen um den Haufen.
- **Geheimnisse** (`easter_eggs.gd`): Gummiente im Brunnen, Gartenzwerg,
  Excalibürste, das erste Dixi von 1972, Flaschenpost, Stadion-Megafon,
  Hafenkatze, Backstage-Pass. Gefunden = nah rangehen.
- **Leben:** Dorfbewohner, Festival-Fans, Bauarbeiter, Zuschauer, Leute am
  Hafen und Rastplatz (`ambient_people.gd`), Klopapierrollen im Wind.
- **Geräusche** (alle selbst erzeugt, `sfx_library.gd`): Tür knallt, Riegel,
  Stöhnen, Plumps, Pinkeln, Klopapier, Rülpser, Spülpumpe, Fliegensummen
  (als 3D-Klang an den Dixis), Festlärm, Motor, Hupe, Bierschaum,
  Kirchenglocke (schlägt alle paar Minuten dreimal), Vogelgezwitscher,
  Konzert von „Die Flitzkacke“ auf der Matschrock-Bühne (hört man dumpf über die
  Wiese), Ballschüsse und Torhupe im Stadion.
- **Matschrock-Bühne:** Dreigurt-Gittertraversen, Band mit Schlagzeug auf
  Podest, Verstärkern, Gitarren auf Ständern, Mikro und Monitorboxen,
  Bandname auf der LED-Wand.
- **Stadion:** Altherren-Kick mit echtem Ball (der Nächste läuft hin und spielt
  ab, manchmal Torschuss – bei Tor jubeln alle).
- **Menschen** starten sofort mit einer Ruhe-Animation (vorher kurz T-Pose).

## Ideen für später
- Echte Geräusch-Aufnahmen (CC0, z. B. aus FSD50K) statt Synthesizer.
- Tag/Nacht, Regen, Gewitter (Dixi kippt um).
- Mehr Gebiete hinter den Bergen.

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
