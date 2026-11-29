"""Renders the HTML designs in tool/design/ to PNGs in docs/images/ with headless Chrome.

    python tool/design/render.py            # diagrams (and the covers, once the iPhone shots exist)

Chrome must be installed. The pages load IBM Plex from Google Fonts, so this needs a network connection.
"""
import shutil
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DESIGN = ROOT / "tool" / "design"
OUT = ROOT / "docs" / "images"

CHROME_CANDIDATES = [
    r"C:\Program Files\Google\Chrome\Application\chrome.exe",
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
    "google-chrome",
    "chromium",
]


def chrome() -> str:
    for c in CHROME_CANDIDATES:
        if Path(c).exists() or shutil.which(c):
            return c
    sys.exit("Chrome not found")


def shot(page: str, frag: str, out: str, w: int, h: int, scale: float = 1.0) -> None:
    url = (DESIGN / page).as_uri() + (f"#{frag}" if frag else "")
    subprocess.run(
        [chrome(), "--headless=new", "--disable-gpu", "--hide-scrollbars", "--allow-file-access-from-files", f"--window-size={w},{h}",
         f"--force-device-scale-factor={scale}", "--virtual-time-budget=8000", "--run-all-compositor-stages-before-draw",
         f"--screenshot={OUT / out}", url],
        check=True, capture_output=True,
    )
    print("wrote", out)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    shot("diagram.html", "", "how-it-works.png", 1600, 820)
    shot("diagram.html", "ar", "how-it-works-ar.png", 1600, 820)
    if (ROOT / "docs" / "media" / "raw").exists() and (DESIGN / "cover.html").exists():
        for frag, out in (("", "cover.png"), ("ar", "cover-ar.png"), ("social", "social-preview.png")):
            shot("cover.html", frag, out, 1280, 640, 2 if frag != "social" else 1)


if __name__ == "__main__":
    main()
