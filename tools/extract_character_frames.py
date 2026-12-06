"""Corta las hojas de poses chibi en tiras de frames uniformes para Godot.

Cada hoja (1376x768, fondo transparente) tiene 11 poses en dos filas:
  fila 1: 0 quieto, 1-2 caminar, 3-4 correr
  fila 2: 5 agacharse, 6 en el aire, 7 aterrizar, 8 saludar, 9 sorpresa, 10 festejar

La salida es una tira horizontal con celdas del mismo tamaño, pies alineados
abajo y el cuerpo centrado por su centro de masa (así no "tiembla" al animar).

Uso: python tools/extract_character_frames.py
"""

from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

CHARACTERS_DIR = Path(__file__).resolve().parents[1] / "assets" / "characters"
SHEETS = {
    "chef_chibi_sin_fondo.png": "chef_frames.png",
    "explorador_chibi_sin_fondo.png": "explorador_frames.png",
}
POSE_COUNT = 11
ALPHA_MIN = 16
PADDING = 6
# Factor de reducción: las poses miden ~340 px y se muestran a ~170 px.
SCALE = 0.6


def find_poses(alpha: np.ndarray) -> list[tuple[slice, slice, np.ndarray]]:
    labels, count = ndimage.label(alpha > ALPHA_MIN, structure=np.ones((3, 3), dtype=bool))
    sizes = ndimage.sum(np.ones_like(alpha), labels, range(1, count + 1))
    keep = [int(i) + 1 for i in np.argsort(-sizes)[:POSE_COUNT]]
    if len(keep) != POSE_COUNT:
        raise SystemExit(f"Se esperaban {POSE_COUNT} poses y se encontraron {len(keep)}")
    # Fragmentos sueltos (si los hubiera) se unen a la pose más cercana.
    centers = {i: ndimage.center_of_mass(labels == i) for i in keep}
    for index in range(1, count + 1):
        if index in keep:
            continue
        cy, cx = ndimage.center_of_mass(labels == index)
        nearest = min(keep, key=lambda k: (centers[k][0] - cy) ** 2 + (centers[k][1] - cx) ** 2)
        labels[labels == index] = nearest

    height = alpha.shape[0]
    poses = []
    for index in keep:
        mask = labels == index
        ys, xs = np.where(mask)
        poses.append((ys.mean(), xs.mean(), index, mask))
    # Orden de lectura: fila superior y luego inferior, de izquierda a derecha.
    poses.sort(key=lambda p: (p[0] > height / 2.0, p[1]))
    result = []
    for _, _, index, mask in poses:
        region = ndimage.find_objects(mask.astype(np.int32))[0]
        result.append((region[0], region[1], mask[region]))
    return result


def build_strip(source: Path, target: Path) -> None:
    rgba = np.array(Image.open(source).convert("RGBA"))
    poses = find_poses(rgba[:, :, 3])

    crops = []
    for ys, xs, mask in poses:
        crop = rgba[ys, xs].copy()
        crop[~mask, 3] = 0
        weights = crop[:, :, 3].astype(np.float64)
        center_x = float((weights.sum(axis=0) * np.arange(crop.shape[1])).sum() / weights.sum())
        crops.append((crop, center_x))

    half_width = max(max(cx, c.shape[1] - cx) for c, cx in crops)
    cell_w = int(np.ceil(half_width * 2)) + PADDING * 2
    cell_h = max(c.shape[0] for c, _ in crops) + PADDING * 2

    strip = Image.new("RGBA", (cell_w * len(crops), cell_h), (0, 0, 0, 0))
    for index, (crop, center_x) in enumerate(crops):
        left = index * cell_w + int(round(cell_w / 2.0 - center_x))
        top = cell_h - PADDING - crop.shape[0]
        strip.alpha_composite(Image.fromarray(crop), (left, top))

    out_w = int(round(cell_w * SCALE))
    out_h = int(round(cell_h * SCALE))
    strip = strip.resize((out_w * len(crops), out_h), Image.LANCZOS)
    strip.save(target, optimize=True)
    print(f"{target.name}: {len(crops)} frames de {out_w}x{out_h}")


def main() -> None:
    for source_name, target_name in SHEETS.items():
        build_strip(CHARACTERS_DIR / source_name, CHARACTERS_DIR / target_name)


if __name__ == "__main__":
    main()
