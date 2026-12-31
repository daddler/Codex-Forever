"""
Die Bilder der Sim-Anleitung bauen - ein Satz für beide Programme.

    python3 .github/scripts/make_simguide.py [Szene ...]

Quelle: .github/scripts/simguide/shots.html (eigene Zeichnungen, 1024x512).
Ziel:
  media/simguide/<szene>.blp                         WeintCodex (BLP2/DXT1, 1024x512)
  ../Companion-Forever/resources/simguide/<szene>.png  Companion (doppelt so fein),
                                                     nur wenn das Repo danebenliegt.
Welches Programm welche Szene zeigt, steht in SCENES - und muss zu
modules/simguide.lua (SG.STEPS) und core/sim_guide.py passen.

Gebraucht werden Pillow und ein Chromium (wie make_welcome.py).
"""

import os
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
from make_artwork import dxt1_blocks, write_blp  # noqa: E402
from make_welcome import ROOT, chrome  # noqa: E402

PAGE = os.path.join(ROOT, ".github", "scripts", "simguide", "shots.html")
GAME = os.path.join(ROOT, "media", "simguide")
APP = os.path.join(ROOT, "..", "Companion-Forever")
W, H = 1024, 512

# Szene -> (WeintCodex, Companion)
SCENES = {
    "kreislauf": (True, True), "brauchst": (True, True), "bereitlegen": (True, True),
    "starten": (True, True), "ergebnis": (False, True), "gewichte": (False, True),
    "tooltip": (True, True), "taschen": (True, True), "auktion": (True, True), "neu": (True, True),
}


def build(scene):
    game, app = SCENES[scene]
    with tempfile.TemporaryDirectory() as work:
        png = os.path.join(work, "shot.png")
        subprocess.run([chrome(), "--headless", "--no-sandbox", "--disable-gpu", "--hide-scrollbars",
                        "--force-device-scale-factor=2", f"--window-size={W},{H + 200}",
                        f"--user-data-dir={work}/profil", "--virtual-time-budget=3000",
                        f"--screenshot={png}", f"file://{PAGE}?s={scene}"],
                       check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        img = Image.open(png).convert("RGB").crop((0, 0, 2 * W, 2 * H))
        if game:
            os.makedirs(GAME, exist_ok=True)
            write_blp(os.path.join(GAME, scene + ".blp"), dxt1_blocks(img.resize((W, H), Image.LANCZOS), work), W, H)
        if app and os.path.isdir(APP):
            out = os.path.join(APP, "resources", "simguide")
            os.makedirs(out, exist_ok=True)
            img.quantize(256, dither=Image.Dither.FLOYDSTEINBERG).save(os.path.join(out, scene + ".png"), optimize=True)
    return scene


if __name__ == "__main__":
    with ThreadPoolExecutor(3) as pool:
        for name in pool.map(build, sys.argv[1:] or SCENES):
            print(name)
