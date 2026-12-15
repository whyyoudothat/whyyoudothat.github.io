# Dixi Dynasty

Ein gemütliches Idle-Spiel: vom Dixi-Putzer auf dem Dorffest zum Dixi-Mogul.
Godot 4.5, GDScript, **3D aus der Ich-Perspektive** (Renderer Forward+).

**Die Geschichte:** Braumeister Hubert Hopfinger bringt das „Durchmarsch-Pils“
auf den Markt – es geht durch wie nix. Auf einmal muss der ganze Landkreis
dringend aufs Klo. Du startest mit 3 Dixis auf der Festwiese und baust ein
Imperium auf: Dorfplatz, Baustelle, Festival, Stadion, Rastplatz an der
Autobahn und Yachthafen. Am Ende wartet Hopfinger auf seiner Yacht – und die
Bierkanone. (Spieldauer bis zum Finale: gut 3 Stunden.)

**Die Welt:** eine offene Landschaft von gut 2,5 × 2,5 km mit Hügeln, Bergen,
Wäldern, Feldern, einem See und einer Autobahn. Alle Orte kann man zu Fuß oder
mit dem Firmenwagen „Scheiß-Manfred“ erreichen. Überall sind 8 Geheimnisse
versteckt (Tipp: eine goldene Klobürste steckt irgendwo in einem Stein).

Man läuft frei über das Fest, sieht durch die Augen der Spielfigur, hat das
Werkzeug in der Hand und sieht beim Runterschauen die eigenen Beine.
Für Forward+ braucht der PC eine Grafikkarte mit Vulkan (praktisch jede seit ~2016).

## Starten
1. Godot 4.5 öffnen → **Importieren** → `dixi-dynasty/project.godot` wählen.
2. **F5** drücken.

## Steuerung
| Aktion | Taste |
|---|---|
| Laufen / Sprinten | WASD / Pfeiltasten, Shift sprinten |
| Springen / Ducken | Leertaste / Strg |
| Umschauen | Maus |
| Kamera | V: Ich-Perspektive ↔ Sicht von hinten |
| Putzen | Dixi anschauen (Fadenkreuz) und linke Maustaste oder E halten |
| Dixi-Tür | F (halten = langsam öffnen, kurz = aufreißen) |
| Shop | Tab oder B |
| Kippe | Q oder 1 |
| Pissen / Kacken | 2 / 3 |
| Transporter ein-/aussteigen | F (nah am Wagen) |
| Fahren | W/S Gas/Bremse/Rückwärts, A/D lenken, Leertaste Handbremse (Driften), Linksklick hupen, V Motorhauben-Sicht |
| Karte | M |
| Bierkanone (Finale) | F an der Kanone im Yachthafen |
| Menü / Pause | Esc / P |

Dosen, Flaschen, Becher, Leitkegel, Plastikstühle und das Warnschild kann man
im Laufen wegkicken oder mit dem Transporter umfahren.
Im Badesee kann man knietief ins Wasser waten (langsamer, mit Spritzern).
Wo der Hochdruckreiniger hinspritzt, wird der Boden nass und glänzt; wer
durchläuft, hinterlässt nasse Fußabdrücke.

In den Einstellungen (Esc → Einstellungen) lassen sich Mausempfindlichkeit,
Maus-Y umkehren, Kopfwippen und Sichtfeld einstellen.

## Tests (headless)
```
godot --headless --import
godot --headless -s res://tools/smoke_test.gd
godot --headless -s res://tools/flow_test.gd
godot --headless -s res://tools/move_test.gd   # Laufen, Springen, Tür, Kamera
godot --headless -s res://tools/van_test.gd    # Fahrphysik
godot --headless -s res://tools/kick_test.gd   # Umstoßen
godot --headless -s res://tools/wade_test.gd   # Waten im Badesee
godot --headless -s res://tools/hitch_test.gd  # Ruckeln: Fahrt über die Karte, misst jeden Frame
godot --headless -s res://tools/balance_sim.gd -- --minutes=50
```

3D-Welt: HDRI-Himmel, Boden-Texturen und Modelle (Tische, Mülltonnen, Gras …)
sind von Poly Haven (CC0, frei auch für kommerzielle Spiele), siehe
`assets/3d/` und `tools/art/polyhaven.py`. Dixis, WC-Schildbrücke,
Handwaschbecken, Lichterketten, Bierausschank und Bratwurstbude baut der Code
selbst (`scripts/world3d/`).
Die Menschen (Gäste, Mitarbeiter, Festbesucher, Personal an den Ständen) sind
echte animierte 3D-Figuren aus Microsoft Rocketbox (MIT-Lizenz, Text in
`assets/people/LIZENZ.md`); aufbereitet mit `tools/art/rocketbox.py` und
`tools/rocketbox_anims.gd`.
Hände, Werkzeuge und Beine in der Ich-Perspektive sind selbst erzeugte KI-Fotos
(`assets/sprites/`, Namen und Prompts in `docs/fehlende_assets.md`).

Offene Welt (`scripts/world3d/open/`), alles eigener Code ohne Plugins:
- `terrain_data.gd` Höhenkarte + Bodenmaske, `open_world.gd` Gelände auf der
  Grafikkarte (`shaders/terrain.gdshader`), Straßen, Leitplanken, See.
- `tree_gen.gd` erzeugt Linden, Eichen, Birken und Fichten (Idee nach
  „ez-tree“ von Daniel Greenheck, MIT-Lizenz), `tree_scatter.gd` verteilt
  ~66 000 Bäume mit drei Detailstufen (nah, mittel, Bild).
- `grass_field.gd` Grashalme rund um den Spieler (`shaders/grass.gdshader`).
- `sites_3d.gd` baut die Orte, `places_3d.gd` die Festplätze (Kirmes mit
  Kettenflieger und Riesenrad, Badesee mit Campingplatz, Weinfest am
  Weinberg, Bauernhof mit Hoffest), `van_3d.gd` den Transporter (Fahrphysik
  mit Drift, Federung, Gängen), `finale.gd` das Finale, `ambient_people.gd`
  die Leute, `easter_eggs.gd` die Geheimnisse, `fun_events.gd`
  Klopapierrollen im Wind und den Festlärm.
- `../kickables.gd` Dinge zum Umstoßen, `../wet_spots.gd` nasse Stellen und
  Fußabdrücke vom Hochdruckreiniger, `../../audio/ambience.gd` Wind, Blätter,
  Wald, Dorf, See, leises Stimmengemurmel und Lachen.

Geräusche: echte Aufnahmen (Schritte je Boden, Wind, Wald, Leute, Motor,
Autotür, Tiere) aus dem „Oculus Audio Pack 1“ (CC BY 4.0, Nennung in
`assets/sounds/LIZENZ.md` – muss in die Credits), dazu selbst erzeugte Klänge.

Mehr dazu: `docs/plan.md`, `docs/balancing.md`, `docs/fehlende_assets.md`.

Spielstand (Windows): `%APPDATA%\Godot\app_userdata\Dixi Dynasty\`
