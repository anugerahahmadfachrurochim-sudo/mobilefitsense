"""Downscale the Flaticon animated GIFs for mobile use.

Keeps the animation but reduces each frame to 128 px and halves the frame
count, which cuts the bundle from tens of megabytes to a few.

Run from mobile/:  python tool/optimize_gif_icons.py
"""

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
GIF_DIR = ROOT / "assets" / "icons" / "gif"
SIZE = 128


def _frame(image: Image.Image) -> Image.Image:
    alpha = image.getchannel("A")
    palette = image.convert("RGB").convert(
        "P", palette=Image.ADAPTIVE, colors=255
    )
    transparent = alpha.point(lambda value: 255 if value <= 128 else 0)
    palette.paste(255, transparent)
    palette.info["transparency"] = 255
    return palette


def optimize(path: Path) -> tuple[int, int]:
    source = Image.open(path)
    before = path.stat().st_size
    frames = []
    durations = []
    for index in range(source.n_frames):
        source.seek(index)
        durations.append(source.info.get("duration", 90))
        frames.append(
            _frame(
                source.convert("RGBA").resize((SIZE, SIZE), Image.LANCZOS)
            )
        )
    kept = frames[::2]
    kept_durations = durations[::2]
    duration = max(60, sum(kept_durations) // max(1, len(kept_durations)))
    kept[0].save(
        path,
        save_all=True,
        append_images=kept[1:],
        duration=duration,
        loop=0,
        transparency=255,
        disposal=2,
        optimize=True,
    )
    return before, path.stat().st_size


def main() -> None:
    before_total = after_total = 0
    for path in sorted(GIF_DIR.glob("*.gif")):
        before, after = optimize(path)
        before_total += before
        after_total += after
        print(f"{path.name:22} {before / 1024:8.1f} KB -> {after / 1024:8.1f} KB")
    print(
        f"total {before_total / 1024 / 1024:.1f} MB -> "
        f"{after_total / 1024 / 1024:.1f} MB"
    )


if __name__ == "__main__":
    main()
