# Herkunft der Klänge

## Selbst erzeugt (gehören dem Spiel)

Alle `.wav`-Dateien hier hat das Spiel selbst berechnet (`tools/make_foley.gd`,
Klang-Synthese ohne fremde Aufnahmen): `step_*`, `door_*`, `hit_*`, `loop_swish`,
`loop_creak`, `loop_washer_*`, `loop_vacuum`, `loop_wind`, `loop_leaves`,
`loop_walla`, `loop_skid` und so weiter.

## Echte Aufnahmen (CC BY 4.0, Namensnennung nötig)

Alle `.ogg`-Dateien hier (`fs_*`, `loop_wind_trees*`, `loop_forest`, `loop_night`,
`loop_crowd`, `loop_town`, `loop_lake`, `loop_lapping`, `loop_farm`,
`loop_construction`, `loop_engine_*`, `loop_creek`, `loop_flag`, `flush_real`,
`car_*`, `drop_*`, `laugh_*`, `cloth_*`, `bush_*`, `pig_*`, `sheep_*`, `horse_0`,
`chicken_0`, `duck_0`) stammen aus dem **Oculus Audio Pack 1**:

> "Oculus Audio Pack 01" by Oculus VR, LLC
> (https://developers.meta.com/vr/downloads/package/oculus-audio-pack-1/),
> licensed under CC BY 4.0. Files renamed to the UCS naming convention; OGG
> previews transcoded from the original WAVs.

Bezogen über https://github.com/facebookincubator/Meta-open-sound
(`corpora/oculus-audio-pack`). Lizenztext: `LICENSE_CC_BY_4.0.txt`.

**Änderungen durch uns:** umbenannt, auf Mono gemischt (bis auf `loop_forest`,
`loop_night`, `loop_town`), Lautstärke angeglichen, neu als OGG Vorbis kodiert,
bei `loop_forest`, `loop_night`, `loop_construction` und `loop_engine_*` die
Schleifen-Naht überblendet. `car_start` und `car_stop` sind aus der Aufnahme
„car start/stop“ herausgeschnitten (Anfang und Ende, mit Ein-/Ausblendung).

Dieser Hinweis muss in den Credits des fertigen Spiels stehen (Steam-Version:
Credits-Bildschirm und diese Datei im Spielordner).
