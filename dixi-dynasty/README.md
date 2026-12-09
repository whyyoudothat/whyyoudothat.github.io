# Dixi Dynasty

Ein gemütliches Idle-Spiel: vom Dixi-Putzer auf dem Dorffest zum Dixi-Mogul.
Godot 4.5, GDScript, **3D aus der Ich-Perspektive** (Renderer Forward+).

Man läuft frei über das Fest, sieht durch die Augen der Spielfigur, hat das
Werkzeug in der Hand und sieht beim Runterschauen die eigenen Beine.
Für Forward+ braucht der PC eine Grafikkarte mit Vulkan (praktisch jede seit ~2016).

## Starten
1. Godot 4.5 öffnen → **Importieren** → `dixi-dynasty/project.godot` wählen.
2. **F5** drücken.

## Steuerung
| Aktion | Taste |
|---|---|
| Laufen | WASD / Pfeiltasten |
| Umschauen | Maus |
| Putzen | Dixi anschauen (Fadenkreuz) und linke Maustaste oder E / Leertaste halten |
| Shop | Tab oder B |
| Kippe | Q oder 1 |
| Pissen / Kacken | 2 / 3 |
| Menü / Pause | Esc / P |

## Tests (headless)
```
godot --headless --import
godot --headless -s res://tools/smoke_test.gd
godot --headless -s res://tools/flow_test.gd
godot --headless -s res://tools/balance_sim.gd -- --minutes=50
```

3D-Welt: HDRI-Himmel, Boden-Texturen und Modelle (Tische, Mülltonnen, Gras …)
sind von Poly Haven (CC0, frei auch für kommerzielle Spiele), siehe
`assets/3d/` und `tools/art/polyhaven.py`. Die Dixis baut der Code selbst.
Personen, Hände, Werkzeuge und Beine sind selbst erzeugte KI-Fotos
(`assets/sprites/`, Namen und Prompts in `docs/fehlende_assets.md`).

Mehr dazu: `docs/plan.md`, `docs/balancing.md`, `docs/fehlende_assets.md`.

Spielstand (Windows): `%APPDATA%\Godot\app_userdata\Dixi Dynasty\`
