"""The Monolith's patch and lettering for tools/m1.py. The patch is redrawn after a picture the user chose: a shield with a man
inside three orbits, an eye and a ribbon. Whose design it is, is not known."""
import subprocess

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps

WORD = "МОНОЛИТ"
FONT = subprocess.run(["fc-match", "-f", "%{file}", "DejaVu Serif:bold"], check=True, capture_output=True, text=True).stdout
assert FONT.endswith("DejaVuSerif-Bold.ttf"), FONT  # fc-match takes another one when it is missing
SIZE = 288  # of the picture; every place below is in its pixels
LARGE = 4096
S = LARGE / SIZE
TEAL, BROWN, GOLD, YELLOW, BLACK, WHITE = (20, 132, 132), (116, 80, 20), (156, 132, 38), (190, 168, 28), (15, 14, 12), (214, 214, 208)
SHIELD = np.array([(145, 13), (185, 16), (228, 25), (262, 41), (263, 75), (259, 120), (255, 165), (243, 205), (218, 238), (184, 262),
                   (145, 279), (106, 262), (72, 238), (47, 205), (35, 165), (31, 120), (27, 75), (28, 41), (62, 25), (105, 16)], float)


def smooth(points):  # a closed line through them (Catmull-Rom)
    p = np.asarray(points, float)
    p = np.vstack([p[-1], p, p[:2]])
    t = np.linspace(0, 1, 40, endpoint=False)[:, None]
    parts = []
    for a, b, c, d in zip(p, p[1:], p[2:], p[3:]):
        parts.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2 + (3 * b - a - 3 * c + d) * t ** 3))
    return np.vstack(parts)


def shield(scale):
    middle = np.array([145, 140])
    return smooth((SHIELD - middle) * scale + middle)


def patches():  # blue for the rifle and the first achievement, gold for the Light and the second: a hint, by the user's wish
    grey = ImageOps.autocontrast(ImageOps.grayscale(drawn()))
    return {"blue": ImageOps.colorize(grey, (4, 9, 16), (190, 226, 255), (32, 104, 200)),
            "gold": ImageOps.colorize(grey, (15, 12, 4), (255, 236, 170), (190, 140, 30))}


def drawn():
    image = Image.new("RGB", (LARGE, LARGE), BLACK)
    draw = ImageDraw.Draw(image)
    scaled = lambda line: [tuple(p) for p in np.asarray(line) * S]
    dot = lambda on, x, y, r, colour: on.ellipse([(x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S], fill=colour)

    def orbits(on, start, end):
        for turn, wide, high in ((24, 78, 17), (-24, 78, 17), (0, 72, 15)):
            c, s = np.cos(np.radians(turn)), np.sin(np.radians(turn))
            for thick, colour, more in ((3.9, BLACK, 0), (2.4, WHITE, .2)):  # the white goes on over the ends of the black
                way = np.linspace(start - more, end + more, 1500)
                x, y = wide * np.cos(way), high * np.sin(way)
                for px, py in zip(145 + x * c - y * s, 106 + x * s + y * c):
                    dot(on, px, py, thick, colour)

    draw.polygon(scaled(shield(.965)), fill=TEAL)
    draw.polygon(scaled(shield(.815)), fill=BLACK)
    window = Image.new("1", image.size)
    ImageDraw.Draw(window).polygon(scaled(shield(.80)), fill=1)
    inside = Image.new("RGB", image.size, BROWN)
    behind = ImageDraw.Draw(inside)
    dot(behind, 145, 108, 66, GOLD)
    dot(behind, 145, 108, 46, YELLOW)
    orbits(behind, 0, 2 * np.pi)  # around the head: whole behind it, then the near half again in front
    man = smooth([(121, 150), (108, 157), (84, 166), (70, 186), (60, 250), (145, 290), (230, 250), (220, 186), (206, 166), (182, 157),
                  (169, 150), (163, 140), (168, 122), (171, 104), (166, 84), (145, 74), (124, 84), (119, 104), (122, 122), (127, 140)])
    behind.polygon(scaled(man), fill=BLACK)
    behind.polygon(scaled((man - (145, 170)) * .965 + (145, 170)), fill=TEAL)
    image.paste(inside, (0, 0), window)
    orbits(draw, .3, np.pi - .3)

    lid = np.linspace(-1, 1, 60)
    eye = np.vstack([np.c_[39 * lid, -17 * (1 - lid ** 2)], np.c_[-39 * lid, 17 * (1 - lid ** 2)]])
    draw.polygon(scaled(eye * 1.1 + (145, 174)), fill=BLACK)
    draw.polygon(scaled(eye + (145, 174)), fill=WHITE)
    dot(draw, 145, 174, 13, BLACK)
    dot(draw, 145, 174, 9.5, TEAL)
    dot(draw, 138, 168, 3.5, WHITE)

    bend = lambda x: -11 * ((x - 145) / 84) ** 2
    x = np.linspace(61, 229, 80)
    for more, colour in ((3, BLACK), (0, YELLOW)):
        draw.polygon(scaled(np.vstack([np.c_[x, 194 - more + bend(x)], np.c_[x, 226 + more + bend(x)][::-1]])), fill=colour)
    font = ImageFont.truetype(FONT, round(25 * S))
    widths = [font.getlength(letter) / S for letter in WORD]
    gap, at = (142 - sum(widths)) / (len(WORD) - 1), 145 - 142 / 2
    for letter, width in zip(WORD, widths):
        middle = at + width / 2
        tile = Image.new("L", (round(60 * S),) * 2)
        ImageDraw.Draw(tile).text((30 * S, 30 * S), letter, font=font, fill=255, anchor="mm")
        tile = tile.rotate(np.degrees(np.arctan(22 * (middle - 145) / 84 ** 2)), Image.BICUBIC)
        image.paste(BLACK, (round((middle - 30) * S), round((210 + bend(middle) - 30) * S)), tile)
        at += width + gap
    return image.resize((1024, 1024), Image.LANCZOS)


def lettering():  # the word and the outline around it, as two masks; 200 pixels are the height of a letter
    font = ImageFont.truetype(FONT, 274)
    left, top, right, bottom = font.getbbox(WORD, anchor="ls")
    word = Image.new("L", (round(right - left) + 80, 280))
    ImageDraw.Draw(word).text((40 - left, 240), WORD, font=font, fill=255, anchor="ls")
    return np.asarray(word) / 255, np.asarray(word.filter(ImageFilter.MaxFilter(33)).filter(ImageFilter.GaussianBlur(2))) / 255
