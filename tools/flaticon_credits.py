"""Write Flaticon attribution for the bundled icon set.

Each icon is a Flaticon free asset. Flaticon's free license requires
attribution, so this records the exact source page for every file.

Run from mobile/:  python tool/flaticon_credits.py
"""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ICON_ROOT = ROOT / "assets" / "icons" / "images"
CACHE = Path.home() / "AppData" / "Local" / "Temp" / "flaticon"
OUTPUT = ROOT / "assets" / "icons" / "FLATICON_CREDITS.md"

SOURCES = {
    "nav/home.png": "https://cdn-icons-png.flaticon.com/128/25/25694.png",
    "nav/workout.png": "https://cdn-icons-png.flaticon.com/128/15406/15406025.png",
    "nav/activity.png": "https://cdn-icons-png.flaticon.com/128/1267/1267761.png",
    "nav/progress.png": "https://cdn-icons-png.flaticon.com/128/478/478544.png",
    "nav/profile.png": "https://cdn-icons-png.flaticon.com/128/1077/1077114.png",
    "health/heart.png": "https://cdn-icons-png.flaticon.com/128/1077/1077035.png",
    "health/blood_pressure.png": "https://cdn-icons-png.flaticon.com/128/10475/10475885.png",
    "health/glucose.png": "https://cdn-icons-png.flaticon.com/128/9402/9402263.png",
    "health/oxygen.png": "https://cdn-icons-png.flaticon.com/128/2007/2007210.png",
    "health/temperature.png": "https://cdn-icons-png.flaticon.com/128/1843/1843544.png",
    "health/bmi.png": "https://cdn-icons-png.flaticon.com/128/1659/1659779.png",
    "health/symptoms.png": "https://cdn-icons-png.flaticon.com/128/11711/11711702.png",
    "health/organ.png": "https://cdn-icons-png.flaticon.com/128/2867/2867442.png",
    "health/lab.png": "https://cdn-icons-png.flaticon.com/128/959/959840.png",
    "health/wearable.png": "https://cdn-icons-png.flaticon.com/128/2109/2109200.png",
    "equipment/dumbbell.png": "https://cdn-icons-png.flaticon.com/128/563/563828.png",
    "equipment/bicycle.png": "https://cdn-icons-png.flaticon.com/128/3198/3198344.png",
    "equipment/treadmill.png": "https://cdn-icons-png.flaticon.com/128/2382/2382633.png",
    "equipment/yoga_mat.png": "https://cdn-icons-png.flaticon.com/128/2978/2978704.png",
    "equipment/gym_machine.png": "https://cdn-icons-png.flaticon.com/128/8566/8566813.png",
    "equipment/shoes.png": "https://cdn-icons-png.flaticon.com/128/6456/6456651.png",
}


OVERRIDES = {
    "nav/workout.png": "https://www.flaticon.com/free-icon/dumbbell_15406025",
    "equipment/dumbbell.png": "https://www.flaticon.com/free-icon/dumbbell_563828",
    "equipment/treadmill.png": "https://www.flaticon.com/free-icon/treadmill_2382633",
    "equipment/gym_machine.png": "https://www.flaticon.com/free-icon/gym-equipment_8566813",
}


def source_page(cdn_url: str) -> str:
    pattern = re.compile(
        r"\[!\[[^\]]*\]\(" + re.escape(cdn_url) + r"\)\]\((https://www\.flaticon\.com/[^)]+)\)"
    )
    for page in sorted(CACHE.glob("*.md")):
        match = pattern.search(page.read_text(encoding="utf-8", errors="ignore"))
        if match:
            return match.group(1)
    return "https://www.flaticon.com"


def main() -> None:
    lines = [
        "# Flaticon credits",
        "",
        "Icons in this folder come from [Flaticon](https://www.flaticon.com) and",
        "are used under the Flaticon free license, which requires attribution.",
        "They were recolored to the FitSense palette; the original artwork is by",
        "the Flaticon contributors linked below.",
        "",
        "| Asset | Source |",
        "| --- | --- |",
    ]
    for relative, url in SOURCES.items():
        page = OVERRIDES.get(relative) or source_page(url)
        lines.append(f"| `{relative}` | [{page.split('/')[-1]}]({page}) |")
    lines += [
        "",
        "If you replace an icon, update this table with its new source page.",
        "",
    ]
    OUTPUT.write_text("\n".join(lines), encoding="utf-8")
    print(OUTPUT.relative_to(ROOT))


if __name__ == "__main__":
    main()
