# Realistische Bilder kostenlos erzeugen

Alle Bilder in `assets/sprites/` wurden **lokal und kostenlos** erzeugt. Es
gibt keine Bezahl-API und keine Cloud, nur freie Open-Source-Modelle.

## Modelle und Lizenzen
| Teil | Modell | Lizenz |
|---|---|---|
| Bild-KI | Stable Diffusion XL Base 1.0 | CreativeML OpenRAIL++-M (kommerziell erlaubt) |
| Schnell (4 Schritte) | ByteDance SDXL-Lightning 4-Step-LoRA | OpenRAIL++-M |
| Gleiche Person in allen Bildern | h94 IP-Adapter Plus SDXL | Apache-2.0 |
| Posen (laufen, kotzen, rutschen …) | xinsir ControlNet OpenPose SDXL | Apache-2.0 |
| Freistellen | rembg / isnet-general-use | MIT / Apache-2.0 |

Alles läuft auf der CPU. Pro Bild dauert es etwa 45 s mit 4 Kernen und
braucht etwa 11 GB RAM.

## Benutzen
```
python -m venv aienv && . aienv/bin/activate
pip install torch diffusers transformers accelerate safetensors peft "rembg[cpu]" pillow huggingface_hub

python tools/art/gen.py tools/art/jobs.json          # Dixis, Hintergründe, Besucher, Icons
python tools/art/poses.py                            # Posen-Skelette zeichnen (poses/*.png)
python tools/art/gen_pose.py tools/art/jobs_pose.json  # Spieler/Mitarbeiter in allen Posen
python tools/art/gen.py tools/art/jobs_rest.json     # restliche Icons
python tools/art/gen.py tools/art/jobs_guests.json   # weitere Festbesucher
python tools/art/gen.py tools/art/jobs_grime.json    # Schmutz-Foto für die Dixi-Stufen
python tools/art/dirt.py tools/art/out/dixi_0.png tools/art/raw/grime__0.png tools/art/raw/grime__1.png
python tools/art/recolor.py player_clean__0           # rote Kappe -> blaugrau (einheitlich)
python tools/art/install.py player_idle=player_idle__0 dixi_1=dixig_1 ...   # ins Spiel kopieren
```
- Ergebnisse landen in `tools/art/out/`. Die guten Bilder kommen dann nach
  `assets/sprites/`.
- Einzelne Bilder neu erzeugen: die ID hinten anhängen, z. B.
  `gen.py jobs.json dixi_0`.
- Im Job steuern folgende Felder das Ergebnis:

| Feld | Wirkung |
|---|---|
| `seed` / `seeds` | Variante (anderer Seed = anderes Bild) |
| `ref` + `ip` | Referenzperson und wie stark sie übernommen wird |
| `pose` + `cn` | Skelett-Vorlage und wie genau sie eingehalten wird |
| `init` + `strength` | Bild-zu-Bild (mit 4 Schritten ändert es kaum etwas) |
| `flip` | Bild spiegeln |

## Was gut funktioniert hat
- **Dixi-Schmutzstufen:** Bild-zu-Bild macht das Dixi kaum dreckiger. Darum
  legt `dirt.py` ein echtes Schmutz-Foto stufenweise über das saubere Dixi.
  So bleibt die Form in allen Stufen gleich.
- **Gleiche Figur in allen Posen:** IP-Adapter (Referenzbild) plus ControlNet
  (Skelett aus `poses.py`). Die Kappenfarbe schwankt trotzdem; `recolor.py`
  färbt rote Kappen blaugrau.
- **Speicher:** Nur ein Bild-Prozess gleichzeitig. `gen.py` brennt die LoRA
  nicht ein und gibt Speicher sofort zurück, sonst reichen 14 GB nicht.
- `install.py` schneidet leere Ränder ab und verkleinert: Figuren auf 640 px
  Höhe, Icons auf 512 px, Hintergründe auf 1920 px Breite (JPG).

## Ich-Perspektive (Hände, Werkzeuge, Beine)
```
python tools/art/gen.py tools/art/jobs_pov.json   # Rohbilder "first person point of view"
python tools/art/pov.py tools/art/raw             # freistellen -> assets/sprites/pov_*.png
```
- Welche Rohbilder genommen werden und wie (Drehung, Zuschnitt, Teile
  entfernen), steht oben in `pov.py` (`PICKS`).
- Die Beine werden nicht mit rembg freigestellt (die Jeans wurde dabei halb
  durchsichtig), sondern der grüne Rasen wird wie ein Greenscreen entfernt.
- Bild-IDs: `pov_legs`, `pov_legs_boots` (optional, sonst `pov_legs`),
  `pov_cig` und `pov_<Werkzeug-ID>` aus `data/tools.json`.

## 3D-Dateien von Poly Haven (CC0)
```
python tools/art/polyhaven.py            # alles aus der Liste in polyhaven.py
python tools/art/polyhaven.py meadow_2   # nur einzelne
```
Lädt HDRI, Texturen und Modelle nach `assets/3d/`. CC0 heißt: frei, auch für
ein kommerzielles Steam-Spiel, keine Namensnennung nötig (wir nennen sie
trotzdem in den Credits).

## 3D-Menschen: Microsoft Rocketbox (MIT)
Quelle: https://github.com/microsoft/Microsoft-Rocketbox (MIT, frei auch für
kommerzielle Spiele; Lizenztext in `assets/people/LIZENZ.md`).
```
git clone --depth 1 https://github.com/microsoft/Microsoft-Rocketbox <ordner>
python tools/art/rocketbox.py <ordner>          # Figuren + Texturen nach assets/people/
godot --headless --import
godot --headless -s res://tools/rocketbox_anims.gd   # Animationen nach assets/people/anims/
```
- `rocketbox.py` kopiert die ausgewählten Figuren (Liste oben im Skript),
  macht aus den TGA-Texturen JPG/PNG (Farbe, Normal, Rauheit, Haare mit Alpha)
  und legt die Animations-FBX in `assets/_rb_anims/` ab (nicht im Repo).
- `rocketbox_anims.gd` schneidet die Vorwärtsbewegung aus den Gehanimationen
  heraus (das Spiel bewegt die Figur selbst) und merkt sich die echte
  Gehgeschwindigkeit, damit die Füße nicht rutschen.
