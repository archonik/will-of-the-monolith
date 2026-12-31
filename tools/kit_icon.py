"""Draws the icon of the kit for GAMMA's AK-12: GAMMA's Tactical Kit, in the green of the rifle it makes, with its own label.

nix-shell -p 'python3.withPackages(p: [p.pillow])' --run 'python3 -IB tools/kit_icon.py <GAMMA/mods>'
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont, ImageOps

BAS = "410- 3DSS for GAMMA - Redotix99 & Andtheherois & party50/gamedata/textures/ui/ui_icon_bas.dds"
OUT = Path(__file__).parents[1] / "00 - Base/gamedata/textures/ui/wotm_ak12_kit.dds"

kit = Image.open(Path(sys.argv[1], BAS)).convert("RGBA").crop((5650, 0, 5800, 50))
alpha = kit.getchannel("A")
kit = ImageOps.colorize(kit.convert("L"), "#0b0d07", "#d3dbb4", "#6c7648").convert("RGBA")
draw = ImageDraw.Draw(kit)
font = ImageFont.load_default(10)
draw.rectangle((53, 37, 148, 47), fill="#0b0d07")  # over GAMMA's label
draw.rectangle((53, 37, 73, 47), fill="white")
draw.text((63, 42), "KIT", "black", font, anchor="mm")
draw.text((111, 42), "AK-12", "white", font, anchor="mm")
alpha.paste(255, (53, 37, 149, 48))
kit.putalpha(alpha)
sheet = Image.new("RGBA", (256, 64))
sheet.paste(kit)
sheet.save(OUT, pixel_format="DXT5")
