# Dixi Dynasty

Ein gemütliches Idle-Spiel: vom Dixi-Putzer auf dem Dorffest zum Dixi-Mogul.
Godot 4.5, GDScript.

## Starten
1. Godot 4.5 öffnen → **Importieren** → `dixi-dynasty/project.godot` wählen.
2. **F5** drücken.

## Steuerung
| Aktion | Maus | Tastatur |
|---|---|---|
| Putzen | Dixi anklicken und gedrückt halten | Leertaste / E (nächstes dreckiges Dixi) |
| Laufen | auf die Wiese klicken | WASD / Pfeiltasten |
| Kippe | Knopf unten links | Q oder 1 |
| Pissen / Kacken | Knöpfe unten | 2 / 3 |
| Pause | Menü-Knopf im Shop | Esc / P |

## Tests (headless)
```
godot --headless --import
godot --headless -s res://tools/smoke_test.gd
godot --headless -s res://tools/flow_test.gd
godot --headless -s res://tools/balance_sim.gd -- --minutes=50
```

Echte Bilder: PNGs nach `assets/sprites/` legen (Namen und Prompts in
`docs/fehlende_assets.md`). Das Spiel benutzt sie automatisch.

Mehr dazu: `docs/plan.md`, `docs/balancing.md`, `docs/fehlende_assets.md`.

Spielstand (Windows): `%APPDATA%\Godot\app_userdata\Dixi Dynasty\`
