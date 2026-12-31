"""Draws the pictures of the two achievements in the PDA: the Monolith's patch, blue for the first and gold for the
second.

nix-shell -p fontconfig 'python3.withPackages(p: [p.numpy p.pillow])' --run 'python3 -IB tools/achievements.py'
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).parent))
from patch import SIZE, patches, shield

SIDE = 121  # like the game's own
OUT = Path(__file__).parents[1] / "00 - Base/gamedata/textures/ui/ui_wotm_achievements.dds"

pictures = patches()
mask = Image.new("L", pictures["blue"].size)
ImageDraw.Draw(mask).polygon([tuple(p) for p in shield(1) * mask.width / SIZE], fill=255)
sheet = Image.new("RGBA", (256, 128))
for x, image in ((0, pictures["blue"]), (128, pictures["gold"])):
    image.putalpha(mask)
    sheet.paste(image.resize((SIDE, SIDE), Image.LANCZOS), (x, 0))
sheet.save(OUT)
