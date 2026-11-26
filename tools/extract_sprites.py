import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ASSETS_DIR = Path(__file__).resolve().parents[1] / "assets"
WHITE_MIN = 245
MIN_AREA = 250
MIN_SIDE = 12
PADDING = 4
STRUCTURE = np.ones((3, 3), dtype=bool)


def find_background(rgba: np.ndarray) -> np.ndarray:
    rgb = rgba[:, :, :3].astype(np.int16)
    white = (rgb >= WHITE_MIN).all(axis=2)
    labels, count = ndimage.label(white, structure=STRUCTURE)
    if count == 0:
        return np.zeros(white.shape, dtype=bool)
    border_labels = set(labels[0, :]) | set(labels[-1, :])
    border_labels |= set(labels[:, 0]) | set(labels[:, -1])
    border_labels.discard(0)
    if not border_labels:
        return np.zeros(white.shape, dtype=bool)
    return np.isin(labels, sorted(border_labels))


def soften_fringe(rgba: np.ndarray, background: np.ndarray) -> np.ndarray:
    rgb = rgba[:, :, :3].astype(np.int16)
    near_background = ndimage.binary_dilation(background, structure=STRUCTURE)
    fringe = near_background & (rgba[:, :, 3] > 0) & (rgb.min(axis=2) >= 235)
    if fringe.any():
        strength = np.clip((255 - rgb.min(axis=2)) / 20.0, 0.0, 1.0)
        rgba[fringe, 3] = np.rint(rgba[fringe, 3] * strength[fringe]).astype(np.uint8)
    return rgba


def extract_sheet(source: Path) -> list[tuple[Path, int, int]]:
    image = Image.open(source).convert("RGBA")
    rgba = np.array(image)
    background = find_background(rgba)
    rgba[:, :, 3] = np.where(background, 0, rgba[:, :, 3])
    rgba = soften_fringe(rgba, background)

    foreground = rgba[:, :, 3] > 0
    labels, count = ndimage.label(foreground, structure=STRUCTURE)
    slices = ndimage.find_objects(labels)
    height, width = foreground.shape
    results: list[tuple[Path, int, int]] = []
    prefix = source.parent.name

    components = []
    for index, region in enumerate(slices, start=1):
        if region is None:
            continue
        mask = labels[region] == index
        area = int(mask.sum())
        ys, xs = np.where(mask)
        ys = ys + region[0].start
        xs = xs + region[1].start
        if area < MIN_AREA or ys.max() - ys.min() + 1 < MIN_SIDE or xs.max() - xs.min() + 1 < MIN_SIDE:
            continue
        components.append({"index": index, "ys": ys, "xs": xs})

    if source.parent.name in ("garden", "kitchen") and len(components) == 5:
        left_third = width / 3.0
        right_third = width * 2.0 / 3.0
        middle_x = width / 2.0
        middle_y = height / 2.0

        def position_slot(component: dict) -> int:
            center_x = float(component["xs"].mean())
            center_y = float(component["ys"].mean())
            if center_y < middle_y:
                if center_x < left_third:
                    return 0
                if center_x < right_third:
                    return 1
                return 2
            return 3 if center_x < middle_x else 4

        components.sort(key=position_slot)

    for component in components:
        ys = component["ys"]
        xs = component["xs"]
        y0 = max(0, int(ys.min()) - PADDING)
        y1 = min(height, int(ys.max()) + 1 + PADDING)
        x0 = max(0, int(xs.min()) - PADDING)
        x1 = min(width, int(xs.max()) + 1 + PADDING)

        crop = rgba[y0:y1, x0:x1].copy()
        crop_mask = labels[y0:y1, x0:x1] == component["index"]
        crop[:, :, 3] = np.where(crop_mask, crop[:, :, 3], 0)
        if not np.any(crop[:, :, 3] > 0):
            continue

        destination = source.parent / f"{prefix}_{len(results) + 1:02d}.png"
        Image.fromarray(crop, mode="RGBA").save(destination)
        results.append((destination, crop.shape[1], crop.shape[0]))

    return results


def main(argv: list[str] | None = None) -> None:
    arguments = list(sys.argv[1:] if argv is None else argv)
    if arguments:
        sheets = []
        for argument in arguments:
            candidate = Path(argument)
            if not candidate.is_absolute():
                candidate = ASSETS_DIR.parent / candidate
            candidate = candidate.resolve()
            if candidate.suffix.lower() != ".webp" or not candidate.exists():
                raise SystemExit(f"Lámina no válida: {argument}")
            sheets.append(candidate)
    else:
        sheets = sorted(ASSETS_DIR.glob("**/*.webp"))
    if not sheets:
        print("No .webp sheets found under", ASSETS_DIR)
        return

    all_results: list[tuple[Path, int, int]] = []
    for sheet in sheets:
        results = extract_sheet(sheet)
        print(f"{sheet.name}: {len(results)} sprites extracted")
        all_results.extend(results)

    print("\nGenerated PNG files (name: width x height):")
    for path, width, height in all_results:
        print(f"  {path.relative_to(ASSETS_DIR.parent)}: {width}x{height}")
    print(f"\nTotal: {len(all_results)} PNG files")


if __name__ == "__main__":
    main()
