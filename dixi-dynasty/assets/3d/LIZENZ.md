# Herkunft der 3D-Dateien

Alles in `hdri/`, `models/` und `textures/` (außer `textures/grime/`) stammt von
**Poly Haven** (https://polyhaven.com) und steht unter **CC0** (gemeinfrei):
frei verwendbar, auch kommerziell, ohne Namensnennung. Wir nennen Poly Haven
trotzdem in den Credits.

| Ordner | Poly-Haven-ID |
|---|---|
| hdri/meadow_2 | meadow_2 (4k) |
| textures/sparse_grass | sparse_grass |
| textures/brown_mud_leaves_01 | brown_mud_leaves_01 |
| textures/wood_planks_grey | wood_planks_grey |
| models/* | gleichnamige Modelle (1k-Texturen, glTF) |

`textures/grime/` sind selbst mit KI erzeugte Schmutz-Fotos (siehe
`tools/art/jobs_grime.json`).

Neu laden: `python tools/art/polyhaven.py` (Liste in der Datei).
