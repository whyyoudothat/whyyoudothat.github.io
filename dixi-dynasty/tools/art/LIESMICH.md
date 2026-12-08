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
| `init` + `strength` | Bild-zu-Bild, z. B. dasselbe Dixi nur dreckiger |
| `flip` | Bild spiegeln |
