"""Ich-Perspektive-Bilder (Hände mit Werkzeug, eigene Beine, Kippe) freistellen.

Aufruf (im venv mit rembg + scipy, siehe LIESMICH.md):
    python tools/art/pov.py RAW_ORDNER

Nimmt die ausgewählten Rohbilder aus RAW_ORDNER, stellt sie frei (rembg),
behält nur das größte zusammenhängende Teil (fliegende Zweithände, Klo im
Hintergrund usw. fallen weg), dreht sie bei Bedarf und speichert sie als
assets/sprites/pov_<id>.png. Die Bilder schließen am unteren/rechten Rand an,
weil das Spiel sie dort an den Bildschirmrand legt.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from rembg import new_session, remove
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "assets" / "sprites"
MAX_SIDE = 1280

# Ziel-ID -> Rohbild und Nachbearbeitung:
#   rot:     Drehung in Grad im Uhrzeigersinn
#   parts:   so viele größte zusammenhängende Teile behalten (0 = alles)
#   clear:   Bereiche (x0, y0, x1, y1 relativ zum Rohbild), die weg sollen
#   trim:    (unten, rechts) Anteil abschneiden, damit der Arm am Bildrand endet
#   green:   statt rembg den grünen Rasen wie einen Greenscreen entfernen (Beine)
PICKS = {
    "pov_legs": {"src": "pov_legs__1.png", "parts": 2, "green": True},
    "pov_brush": {"src": "pov_brush__1.png", "parts": 1, "clear": [(0.0, 0.68, 0.54, 1.0)]},
    "pov_scrubber": {"src": "pov_scrubber__1.png", "rot": 22, "parts": 1, "trim": (0.2, 0.0)},
    "pov_pressure_washer": {"src": "pov_washer__1.png", "rot": 24, "parts": 1},
    "pov_vacuum_truck": {"src": "pov_vacuum__1.png", "parts": 1, "clear": [(0.0, 0.0, 0.62, 1.0)]},
    "pov_cig": {"src": "pov_cig__0.png", "parts": 1, "clear": [(0.40, 0.16, 0.505, 0.37)]},
}


def largest_parts(alpha: np.ndarray, count: int) -> np.ndarray:
    labels, n = ndimage.label(alpha > 40)
    if n <= count:
        return alpha
    sizes = ndimage.sum(np.ones_like(alpha), labels, range(1, n + 1))
    keep = 1 + np.argsort(sizes)[::-1][:count]
    mask = ndimage.binary_dilation(np.isin(labels, keep), iterations=3)
    return np.where(mask, alpha, 0).astype(np.uint8)


def green_key(rgb: np.ndarray) -> np.ndarray:
    """Alpha: alles, was nicht nach Gras aussieht. Löcher füllen, Rand weich."""
    f = rgb.astype(np.float32)
    r, g, b = f[:, :, 0], f[:, :, 1], f[:, :, 2]
    grass = (g > r * 1.08) & (g > b * 1.0)
    keep = ndimage.binary_opening(~grass, iterations=3)
    keep = ndimage.binary_fill_holes(keep)
    soft = ndimage.gaussian_filter(keep.astype(np.float32), 1.5)
    return (np.clip(soft, 0.0, 1.0) * 255).astype(np.uint8)


def main() -> None:
    raw = Path(sys.argv[1])
    only = set(sys.argv[2:])
    session = new_session("isnet-general-use")
    for out_id, pick in PICKS.items():
        if only and out_id not in only:
            continue
        src = raw / pick["src"]
        if not src.exists():
            print("fehlt:", src)
            continue
        rgb = Image.open(src).convert("RGB")
        if pick.get("green"):
            a = np.array(rgb.convert("RGBA"))
            a[:, :, 3] = green_key(np.array(rgb))
        else:
            a = np.array(remove(rgb, session=session).convert("RGBA"))
        h, w = a.shape[:2]
        for x0, y0, x1, y1 in pick.get("clear", []):
            a[int(y0 * h):int(y1 * h), int(x0 * w):int(x1 * w), 3] = 0
        if pick.get("parts", 0) > 0:
            a[:, :, 3] = largest_parts(a[:, :, 3], pick["parts"])
        im = Image.fromarray(a)
        rot = pick.get("rot", 0)
        if rot:
            im = im.rotate(-rot, resample=Image.BICUBIC, expand=True)
        bbox = im.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox()
        if bbox:
            im = im.crop(bbox)
        tb, tr = pick.get("trim", (0.0, 0.0))
        if tb or tr:
            im = im.crop((0, 0, int(im.width * (1.0 - tr)), int(im.height * (1.0 - tb))))
        im.thumbnail((MAX_SIDE, MAX_SIDE), Image.LANCZOS)
        OUT.mkdir(parents=True, exist_ok=True)
        im.save(OUT / f"{out_id}.png", optimize=True)
        print(out_id, im.size)


if __name__ == "__main__":
    main()
