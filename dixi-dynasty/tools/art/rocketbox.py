"""Microsoft-Rocketbox-Figuren (MIT) ins Spiel holen.

Quelle: https://github.com/microsoft/Microsoft-Rocketbox (MIT-Lizenz,
Copyright (c) 2020 Microsoft). 115 echte, geriggte Menschen + 417 Animationen.

Aufruf:
    git clone --depth 1 https://github.com/microsoft/Microsoft-Rocketbox RB
    python tools/art/rocketbox.py RB
    python tools/art/rocketbox.py RB Chef_Female_01   (nur einzelne Figuren)

Kopiert die ausgewählten Figuren (FBX) nach assets/people/<Name>/ und wandelt
die riesigen TGA-Texturen (2048², 90 MB pro Figur) in kleine JPG/PNG um:
  <mat>_color.jpg   Farbe (1024)
  <mat>_normal.jpg  Normalen (1024)
  <mat>_rough.jpg   Rauheit aus der Glanz-Map (512, invertiert)
  <mat>_opacity.png Haare/Wimpern mit Alpha (1024)
Die Animationen werden als FBX nach assets/_rb_anims/ kopiert; das Godot-Skript
tools/rocketbox_anims.gd macht daraus kleine .res-Dateien (assets/people/anims/).
"""
import shutil
import sys
from pathlib import Path

from PIL import Image, ImageOps

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "assets" / "people"
ANIM_TMP = ROOT / "assets" / "_rb_anims"

GUESTS_F = [1, 2, 3, 4, 5, 7, 8, 9, 11, 12, 13, 14, 15, 17]
GUESTS_M = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 14, 16, 17, 18, 20]
AVATARS = (
    [("Adults", "Female_Adult_%02d" % i) for i in GUESTS_F]
    + [("Adults", "Female_Party_01"), ("Adults", "Female_Party_02")]
    + [("Adults", "Male_Adult_%02d" % i) for i in GUESTS_M]
    + [("Professions", n) for n in ["Construction_Male_01", "Construction_Male_07", "Construction_Male_08", "Construction_Female_01"]]
    # Kirmes-Buden, Bauernhof, Badesee
    + [("Professions", n) for n in ["Chef_Female_01", "Gardener_Male_01", "Wood_Male_01", "Security_Male_01", "Sports_Female_01"]]
)

# (Ordner, Datei ohne .max.fbx) – static = auf der Stelle, xy = mit Wegbewegung (wird entfernt)
ANIMS = [
    ("static", "m_idle_neutral_01"), ("static", "m_idle_neutral_02"), ("static", "m_idle_look_around_01"),
    ("static", "m_idle_waiting_01"), ("static", "m_idle_waiting_02"), ("static", "m_idle_drunk_01"),
    ("static", "m_drink_drinking"), ("static", "m_gestic_talk_neutral_01"), ("static", "m_gestic_listen_neutral_01"),
    ("static", "m_gestic_laugh_low"), ("static", "m_sit_table_idle_neutral_01"), ("static", "m_sit_table_idle_relaxed_01"),
    ("static", "m_crouch_idle"), ("static", "m_work_mid"), ("static", "m_knock_door"), ("static", "m_idle_cough_01"),
    ("static", "m_cheer_01"), ("static", "m_idle_angry_01"), ("static", "m_idle_nervous_01"),
    ("static", "f_idle_neutral_01"), ("static", "f_idle_neutral_02"), ("static", "f_idle_look_around_01"),
    ("static", "f_idle_waiting_01"), ("static", "f_idle_drunk_01"), ("static", "f_drink_drinking"),
    ("static", "f_gestic_talk_neutral_01"), ("static", "f_gestic_listen_neutral_01"), ("static", "f_gestic_laugh_low"),
    ("static", "f_sit_table_idle_neutral_01"), ("static", "f_sit_table_idle_relaxed_01"), ("static", "f_crouch_idle"),
    ("static", "f_work_mid"), ("static", "f_knock_door"), ("static", "f_idle_cough_01"), ("static", "f_cheer_01"),
    ("static", "f_idle_nervous_01"),
    ("xy", "m_walk_neutral_01"), ("xy", "m_walk_slow_01"), ("xy", "m_walk_drunk"), ("xy", "m_walk_fast_01"),
    ("xy", "f_walk_neutral_01"), ("xy", "f_walk_slow_01"), ("xy", "f_walk_drunk"), ("xy", "f_walk_fast_01"),
]


def convert(src: Path, dst: Path, size: int, mode: str) -> None:
    im = Image.open(src)
    if mode == "rough":
        g = ImageOps.invert(im.convert("L"))
        g = g.point(lambda v: int(90 + v * 0.62))  # Haut/Stoff nie spiegelglatt
        g.resize((size, size), Image.LANCZOS).save(dst, quality=88)
    elif mode == "alpha":
        im.convert("RGBA").resize((size, size), Image.LANCZOS).save(dst, optimize=True)
    else:
        im.convert("RGB").resize((size, size), Image.LANCZOS).save(dst, quality=90)


def main() -> None:
    rb = Path(sys.argv[1]) / "Assets"
    only = set(sys.argv[2:])  # optional: nur diese Figuren (dann keine Animationen)
    for group, name in AVATARS:
        if only and name not in only:
            continue
        src = rb / "Avatars" / group / name
        dst = OUT / name
        dst.mkdir(parents=True, exist_ok=True)
        shutil.copy(src / "Export" / f"{name}.fbx", dst / f"{name}.fbx")
        for tga in sorted((src / "Textures").glob("*.tga")):
            stem = tga.stem  # z. B. m002_body_color
            if stem.endswith("_color") and "opacity" in stem:
                convert(tga, dst / (stem.replace("_color", "") + ".png"), 1024, "alpha")
            elif stem.endswith("_color"):
                convert(tga, dst / f"{stem}.jpg", 1024, "rgb")
            elif stem.endswith("_normal"):
                convert(tga, dst / f"{stem}.jpg", 1024, "rgb")
            elif stem.endswith("_specular"):
                convert(tga, dst / (stem.replace("_specular", "_rough") + ".jpg"), 512, "rough")
        print(name, sorted(p.name for p in dst.iterdir()))
    if only:
        return
    ANIM_TMP.mkdir(parents=True, exist_ok=True)
    for folder, name in ANIMS:
        src = rb / "Animations" / f"all_animations_max_motextr_{folder}" / f"{name}.max.fbx"
        if src.exists():
            shutil.copy(src, ANIM_TMP / f"{name}.fbx")
        else:
            print("fehlt:", src)


if __name__ == "__main__":
    main()
