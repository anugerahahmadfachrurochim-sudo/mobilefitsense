"""Generate FitSense flat PNG assets.

Every asset is drawn from one palette so the navigation icons share exactly
the same color, and health/equipment visuals are real images instead of font
icons.

Run from mobile/:  python tool/generate_flat_assets.py
"""

from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "icons" / "images"

ORANGE = (255, 107, 44, 255)
PEACH = (255, 216, 194, 255)
INK = (13, 25, 48, 255)
WHITE = (255, 255, 255, 255)
CLEAR = (0, 0, 0, 0)

SCALE = 4


def new(size: int) -> Image.Image:
    return Image.new("RGBA", (size * SCALE, size * SCALE), CLEAR)


def k(*values: float) -> list[float]:
    return [value * SCALE for value in values]


def finish(img: Image.Image, size: int, relative: str) -> Path:
    img = img.resize((size, size), Image.LANCZOS)
    path = OUT / relative
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path)
    return path


PHOTO_OUT = ROOT / "assets" / "images"


def finish_image(img: Image.Image, size: int, relative: str) -> Path:
    """Deprecated flat placeholder writer.

    The people/food assets are real licensed photography now. Never overwrite
    them with an illustration, even if an old helper below is called by hand.
    """
    path = PHOTO_OUT / relative
    if path.exists():
        print(f"skip existing photo asset: {relative}")
        return path
    img = img.resize((size, size), Image.LANCZOS)
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path)
    return path


# --- Navigation (single tint color, applied by the app) -------------------


def nav_home() -> Path:
    size = 96
    img = new(size)
    d = ImageDraw.Draw(img)
    d.polygon(k(48, 12, 86, 44, 76, 44, 48, 24, 20, 44, 10, 44), fill=WHITE)
    d.rounded_rectangle(k(20, 40, 76, 86), radius=8 * SCALE, fill=WHITE)
    d.rounded_rectangle(k(40, 60, 56, 86), radius=5 * SCALE, fill=CLEAR)
    return finish(img, size, "nav/home.png")


def nav_workout() -> Path:
    size = 96
    img = new(size)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(k(30, 42, 66, 54), radius=5 * SCALE, fill=WHITE)
    d.rounded_rectangle(k(18, 34, 30, 62), radius=5 * SCALE, fill=WHITE)
    d.rounded_rectangle(k(66, 34, 78, 62), radius=5 * SCALE, fill=WHITE)
    d.rounded_rectangle(k(8, 28, 18, 68), radius=4 * SCALE, fill=WHITE)
    d.rounded_rectangle(k(78, 28, 88, 68), radius=4 * SCALE, fill=WHITE)
    return finish(img, size, "nav/workout.png")


def nav_activity() -> Path:
    size = 96
    img = new(size)
    d = ImageDraw.Draw(img)
    points = k(10, 54, 28, 54, 36, 32, 48, 70, 58, 44, 66, 54, 86, 54)
    d.line(points, fill=WHITE, width=7 * SCALE, joint="curve")
    return finish(img, size, "nav/activity.png")


def nav_progress() -> Path:
    size = 96
    img = new(size)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(k(12, 80, 84, 86), radius=3 * SCALE, fill=WHITE)
    d.rounded_rectangle(k(18, 52, 32, 80), radius=4 * SCALE, fill=WHITE)
    d.rounded_rectangle(k(41, 34, 55, 80), radius=4 * SCALE, fill=WHITE)
    d.rounded_rectangle(k(64, 18, 78, 80), radius=4 * SCALE, fill=WHITE)
    return finish(img, size, "nav/progress.png")


def nav_profile() -> Path:
    size = 96
    img = new(size)
    d = ImageDraw.Draw(img)
    d.ellipse(k(32, 14, 64, 46), fill=WHITE)
    d.pieslice(k(16, 50, 80, 114), 180, 360, fill=WHITE)
    return finish(img, size, "nav/profile.png")


# --- Health visuals -------------------------------------------------------


def health_heart() -> Path:
    size = 256
    img = new(size)
    d = ImageDraw.Draw(img)
    d.ellipse(k(38, 58, 138, 158), fill=ORANGE)
    d.ellipse(k(118, 58, 218, 158), fill=ORANGE)
    d.polygon(k(44, 120, 212, 120, 128, 222), fill=ORANGE)
    d.line(
        k(78, 128, 104, 128, 114, 106, 128, 152, 138, 120, 148, 128, 178, 128),
        fill=WHITE,
        width=8 * SCALE,
        joint="curve",
    )
    return finish(img, size, "health/heart.png")


def health_blood_pressure() -> Path:
    size = 256
    img = new(size)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(k(24, 158, 232, 228), radius=24 * SCALE, fill=PEACH)
    d.rounded_rectangle(k(44, 172, 212, 192), radius=10 * SCALE, fill=ORANGE)
    d.line(k(128, 150, 128, 176), fill=INK, width=10 * SCALE)
    d.ellipse(k(62, 20, 194, 152), fill=ORANGE)
    d.ellipse(k(82, 40, 174, 132), fill=WHITE)
    d.line(k(128, 86, 160, 54), fill=INK, width=8 * SCALE)
    d.ellipse(k(120, 78, 136, 94), fill=INK)
    for angle in range(0, 360, 45):
        pass
    return finish(img, size, "health/blood_pressure.png")


def health_glucose() -> Path:
    size = 256
    img = new(size)
    d = ImageDraw.Draw(img)
    d.ellipse(k(66, 128, 190, 232), fill=ORANGE)
    d.polygon(k(78, 148, 178, 148, 128, 28), fill=ORANGE)
    d.ellipse(k(92, 158, 120, 186), fill=WHITE)
    return finish(img, size, "health/glucose.png")


def health_oxygen() -> Path:
    size = 256
    img = new(size)
    d = ImageDraw.Draw(img)
    d.ellipse(k(30, 80, 122, 226), fill=ORANGE)
    d.ellipse(k(134, 80, 226, 226), fill=ORANGE)
    d.rounded_rectangle(k(116, 20, 140, 100), radius=12 * SCALE, fill=INK)
    d.line(k(128, 92, 92, 128), fill=INK, width=10 * SCALE)
    d.line(k(128, 92, 164, 128), fill=INK, width=10 * SCALE)
    return finish(img, size, "health/oxygen.png")


def health_temperature() -> Path:
    size = 256
    img = new(size)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(
        k(110, 24, 146, 180),
        radius=18 * SCALE,
        fill=WHITE,
        outline=ORANGE,
        width=10 * SCALE,
    )
    d.rounded_rectangle(k(120, 92, 136, 196), radius=8 * SCALE, fill=ORANGE)
    d.ellipse(k(90, 164, 166, 240), fill=ORANGE)
    for y in (56, 84, 112, 140):
        d.line(k(152, y, 168, y), fill=INK, width=5 * SCALE)
    return finish(img, size, "health/temperature.png")


def health_bmi() -> Path:
    size = 256
    img = new(size)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(k(22, 44, 234, 214), radius=36 * SCALE, fill=ORANGE)
    d.rounded_rectangle(k(68, 78, 188, 142), radius=16 * SCALE, fill=WHITE)
    d.arc(k(84, 84, 172, 152), 180, 360, fill=INK, width=6 * SCALE)
    d.line(k(128, 132, 154, 102), fill=INK, width=6 * SCALE)
    d.ellipse(k(120, 124, 136, 140), fill=INK)
    d.rounded_rectangle(k(68, 166, 188, 186), radius=10 * SCALE, fill=PEACH)
    return finish(img, size, "health/bmi.png")


def health_symptoms() -> Path:
    size = 256
    img = new(size)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(k(44, 36, 212, 224), radius=28 * SCALE, fill=PEACH)
    d.rounded_rectangle(k(96, 20, 160, 56), radius=14 * SCALE, fill=INK)
    for y in (90, 126, 162):
        d.rounded_rectangle(k(74, y, 174, y + 12), radius=6 * SCALE, fill=INK)
    d.ellipse(k(148, 174, 208, 234), fill=ORANGE)
    d.line(k(162, 204, 176, 218, 196, 190), fill=WHITE, width=7 * SCALE, joint="curve")
    return finish(img, size, "health/symptoms.png")


def health_organ() -> Path:
    size = 256
    img = new(size)
    d = ImageDraw.Draw(img)
    d.ellipse(k(100, 14, 156, 70), fill=INK)
    d.rounded_rectangle(k(84, 78, 172, 228), radius=44 * SCALE, fill=PEACH)
    d.ellipse(k(104, 108, 148, 152), fill=ORANGE)
    d.ellipse(k(146, 102, 180, 138), fill=ORANGE)
    d.ellipse(k(146, 140, 180, 176), fill=ORANGE)
    return finish(img, size, "health/organ.png")


def health_lab() -> Path:
    size = 256
    img = new(size)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(k(92, 28, 164, 208), radius=36 * SCALE, fill=PEACH)
    d.rounded_rectangle(k(100, 120, 156, 196), radius=28 * SCALE, fill=ORANGE)
    d.rounded_rectangle(k(82, 16, 174, 44), radius=14 * SCALE, fill=INK)
    d.ellipse(k(112, 148, 128, 164), fill=WHITE)
    d.ellipse(k(134, 170, 146, 182), fill=WHITE)
    return finish(img, size, "health/lab.png")


def health_wearable() -> Path:
    size = 256
    img = new(size)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(k(96, 6, 160, 82), radius=18 * SCALE, fill=INK)
    d.rounded_rectangle(k(96, 174, 160, 250), radius=18 * SCALE, fill=INK)
    d.rounded_rectangle(k(64, 56, 192, 200), radius=40 * SCALE, fill=ORANGE)
    d.rounded_rectangle(k(82, 74, 174, 182), radius=28 * SCALE, fill=WHITE)
    d.ellipse(k(102, 102, 136, 136), fill=ORANGE)
    d.ellipse(k(122, 102, 156, 136), fill=ORANGE)
    d.polygon(k(106, 122, 152, 122, 129, 162), fill=ORANGE)
    return finish(img, size, "health/wearable.png")


# --- Equipment visuals ----------------------------------------------------


def equipment_dumbbell() -> Path:
    size = 256
    img = new(size)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(k(76, 116, 180, 140), radius=10 * SCALE, fill=INK)
    d.rounded_rectangle(k(44, 86, 84, 170), radius=16 * SCALE, fill=ORANGE)
    d.rounded_rectangle(k(172, 86, 212, 170), radius=16 * SCALE, fill=ORANGE)
    d.rounded_rectangle(k(18, 72, 50, 184), radius=12 * SCALE, fill=ORANGE)
    d.rounded_rectangle(k(206, 72, 238, 184), radius=12 * SCALE, fill=ORANGE)
    return finish(img, size, "equipment/dumbbell.png")


def equipment_bicycle() -> Path:
    size = 256
    img = new(size)
    d = ImageDraw.Draw(img)
    d.ellipse(k(14, 138, 102, 226), outline=INK, width=10 * SCALE)
    d.ellipse(k(154, 138, 242, 226), outline=INK, width=10 * SCALE)
    d.line(k(58, 182, 100, 114, 176, 114, 198, 182), fill=ORANGE, width=10 * SCALE, joint="curve")
    d.line(k(100, 114, 132, 182, 58, 182), fill=ORANGE, width=10 * SCALE, joint="curve")
    d.line(k(92, 98, 128, 98), fill=INK, width=10 * SCALE)
    d.line(k(176, 98, 196, 84), fill=INK, width=10 * SCALE)
    return finish(img, size, "equipment/bicycle.png")


def equipment_treadmill() -> Path:
    size = 256
    img = new(size)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(k(20, 176, 236, 226), radius=18 * SCALE, fill=INK)
    d.rounded_rectangle(k(34, 148, 222, 188), radius=14 * SCALE, fill=ORANGE)
    d.line(k(198, 148, 198, 82), fill=INK, width=12 * SCALE)
    d.rounded_rectangle(k(150, 38, 228, 84), radius=12 * SCALE, fill=PEACH)
    d.rounded_rectangle(k(162, 48, 216, 72), radius=8 * SCALE, fill=INK)
    return finish(img, size, "equipment/treadmill.png")


def equipment_yoga_mat() -> Path:
    size = 256
    img = new(size)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(k(24, 104, 196, 158), radius=26 * SCALE, fill=ORANGE)
    d.ellipse(k(168, 88, 242, 174), fill=PEACH)
    d.arc(k(184, 108, 226, 154), 300, 120, fill=INK, width=6 * SCALE)
    d.rounded_rectangle(k(52, 118, 148, 126), radius=4 * SCALE, fill=PEACH)
    d.rounded_rectangle(k(52, 138, 148, 146), radius=4 * SCALE, fill=PEACH)
    return finish(img, size, "equipment/yoga_mat.png")


def equipment_gym_machine() -> Path:
    size = 256
    img = new(size)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(k(24, 204, 232, 226), radius=10 * SCALE, fill=INK)
    d.rounded_rectangle(k(52, 52, 70, 208), radius=8 * SCALE, fill=INK)
    d.rounded_rectangle(k(84, 88, 168, 204), radius=10 * SCALE, fill=ORANGE)
    for y in (102, 130, 158, 186):
        d.rounded_rectangle(k(94, y, 158, y + 16), radius=6 * SCALE, fill=WHITE)
    d.line(k(70, 70, 180, 70), fill=INK, width=6 * SCALE)
    d.rounded_rectangle(k(170, 54, 220, 86), radius=10 * SCALE, fill=PEACH)
    return finish(img, size, "equipment/gym_machine.png")


def equipment_shoes() -> Path:
    size = 256
    img = new(size)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle(k(20, 174, 236, 214), radius=16 * SCALE, fill=INK)
    d.polygon(k(30, 174, 56, 118, 116, 100, 142, 126, 212, 158, 226, 174), fill=ORANGE)
    for i in range(3):
        x = 82 + i * 22
        y = 118 + i * 8
        d.line(k(x, y, x + 26, y + 14), fill=WHITE, width=6 * SCALE)
    return finish(img, size, "equipment/shoes.png")


# --- People, goals, and food illustrations --------------------------------

SKIN = (232, 180, 138, 255)
SKIN_SOFT = (246, 214, 190, 255)
LEAF = (104, 170, 80, 255)
TOMATO = (220, 90, 60, 255)
GRAIN = (240, 190, 60, 255)
BG_SOFT = (255, 235, 224, 255)


def _person_canvas() -> tuple[Image.Image, ImageDraw.ImageDraw]:
    img = new(256)
    d = ImageDraw.Draw(img)
    d.ellipse(k(16, 16, 240, 240), fill=BG_SOFT)
    return img, d


def _head(d: ImageDraw.ImageDraw, cy: int = 74) -> None:
    cx, radius = 128, 26
    d.ellipse(k(cx - radius, cy - radius, cx + radius, cy + radius), fill=SKIN)
    d.pieslice(
        k(cx - radius - 2, cy - radius - 8, cx + radius + 2, cy + radius - 4),
        180,
        360,
        fill=INK,
    )
    d.rounded_rectangle(k(cx - 9, cy + 20, cx + 9, cy + 42), radius=6 * SCALE, fill=SKIN)


def _legs(d: ImageDraw.ImageDraw, y: int = 196) -> None:
    d.rounded_rectangle(k(106, y, 124, 240), radius=8 * SCALE, fill=SKIN)
    d.rounded_rectangle(k(132, y, 150, 240), radius=8 * SCALE, fill=SKIN)


def person_lose_weight() -> Path:
    img, d = _person_canvas()
    _head(d)
    _legs(d)
    d.rounded_rectangle(k(66, 112, 90, 178), radius=11 * SCALE, fill=SKIN)
    d.rounded_rectangle(k(166, 112, 190, 178), radius=11 * SCALE, fill=SKIN)
    d.rounded_rectangle(k(88, 104, 168, 194), radius=34 * SCALE, fill=ORANGE)
    d.rounded_rectangle(k(84, 150, 172, 164), radius=6 * SCALE, fill=WHITE)
    d.rectangle(k(158, 146, 176, 168), fill=INK)
    d.rounded_rectangle(k(98, 180, 158, 210), radius=14 * SCALE, fill=INK)
    return finish_image(img, 256, "people/goal_lose_weight.png")


def person_build_muscle() -> Path:
    img, d = _person_canvas()
    _head(d)
    _legs(d)
    d.rounded_rectangle(k(80, 100, 176, 192), radius=28 * SCALE, fill=ORANGE)
    d.polygon(k(104, 104, 152, 104, 128, 138), fill=WHITE)
    d.rounded_rectangle(k(52, 104, 86, 130), radius=12 * SCALE, fill=SKIN)
    d.rounded_rectangle(k(56, 74, 84, 112), radius=12 * SCALE, fill=SKIN)
    d.rounded_rectangle(k(170, 104, 204, 130), radius=12 * SCALE, fill=SKIN)
    d.rounded_rectangle(k(172, 74, 200, 112), radius=12 * SCALE, fill=SKIN)
    d.rounded_rectangle(k(60, 64, 80, 82), radius=4 * SCALE, fill=INK)
    d.rounded_rectangle(k(46, 58, 58, 88), radius=3 * SCALE, fill=ORANGE)
    d.rounded_rectangle(k(82, 58, 94, 88), radius=3 * SCALE, fill=ORANGE)
    d.rounded_rectangle(k(98, 184, 158, 212), radius=14 * SCALE, fill=INK)
    return finish_image(img, 256, "people/goal_build_muscle.png")


def person_keep_fit() -> Path:
    img, d = _person_canvas()
    _head(d)
    _legs(d)
    d.rounded_rectangle(k(92, 104, 164, 190), radius=30 * SCALE, fill=ORANGE)
    d.ellipse(k(108, 124, 132, 148), fill=WHITE)
    d.ellipse(k(124, 124, 148, 148), fill=WHITE)
    d.polygon(k(110, 138, 146, 138, 128, 164), fill=WHITE)
    d.rounded_rectangle(k(74, 112, 96, 156), radius=10 * SCALE, fill=SKIN)
    d.rounded_rectangle(k(160, 112, 182, 156), radius=10 * SCALE, fill=SKIN)
    d.rounded_rectangle(k(98, 180, 158, 210), radius=14 * SCALE, fill=INK)
    return finish_image(img, 256, "people/goal_keep_fit.png")


def person_onboarding_hero() -> Path:
    img, d = _person_canvas()
    _head(d)
    _legs(d)
    d.rounded_rectangle(k(84, 104, 172, 192), radius=30 * SCALE, fill=ORANGE)
    d.rounded_rectangle(k(58, 108, 88, 134), radius=12 * SCALE, fill=SKIN)
    d.rounded_rectangle(k(62, 132, 90, 168), radius=12 * SCALE, fill=SKIN)
    d.rounded_rectangle(k(168, 108, 198, 134), radius=12 * SCALE, fill=SKIN)
    d.rounded_rectangle(k(166, 132, 194, 168), radius=12 * SCALE, fill=SKIN)
    d.rounded_rectangle(k(92, 166, 108, 176), radius=4 * SCALE, fill=INK)
    d.rounded_rectangle(k(52, 158, 96, 172), radius=5 * SCALE, fill=INK)
    d.rounded_rectangle(k(44, 150, 56, 180), radius=4 * SCALE, fill=ORANGE)
    d.rounded_rectangle(k(92, 150, 104, 180), radius=4 * SCALE, fill=ORANGE)
    d.rounded_rectangle(k(98, 184, 158, 212), radius=14 * SCALE, fill=INK)
    return finish_image(img, 256, "people/onboarding_hero.png")


def food_meal_bowl() -> Path:
    img = new(256)
    d = ImageDraw.Draw(img)
    d.ellipse(k(20, 88, 236, 220), fill=WHITE)
    d.pieslice(k(20, 88, 236, 220), 0, 180, fill=ORANGE)
    d.ellipse(k(52, 62, 204, 138), fill=(250, 250, 246, 255))
    d.ellipse(k(64, 78, 108, 122), fill=LEAF)
    d.ellipse(k(98, 62, 134, 98), fill=TOMATO)
    d.ellipse(k(128, 74, 166, 112), fill=GRAIN)
    d.ellipse(k(160, 86, 196, 122), fill=LEAF)
    d.ellipse(k(84, 96, 116, 128), fill=TOMATO)
    d.rounded_rectangle(k(30, 210, 226, 226), radius=8 * SCALE, fill=INK)
    return finish_image(img, 256, "food/meal_bowl.png")


def main() -> None:
    generated = [
        nav_home(),
        nav_workout(),
        nav_activity(),
        nav_progress(),
        nav_profile(),
        health_heart(),
        health_blood_pressure(),
        health_glucose(),
        health_oxygen(),
        health_temperature(),
        health_bmi(),
        health_symptoms(),
        health_organ(),
        health_lab(),
        health_wearable(),
        equipment_dumbbell(),
        equipment_bicycle(),
        equipment_treadmill(),
        equipment_yoga_mat(),
        equipment_gym_machine(),
        equipment_shoes(),
    ]
    # People and food assets are licensed photography, not flat illustrations.
    # They live in assets/images/people and assets/images/food and are derived
    # from the photos in assets/images/photos (see CREDITS.md there).
    for path in generated:
        print(path.relative_to(ROOT))


if __name__ == "__main__":
    main()
