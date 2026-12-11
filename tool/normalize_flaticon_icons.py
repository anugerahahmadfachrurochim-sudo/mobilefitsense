"""Normalize Flaticon PNGs into one consistent FitSense color palette.

Icons stay multi-tone (colored), but every hue is mapped to the same FitSense
palette so the whole set looks like one family. Background is made
transparent, content is trimmed, and every icon gets a uniform square canvas.

Run from mobile/:  python tool/normalize_flaticon_icons.py
"""

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
ICON_ROOT = ROOT / "assets" / "icons" / "images"
CANVAS = 256
PADDING = 0.08
EXCLUDED_DIRS = {"google"}

# Shared palette: primary orange, light orange, peach, ink navy, white, muted.
PALETTE = [
    (255, 107, 44),
    (255, 154, 92),
    (255, 216, 194),
    (13, 25, 48),
    (255, 255, 255),
    (138, 148, 166),
]


def _mask(img: Image.Image) -> Image.Image:
    """Return an opacity mask that also treats opaque white as background."""
    alpha = img.getchannel("A")
    if alpha.getextrema() == (255, 255):
        gray = img.convert("L")
        return gray.point(lambda value: 255 - value)
    return alpha


def _nearest(pixel: tuple[int, int, int]) -> tuple[int, int, int]:
    return min(
        PALETTE,
        key=lambda color: (color[0] - pixel[0]) ** 2
        + (color[1] - pixel[1]) ** 2
        + (color[2] - pixel[2]) ** 2,
    )


def normalize(path: Path) -> None:
    img = Image.open(path).convert("RGBA")
    mask = _mask(img)
    bbox = mask.getbbox()
    if bbox is None:
        return
    mask = mask.crop(bbox)
    rgb = img.convert("RGB").crop(bbox)
    mapped = [_nearest(pixel) for pixel in rgb.getdata()]
    colored = Image.new("RGBA", rgb.size)
    colored.putdata(
        [(*color, alpha) for color, alpha in zip(mapped, mask.getdata())]
    )

    side = max(colored.size)
    square = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    square.alpha_composite(
        colored, ((side - colored.width) // 2, (side - colored.height) // 2)
    )
    inner = int(CANVAS * (1 - PADDING * 2))
    square = square.resize((inner, inner), Image.LANCZOS)
    canvas = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    offset = (CANVAS - inner) // 2
    canvas.alpha_composite(square, (offset, offset))
    canvas.save(path)


def main() -> None:
    changed = 0
    for path in sorted(ICON_ROOT.rglob("*.png")):
        if any(part in EXCLUDED_DIRS for part in path.relative_to(ICON_ROOT).parts):
            continue
        normalize(path)
        changed += 1
        print(path.relative_to(ROOT))
    print(f"{changed} icons normalized to the shared palette")


if __name__ == "__main__":
    main()
