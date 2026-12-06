"""Genera el fondo de la selección de personajes a partir del fondo del menú
principal (Selecion.png) quitando el logo y rellenando el cielo, para que
ambas pantallas compartan exactamente el mismo escenario ilustrado.

Uso: python tools/make_selection_background.py
"""
import sys
import numpy as np
from PIL import Image, ImageFilter
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
src = sys.argv[1] if len(sys.argv) > 1 else ROOT / "assets" / "backgrounds" / "Selecion.png"
dst = sys.argv[2] if len(sys.argv) > 2 else ROOT / "assets" / "backgrounds" / "bg_character_selection.png"
im = np.array(Image.open(src).convert("RGB")).astype(np.float32)
H, W, _ = im.shape
L, R, B = 330, 1352, 470
def is_sky(p):
    r, g, b = p[..., 0], p[..., 1], p[..., 2]
    return (b > r + 25) & (b > 150) & (b >= g)
fill = im.copy()
prev_l = prev_r = None
for y in range(B + 40):
    row = im[y]
    left = row[max(0, L - 160):L]
    right = row[R:min(W, R + 160)]
    lm = is_sky(left); rm = is_sky(right)
    cl = left[lm].mean(0) if lm.sum() > 6 else prev_l
    cr = right[rm].mean(0) if rm.sum() > 6 else prev_r
    if cl is None: cl = cr
    if cr is None: cr = cl
    prev_l, prev_r = cl, cr
    t = np.linspace(0, 1, R - L)[:, None]
    fill[y, L:R] = cl * (1 - t) + cr * t
# Suavizado vertical del relleno para evitar bandas
fill_img = Image.fromarray(np.clip(fill, 0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(6))
fill = np.array(fill_img).astype(np.float32)
# Rayos de luz suaves desde el centro para conservar el ambiente del menú
yy, xx = np.mgrid[0:H, 0:W]
cx, cy = (L + R) / 2, -60
ang = np.arctan2(yy - cy, xx - cx)
rays = (np.sin(ang * 22) * 0.5 + 0.5) ** 6
fade = np.clip(1 - np.hypot(xx - cx, yy - cy) / 700, 0, 1)
fill += (rays * fade * 22)[..., None]
# Máscara redondeada con borde difuso
mask = Image.new("L", (W, H), 0)
from PIL import ImageDraw
ImageDraw.Draw(mask).rounded_rectangle([L + 22, -80, R - 22, B - 30], radius=150, fill=255)
d = ImageDraw.Draw(mask)
for (cx_, cy_, rx, ry) in [(372, 185, 40, 70), (1318, 160, 40, 70)]:
    d.ellipse([cx_ - rx, cy_ - ry, cx_ + rx, cy_ + ry], fill=255)
mask = np.array(mask.filter(ImageFilter.GaussianBlur(14))).astype(np.float32)[..., None] / 255
out = im * (1 - mask) + fill * mask
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(dst)
