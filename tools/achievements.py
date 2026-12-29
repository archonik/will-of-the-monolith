"""Draws the pictures of the two achievements in the PDA: the Monolith's patch, and the same in gold for the second.

nix-shell -p imagemagick fontconfig 'python3.withPackages(p: [p.numpy p.pillow])' --run 'python3 -IB tools/achievements.py'
"""
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageOps

sys.path.insert(0, str(Path(__file__).parent))
from patch import SIZE, patch, shield  # noqa: E402

SIDE = 121  # like the game's own
OUT = Path(__file__).parents[1] / "gamedata/textures/ui/ui_wotm_achievements.dds"

picture = patch()
mask = Image.new("L", picture.size)
ImageDraw.Draw(mask).polygon([tuple(p) for p in shield(1) * picture.width / SIZE], fill=255)
gold = ImageOps.colorize(ImageOps.autocontrast(ImageOps.grayscale(picture)), (15, 12, 4), (255, 236, 170), (190, 140, 30))
sheet = Image.new("RGBA", (256, 128))
for x, image in ((0, picture), (128, gold)):
    image.putalpha(mask)
    sheet.paste(image.resize((SIDE, SIDE), Image.LANCZOS), (x, 0))
subprocess.run(["magick", "-size", "256x128", "-depth", "8", "rgba:-", "-define", "dds:compression=none", "-define", "dds:mipmaps=0", OUT],
               input=sheet.tobytes(), check=True)
