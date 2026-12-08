"""Macht aus dem sauberen Dixi-Foto die Schmutzstufen 1-3 (gleiche Form, nur dreckiger).
Legt dazu ein echtes Schmutz-Foto (Textur) stufenweise über das Dixi, unten stärker als oben.
Aufruf: python dirt.py sauber.png schmutz.png [schmutz2.png]  ->  out/dixig_1.png ... out/dixig_3.png"""
import os, sys
import numpy as np
from PIL import Image

S = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(S, "out")

# Stufe: (Stärke, wie weit der Dreck nach oben reicht, Abdunkeln, Grünstich)
STAGES = {1: (0.55, 0.45, 0.00, 0.00), 2: (0.85, 0.8, 0.06, 0.03), 3: (1.0, 1.4, 0.12, 0.07)}


def texture(path, w, h):
    """Schmutz-Foto auf Dixi-Größe kacheln; liefert Farbe und Dreck-Anteil je Pixel (0..1)."""
    grime = Image.open(path).convert("RGB")
    # Textur auf die Dixi-Größe ziehen (kacheln, damit nichts verzerrt wird)
    tile = grime.resize((w, round(grime.height * w / grime.width)), Image.LANCZOS)
    g = Image.new("RGB", (w, h))
    for y in range(0, h, tile.height):
        g.paste(tile if (y // tile.height) % 2 == 0 else tile.transpose(Image.FLIP_TOP_BOTTOM), (0, y))
    gr = np.asarray(g).astype(np.float32) / 255.0
    lum = gr.mean(axis=2)
    # Wie dreckig ist ein Pixel der Textur (helle Wand = 0, Schlamm = 1)
    return gr, np.clip((np.percentile(lum, 92) - lum) / 0.55, 0.0, 1.0)


def main():
    base = Image.open(sys.argv[1]).convert("RGBA")
    w, h = base.size
    gr, d = texture(sys.argv[2], w, h)
    extra = texture(sys.argv[3], w, h) if len(sys.argv) > 3 else None
    a = np.asarray(base).astype(np.float32) / 255.0
    rgb, alpha = a[..., :3], a[..., 3:]
    yy = np.linspace(0.0, 1.0, h)[:, None]
    for st, (strength, reach, dark, green) in STAGES.items():
        # unten mehr Dreck als oben
        grad = np.clip((yy - (1.0 - reach)) / max(reach, 1e-3), 0.0, 1.0) ** 0.8
        k = np.clip(d * strength * (0.25 + 0.75 * grad), 0.0, 0.95)[..., None]
        out = rgb * (1.0 - k) + gr * k
        if st >= 2 and extra is not None:
            # zweite Schicht: dunkle Schlieren von unten
            g2, d2 = extra
            k2 = np.clip(d2 * (0.5 if st == 2 else 1.0) * grad ** 1.5, 0.0, 0.9)[..., None]
            out = out * (1.0 - k2) + (g2 * 0.6) * k2
        out = out * (1.0 - dark)
        out[..., 1] += green * 0.5
        out[..., 2] -= green
        res = np.concatenate([np.clip(out, 0, 1), alpha], axis=2)
        img = Image.fromarray((res * 255).astype(np.uint8), "RGBA")
        img.save(os.path.join(OUT, f"dixig_{st}.png"))
        print("ok", st)


if __name__ == "__main__":
    main()
