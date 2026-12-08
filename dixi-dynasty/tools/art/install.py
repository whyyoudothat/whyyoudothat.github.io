"""Kopiert ausgewählte Bilder nach assets/sprites (mit sinnvoller Größe).
Aufruf: python install.py ziel=quelle ...   (quelle ohne .png, aus out/)"""
import os, sys
from PIL import Image
S = os.path.dirname(os.path.abspath(__file__))
DST = os.path.normpath(os.path.join(S, "..", "..", "assets", "sprites"))
for arg in sys.argv[1:]:
    dst, _, src = arg.partition("=")
    src = src or dst
    im = Image.open(os.path.join(S, "out", src + ".png"))
    if im.mode == "RGBA":
        bbox = im.getchannel("A").point(lambda a: 255 if a > 8 else 0).getbbox()
        if bbox:
            im = im.crop(bbox)
    if dst.startswith(("bg_", "menu_bg")):
        im = im.convert("RGB").resize((1920, round(1920 * im.height / im.width)), Image.LANCZOS)
    elif dst.startswith("icon_"):
        im.thumbnail((512, 512), Image.LANCZOS)
    else:
        if im.height > 640:
            im = im.resize((round(im.width * 640 / im.height), 640), Image.LANCZOS)
    if dst.endswith("__flip"):
        dst = dst[:-6]
        im = im.transpose(Image.FLIP_LEFT_RIGHT)
    if dst.startswith(("bg_", "menu_bg")):
        if os.path.exists(os.path.join(DST, dst + ".png")):
            os.remove(os.path.join(DST, dst + ".png"))
        im.save(os.path.join(DST, dst + ".jpg"), quality=90)
    else:
        im.save(os.path.join(DST, dst + ".png"), optimize=True)
    print("ok", dst, im.size)
