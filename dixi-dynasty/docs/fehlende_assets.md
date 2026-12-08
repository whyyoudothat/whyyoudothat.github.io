# Fehlende Assets

Der Ordner `assets/` ist leer. Darum wird **alles** im Spiel im Code gezeichnet
(einfache Formen mit dicken Umrissen) und alle Sounds werden im Code erzeugt.
Das Spiel ist so komplett spielbar. Diese Liste zeigt, was später durch echte
Grafiken und Sounds ersetzt werden kann.

Wenn ein Asset da ist, wird nur die jeweilige Zeichenfunktion ausgetauscht
(z. B. `_draw()` → `Sprite2D`). Spiel-Logik und Daten bleiben gleich.

## Grafik – Spielwelt (Draufsicht, leicht von schräg oben)

| Asset | Größe (ca.) | Wo im Code | Hinweise |
|---|---|---|---|
| Dixi, 4 Dreckstufen (sauber, benutzt, voll, Biohazard) | 150×210 px | `scripts/view/dixi_view.gd` | Tür offen und zu. Farbe am besten neutral, damit sie im Code eingefärbt werden kann |
| Dreck-Spritzer und Fliegen | 16–40 px | `dixi_view.gd` | Mehrere Varianten |
| Spielfigur | 64×110 px | `scripts/view/person_painter.gd` | Laufen, Putzen, Kotzen, Rutschen, Rauchen, im Dixi |
| Masken auf dem Kopf (OP-Maske, Baumarkt, Militär, Astronautenhelm) | 50×50 px | `person_painter.gd` | Als eigene Ebene über dem Kopf |
| Werkzeug in der Hand (Bürste, Schrubber, Hochdruckreiniger, Saugwagen) | 40×40 px | `person_painter.gd` | |
| Mitarbeiter | wie Spielfigur | `person_painter.gd` | Mit Helm, mehrere Farben |
| Festbesucher (5–8 Varianten) | wie Spielfigur | `scripts/view/guest_view.gd` | Pipi-Tanz beim Warten |
| Pipi-Pfütze | 60×40 px | `scripts/view/puddle_view.gd` | |
| Hintergrund Dorffest | 1920×1080 | `scripts/view/festival_background.gd` | Wiese, Zaun, Maibaum, Bäume, Wimpelkette, Bierzelt, Schild |
| Bierbank, Heuballen, Mülltonne | 100–300 px | `scripts/view/props.gd` | |
| Partikel: Schaum, Kotze, Rauch, Funkeln, Münze | 8–24 px | `scripts/view/fx.gd` | |

## Grafik – Oberfläche

| Asset | Wo im Code | Hinweise |
|---|---|---|
| Icons für Shop und Knöpfe (Werkzeuge, Masken, Seife, Turnschuhe, Gummistiefel, Kippen, Trinkgeldglas, Freibier, Duftbaum, Mitarbeiter, Kippe, Pipi, Kacka, Menü, Pokal) | `scripts/ui/item_icon.gd` | 128×128 px, mit Umriss |
| Münze (Geld-Anzeige) | `scripts/ui/hud.gd` | |
| Smiley der Gestank-Leiste (5 Stimmungen) | `scripts/ui/action_bar.gd` | |
| Panels und Knöpfe (9-Slice) | `scripts/ui/ui_theme.gd` | Im Moment sind es abgerundete `StyleBoxFlat` |
| Spiel-Icon / Steam-Kapselbilder | `icon.svg` | Im Moment ein Platzhalter-Dixi |
| Maskottchen im Hauptmenü | `scripts/ui/main_menu.gd` | |

## Schrift

Im Moment wird die eingebaute Godot-Schrift (fett gemacht) benutzt. Empfehlung:
eine runde, freundliche Schrift mit **OFL-Lizenz** (frei auch für Steam):

- **Fredoka** oder **Baloo 2** für Überschriften und Zahlen
- **Nunito** für Fließtext

Einbau: Datei nach `assets/fonts/` legen und in `UiTheme.main_font()` laden.

## Sounds (im Moment synthetisch erzeugt)

Alle in `scripts/audio/sfx_library.gd`:

| ID | Wofür |
|---|---|
| click, hover | Knöpfe |
| scrub | Putzen (läuft wiederholt) |
| coin, cash | Geld bekommen, etwas kaufen |
| puke, gag | Kotzen, Würgen bei viel Gestank |
| slip | Ausrutschen |
| lighter | Kippe anzünden |
| pee, fart | Pissen, Kacken |
| door | Dixi-Tür |
| level_up | Mitarbeiter steigt auf |
| goal, achievement | Ziel erreicht, Erfolg freigeschaltet |
| deny | Zu wenig Geld |
| pop, sparkle | Dixi sauber |
| tick | Fortschritt, Countdown |
| welcome | Willkommen-zurück-Fenster |
| whoosh | Fenster und Szenenwechsel |

Zusätzlich fehlen (wären schön):

- Hintergrund-Geräusche vom Fest: Stimmen, Blasmusik aus der Ferne, Vögel
- Fliegen-Summen nahe bei dreckigen Dixis

## Musik

`scripts/audio/music_synth.gd` erzeugt beim Start einen kleinen Walzer in F-Dur
(Blasmusik-Stil). Gewünscht wäre eine echte, lizenzfreie Loop-Musik pro Ort:

- Dorffest: Blasmusik oder Polka
- Baustelle: Radio-Rock
- Stadtfest: Schlager
- Festival: Elektro
- Biogas: Ambient
- Ende: Yacht-Jazz
