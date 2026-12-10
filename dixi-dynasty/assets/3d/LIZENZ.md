# Herkunft der 3D-Dateien

Alles in `hdri/`, `models/` und `textures/` (außer `textures/grime/`) stammt von
**Poly Haven** (https://polyhaven.com) und steht unter **CC0** (gemeinfrei):
frei verwendbar, auch kommerziell, ohne Namensnennung. Wir nennen Poly Haven
trotzdem in den Credits.

| Ordner | Poly-Haven-ID |
|---|---|
| hdri/meadow_2 | meadow_2 (4k) |
| hdri/kloofendal_48d_partly_cloudy_puresky | kloofendal_48d_partly_cloudy_puresky (4k) |
| textures/* | gleichnamige Texturen (Gras, Waldboden, Acker, Schotter, Fels, Asphalt, Pflaster, Putz, Ziegel, Dachziegel, Container, Wellblech, Beton, Rinde, Sand) |
| textures/sparse_grass | sparse_grass |
| textures/brown_mud_leaves_01 | brown_mud_leaves_01 |
| textures/wood_planks_grey | wood_planks_grey |
| models/* | gleichnamige Modelle (1k-Texturen, glTF) |

`textures/grime/` sind selbst mit KI erzeugte Schmutz-Fotos (siehe
`tools/art/jobs_grime.json`).

Neu laden: `python tools/art/polyhaven.py` (Liste in der Datei).

## Code-Ideen von anderen

- Baum-Generator (`scripts/world3d/open/tree_gen.gd`): angelehnt an
  **ez-tree** von Daniel Greenheck (https://github.com/dgreenheck/ez-tree),
  MIT-Lizenz (Äste rekursiv wachsen lassen, Blätter als gekreuzte Bildkarten).
  Die Blatt- und Rindenbilder malt das Spiel selbst. Lizenztext von ez-tree:

```
MIT License

Copyright (c) Daniel Greenheck

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
