"""Färbt kräftig rote Flächen (z. B. Kappe) in Blaugrau um, damit die Figur einheitlich aussieht.
Aufruf: python recolor.py name ...  (bearbeitet out/name.png)"""
import os, sys
import numpy as np
from PIL import Image
S = os.path.dirname(os.path.abspath(__file__))
for name in sys.argv[1:]:
    p = os.path.join(S, "out", name + ".png")
    im = Image.open(p).convert("RGBA")
    a = np.array(im)
    hsv = np.array(im.convert("RGB").convert("HSV")).astype(np.int32)
    h, s, v = hsv[..., 0], hsv[..., 1], hsv[..., 2]
    red = ((h < 9) | (h > 245)) & (s > 140) & (v > 60) & (a[..., 3] > 0)
    hsv[..., 0] = np.where(red, 152, h)          # ~215 Grad
    hsv[..., 1] = np.where(red, (s * 0.42).astype(np.int32), s)
    rgb = Image.fromarray(hsv.astype(np.uint8), "HSV").convert("RGB")
    out = np.dstack([np.array(rgb), a[..., 3]])
    Image.fromarray(out.astype(np.uint8), "RGBA").save(p)
    print(name, int(red.sum()), "Pixel umgefärbt")
