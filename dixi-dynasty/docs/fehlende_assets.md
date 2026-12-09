# Bilder für den realistischen Look

> **Stand:** Die Bilder für Phase 1 sind erzeugt und liegen in
> `assets/sprites/`. Sie wurden kostenlos mit lokaler Open-Source-KI
> gemacht, siehe `tools/art/LIESMICH.md`. Diese Liste beschreibt, welche
> Dateien das Spiel kennt.

**Stil:** realistisch und ernst, wie echte Fotos. Keine Comic-Grafik.
**Ansicht:** Seitenansicht, also Kamera auf Augenhöhe. Die Dixis stehen in
einer Reihe, die Menschen laufen davor.

Das Spiel lädt die Bilder **automatisch** aus `assets/sprites/`. Fehlt ein
Bild, zeichnet es den alten Platzhalter. Man kann also Bild für Bild
austauschen. Größen und Perspektive stehen in `data/art.json`.

## Regeln für alle Bilder
- Format **PNG**.
- Figuren und Objekte mit **transparentem Hintergrund**. Leere Ränder sind
  egal, das Spiel schneidet sie selbst ab.
- **Füße bzw. Boden genau unten** im Bild.
- Alle Personen **schauen nach rechts**. Das Spiel spiegelt sie, wenn sie
  nach links laufen.
- Figuren reichen mit **640 px Höhe** (das Spiel zeigt sie etwa 200 px hoch).
- Gleiches Licht überall: Tageslicht, später Nachmittag, Sonne von links.
- Damit die Hauptfigur in allen Posen gleich aussieht: zuerst `player_idle`
  erzeugen. Dieses Bild dann bei allen anderen Posen als
  **Referenzbild** mitgeben. Beim Mitarbeiter genauso.

**Grund-Prompt** (an jeden Prompt unten anhängen):
> photorealistic, real photograph, full body, side view facing right,
> isolated on transparent background, natural daylight from the left,
> 50mm lens, sharp focus, no text, no watermark

## Liste (Phase 1: Dorffest)

### Umgebung
| Datei | Inhalt / Prompt |
|---|---|
| `bg_village_fest.png` (1920×1080, ohne Transparenz) | German village fair on a meadow, eye-level wide shot, beer tent with blue-white stripes on the left, maypole, bunting, wooden fence, trees, empty trampled grass area in the middle for portable toilets, late afternoon sun |
| `menu_bg.png` (optional) | Row of blue portable toilets at a German village fair, dramatic evening light, cinematic |
| `prop_beer_table.png` (optional) | German beer garden table with benches and beer mugs |
| `prop_hay.png`, `prop_bin.png` (optional) | Hay bale; green plastic wheelie bin |

### Dixis (Mobiltoilette, Front, Tür zu)
| Datei | Prompt |
|---|---|
| `dixi_0.png` | Clean blue portable toilet cabin, front view, door closed, brand-new plastic |
| `dixi_1.png` | Same portable toilet, slightly used, some dirt and footprints at the bottom |
| `dixi_2.png` | Same portable toilet, dirty, stains, muddy, toilet paper stuck on the door |
| `dixi_3.png` | Same portable toilet, extremely filthy, grime, stains, flies, overflowing feel |
| `dixi_open.png` (optional, fehlt noch) | Same portable toilet, door wide open, inside visible |

`dixi_1` bis `dixi_3` entstehen aus `dixi_0` mit `tools/art/dirt.py`
(echtes Schmutz-Foto darübergelegt). Fehlt eine Stufe, nimmt das Spiel die
nächstsaubere.

### Hauptfigur (junger Mann, Arbeitskleidung, rote Kappe, Gummihandschuhe)
| Datei | Pose |
|---|---|
| `player_idle.png` | standing relaxed, holding a toilet brush |
| `player_walk1.png`, `player_walk2.png` | walking, left leg forward / right leg forward |
| `player_clean.png` | scrubbing forward with a brush, bent slightly |
| `player_puke.png` | bent over, vomiting (nicht eklig zeigen, nur die Pose) |
| `player_slip.png` | slipping on a wet floor, falling backwards |
| `player_smoke.png` | standing, smoking a cigarette, relieved |
| `player_m1_….png` | dieselben 7 Posen, mit OP-Maske (surgical mask) |

### Mitarbeiter (Mann mit gelbem Bauhelm und Warnweste)
`worker_idle`, `worker_walk1`, `worker_walk2`, `worker_clean`,
`worker_puke`, `worker_slip`, `worker_smoke`. Optional `worker_m1_…` mit
OP-Maske. Für bessere Masken (`_m2_`, `_m3_` …) ohne eigenes Bild nimmt das
Spiel das Bild der nächstniedrigeren Maske.

### Festbesucher (6 verschiedene Personen, Freizeitkleidung)
| Datei | Pose |
|---|---|
| `guest_1.png` … `guest_10.png` | standing, normal festival outfit (Tracht, T-Shirt, Lederhose …). Das Spiel zählt einfach hoch, bis eine Nummer fehlt. |
| `guest_1_wait.png` … (optional) | the same person, legs crossed, urgently needing a toilet |

### Sonstiges
| Datei | Inhalt |
|---|---|
| `puddle.png` (optional) | small puddle on grass, transparent. Ohne Bild zeichnet das Spiel eine flache, nasse Lache. |

### Icons (quadratisch, 512×512, transparent, Produktfoto)
`icon_brush`, `icon_scrubber`, `icon_pressure_washer`, `icon_vacuum_truck`,
`icon_op_mask`, `icon_respirator`, `icon_gas_mask`, `icon_space_helmet`,
`icon_soap`, `icon_sneakers`, `icon_boots`, `icon_cigs` (Kippenschachtel),
`icon_cig` (eine Kippe), `icon_jar` (Trinkgeldglas), `icon_beer`,
`icon_tree` (Duftbaum), `icon_worker`, `icon_pee`, `icon_poop`,
`icon_stench`, `icon_coin`, `icon_trophy`, `icon_lock`

Prompt-Beispiel:
> product photo of a yellow rubber boot, studio lighting, isolated on
> transparent background, no text

### Ich-Perspektive (seit der 3D-Umstellung)
Foto aus den eigenen Augen, Arm kommt von rechts unten ins Bild, blaue
Gummihandschuhe. Freistellen mit `tools/art/pov.py`.

| ID | Inhalt | Stand |
|---|---|---|
| `pov_legs` | eigene Beine von oben: Jeans, braune Arbeitsschuhe | da |
| `pov_legs_boots` | dasselbe mit gelben Gummistiefeln | fehlt (KI machte 3 Stiefel) |
| `pov_brush` | Hand hält Klobürste | da |
| `pov_scrubber` | Hand hält Schrubber/Wurzelbürste | da (mittel) |
| `pov_pressure_washer` | Hand hält Hochdruckreiniger-Pistole mit Lanze | da |
| `pov_vacuum_truck` | Hand hält dicken Saugschlauch | fehlt (KI-Ergebnis zu schwach), bis dahin Hochdruckreiniger |
| `pov_cig` | Hand hält brennende Zigarette (Arm von links unten) | da |

Die 3D-Welt selbst (Himmel, Boden, Möbel, Gras) braucht keine KI-Bilder: das
sind CC0-Dateien von Poly Haven in `assets/3d/`.

## Umfang und Kosten
Phase 1 hat etwa **75 Bilder**. Sie wurden kostenlos auf dem eigenen Rechner
erzeugt (CPU, etwa 50 s pro Bild), siehe `tools/art/LIESMICH.md`.

## Schrift
Die eingebaute Godot-Schrift ist sachlich genug. Wer will, kann eine
OFL-Schrift wie **Inter** oder **Barlow** nach `assets/fonts/` legen und sie in
`UiTheme.main_font()` laden.

## Sounds und Musik (noch synthetisch)
Für den realistischen Look wären echte Aufnahmen besser.

Effekte (`scripts/audio/sfx_library.gd`):

| ID | Wofür |
|---|---|
| click, hover | Knöpfe |
| scrub | Schrubben |
| coin, cash | Geld bekommen, kaufen |
| puke, gag | Kotzen, Würgen |
| slip | Ausrutschen |
| lighter | Feuerzeug |
| pee, fart | Pissen, Kacken |
| door | Plastiktür |
| level_up | Mitarbeiter steigt auf |
| goal, achievement | Ziel, Erfolg |
| deny | Zu wenig Geld |
| pop, sparkle | Dixi sauber |
| tick | Fortschritt |
| welcome | Willkommen zurück |
| whoosh | Fenster und Szenenwechsel |

Dazu wären gut:
- Hintergrund-Geräusche vom Fest: Stimmen, Blasmusik aus dem Zelt
- Fliegen-Summen

Musik (`scripts/audio/music_synth.gd`): eine echte Blasmusik-Aufnahme
(lizenzfrei) statt des erzeugten Walzers.
