#!/usr/bin/env python3
"""Generates Project Asahi's placeholder sprite batches (slice 3).

Procedural and deterministic, like the foundation tiles: every sprite is
project-owned and regenerable. Batches follow docs/art/art_bible.png —
soft palette, no black outlines (darker-shade edges), 32x32-grid friendly.

Usage: tools/.venv/bin/python tools/generate_sprite_textures.py
"""
import random
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
OUT_PROPS = ROOT / "assets" / "art" / "props"
OUT_CHARACTERS = ROOT / "assets" / "art" / "characters"
OUT_UI = ROOT / "assets" / "art" / "ui"

# ---------------------------------------------------------------------------
# Tiny 3x5 pixel font (uppercase only) for signage.
# ---------------------------------------------------------------------------
FONT = {
    "A": [".#.", "#.#", "###", "#.#", "#.#"], "B": ["##.", "#.#", "##.", "#.#", "##."],
    "C": [".##", "#..", "#..", "#..", ".##"], "D": ["##.", "#.#", "#.#", "#.#", "##."],
    "E": ["###", "#..", "##.", "#..", "###"], "F": ["###", "#..", "##.", "#..", "#.."],
    "G": [".##", "#..", "#.#", "#.#", ".##"], "H": ["#.#", "#.#", "###", "#.#", "#.#"],
    "I": ["###", ".#.", ".#.", ".#.", "###"], "J": ["..#", "..#", "..#", "#.#", ".#."],
    "K": ["#.#", "#.#", "##.", "#.#", "#.#"], "L": ["#..", "#..", "#..", "#..", "###"],
    "M": ["#.#", "###", "###", "#.#", "#.#"], "N": ["#.#", "##.", "###", ".##", "#.#"],
    "O": [".#.", "#.#", "#.#", "#.#", ".#."], "P": ["##.", "#.#", "##.", "#..", "#.."],
    "Q": [".#.", "#.#", "#.#", "##.", ".##"], "R": ["##.", "#.#", "##.", "#.#", "#.#"],
    "S": [".##", "#..", ".#.", "..#", "##."], "T": ["###", ".#.", ".#.", ".#.", ".#."],
    "U": ["#.#", "#.#", "#.#", "#.#", "###"], "V": ["#.#", "#.#", "#.#", "#.#", ".#."],
    "W": ["#.#", "#.#", "###", "###", "#.#"], "X": ["#.#", "#.#", ".#.", "#.#", "#.#"],
    "Y": ["#.#", "#.#", ".#.", ".#.", ".#."], "Z": ["###", "..#", ".#.", "#..", "###"],
    "0": ["###", "#.#", "#.#", "#.#", "###"], "1": [".#.", "##.", ".#.", ".#.", "###"],
    "2": ["##.", "..#", ".#.", "#..", "###"], "3": ["##.", "..#", ".#.", "..#", "##."],
    "4": ["#.#", "#.#", "###", "..#", "..#"], "5": ["###", "#..", "##.", "..#", "##."],
    "6": [".##", "#..", "##.", "#.#", ".#."], "7": ["###", "..#", ".#.", ".#.", ".#."],
    "8": [".#.", "#.#", ".#.", "#.#", ".#."], "9": [".#.", "#.#", ".##", "..#", "##."],
    " ": ["...", "...", "...", "...", "..."], "-": ["...", "...", "###", "...", "..."],
}


def text_width(text: str) -> int:
    return len(text) * 4 - 1


def draw_text(draw: ImageDraw.ImageDraw, x: int, y: int, text: str, color: tuple) -> None:
    cursor = x
    for char in text.upper():
        glyph = FONT.get(char, FONT[" "])
        for row, line in enumerate(glyph):
            for col, bit in enumerate(line):
                if bit == "#":
                    draw.point((cursor + col, y + row), fill=color)
        cursor += 4


def shade(color: tuple, factor: float) -> tuple:
    return tuple(max(0, min(255, int(c * factor))) for c in color)


def rect(draw: ImageDraw.ImageDraw, x0: int, y0: int, x1: int, y1: int, color: tuple) -> None:
    draw.rectangle([x0, y0, x1 - 1, y1 - 1], fill=color)


def speckle(draw: ImageDraw.ImageDraw, rng: random.Random, box: tuple, count: int, colors: list) -> None:
    x0, y0, x1, y1 = box
    for _ in range(count):
        draw.point((rng.randrange(x0, x1), rng.randrange(y0, y1)), fill=rng.choice(colors))


def planks_v(draw: ImageDraw.ImageDraw, box: tuple, color: tuple, seam: tuple, step: int = 6) -> None:
    x0, y0, x1, y1 = box
    rect(draw, x0, y0, x1, y1, color)
    for x in range(x0 + step, x1, step):
        draw.line([(x, y0), (x, y1 - 1)], fill=seam)


def gable_roof(draw: ImageDraw.ImageDraw, cx: int, top: int, base: int, half: int, color: tuple) -> None:
    """Gabled roof pointing up; base is the y where the roof meets the walls."""
    dark = shade(color, 0.8)
    for i, y in enumerate(range(top, base)):
        span = int(half * (y - top) / max(1, base - top))
        draw.line([(cx - span, y), (cx + span, y)], fill=color)
    for y in range(top + 3, base, 4):  # shingle courses
        span = int(half * (y - top) / max(1, base - top))
        draw.line([(cx - span, y), (cx + span, y)], fill=dark)
    draw.line([(cx, top - 1), (cx, top + 1)], fill=dark)  # ridge cap hint


def window(draw: ImageDraw.ImageDraw, x: int, y: int, w: int, h: int, glass: tuple, frame: tuple) -> None:
    rect(draw, x - 1, y - 1, x + w + 1, y + h + 1, frame)
    rect(draw, x, y, x + w, y + h, glass)
    draw.line([(x + w // 2, y), (x + w // 2, y + h - 1)], fill=frame)
    draw.line([(x, y + h // 2), (x + w - 1, y + h // 2)], fill=frame)
    rect(draw, x - 1, y + h + 1, x + w + 1, y + h + 3, shade(frame, 1.15))  # sill


def door(draw: ImageDraw.ImageDraw, x: int, y: int, w: int, h: int, color: tuple, frame: tuple) -> None:
    rect(draw, x - 1, y - 1, x + w + 1, y + h, frame)
    rect(draw, x, y, x + w, y + h, color)
    draw.point((x + w - 3, y + h // 2), fill=shade(frame, 1.6))  # knob


def sign_board(draw: ImageDraw.ImageDraw, x: int, y: int, text: str, board: tuple, ink: tuple) -> None:
    w = text_width(text) + 8
    rect(draw, x, y, x + w, y + 11, board)
    rect(draw, x + 1, y + 1, x + w - 1, y + 10, shade(board, 0.85))
    draw_text(draw, x + 4, y + 3, text, ink)


# ---------------------------------------------------------------------------
# Buildings (origin: bottom-center when placed; drawn top-left here).
# ---------------------------------------------------------------------------
def player_cabin(rng: random.Random) -> Image.Image:
    w, h = 132, 120
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    body, roof, timber = (0x5B, 0x7D, 0x8F), (0x3C, 0x4A, 0x54), (0x3A, 0x2E, 0x24)
    cx, base, left = cx2(w), h - 6, 6
    gable_roof(d, cx, 14, 48, 58, roof)
    planks_v(d, (left, 44, w - 6, h - 6), body, shade(body, 0.85))
    rect(d, left, 44, w - 6, 48, shade(body, 0.8))  # shadow under roof
    rect(d, left, h - 12, w - 6, h - 6, (0x7A, 0x75, 0x68))  # foundation
    door(d, cx - 11, h - 40, 22, 34, timber, shade(timber, 0.7))
    window(d, left + 12, 66, 16, 14, (0xE8, 0xB9, 0x6A), timber)
    window(d, w - 6 - 28, 66, 16, 14, (0xE8, 0xB9, 0x6A), timber)
    rect(d, w - 26, 22, w - 16, 40, shade(roof, 0.75))  # chimney
    rect(d, w - 27, 20, w - 15, 24, shade(roof, 0.6))
    speckle(d, rng, (left + 2, 50, w - 8, h - 14), 26, [shade(body, 0.92), shade(body, 1.08)])
    return img


def general_store(rng: random.Random) -> Image.Image:
    w, h = 148, 126
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    body, roof, timber = (0xC9, 0xB4, 0x89), (0x6E, 0x51, 0x38), (0x54, 0x40, 0x2C)
    cx, left = cx2(w), 6
    rect(d, left, 30, w - 6, 46, roof)  # parapet band
    rect(d, left - 2, 26, w - 4, 32, shade(roof, 0.8))
    planks_v(d, (left, 46, w - 6, h - 6), body, shade(body, 0.88), 8)
    rect(d, left, h - 12, w - 6, h - 6, (0x7A, 0x75, 0x68))
    sign_board(d, cx - text_width("GENERAL STORE") // 2 - 4, 34, "GENERAL STORE", (0x54, 0x40, 0x2C), (0xE8, 0xDD, 0xC0))
    door(d, cx - 10, h - 42, 20, 36, (0x6B, 0x4E, 0x33), timber)
    window(d, left + 12, h - 46, 24, 18, (0xE8, 0xB9, 0x6A), timber)
    window(d, w - 6 - 36, h - 46, 24, 18, (0xE8, 0xB9, 0x6A), timber)
    # awning stripes over windows
    for x in range(left + 10, left + 38, 4):
        d.line([(x, h - 52), (x + 2, h - 48)], fill=(0xC7, 0x52, 0x46))
    speckle(d, rng, (left + 2, 48, w - 8, h - 14), 24, [shade(body, 0.94), shade(body, 1.05)])
    return img


def repair_shed(rng: random.Random) -> Image.Image:
    w, h = 148, 118
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    body, roof, timber = (0x8A, 0x62, 0x48), (0x4A, 0x3A, 0x2E), (0x3A, 0x2E, 0x24)
    cx, left = cx2(w), 6
    gable_roof(d, cx, 12, 46, 62, roof)
    planks_v(d, (left, 42, w - 6, h - 6), body, shade(body, 0.85), 7)
    rect(d, left, h - 10, w - 6, h - 6, (0x6E, 0x66, 0x5C))
    sign_board(d, cx - text_width("REPAIR") // 2 - 4, 52, "REPAIR", timber, (0xE8, 0xDD, 0xC0))
    # garage door, segmented
    gx, gw, gh = cx - 26, 52, 38
    rect(d, gx - 1, h - 8 - gh - 1, gx + gw + 1, h - 6, timber)
    rect(d, gx, h - 8 - gh, gx + gw, h - 8, shade(body, 0.7))
    for y in range(h - 8 - gh + 6, h - 8, 8):
        d.line([(gx, y), (gx + gw - 1, y)], fill=shade(body, 0.55))
    window(d, left + 12, 66, 14, 12, (0xE8, 0xB9, 0x6A), timber)
    speckle(d, rng, (left + 2, 48, w - 8, h - 12), 22, [shade(body, 0.9), shade(body, 1.1)])
    return img


def harbor_office(rng: random.Random) -> Image.Image:
    w, h = 100, 112
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    body, roof, timber = (0x7D, 0x8A, 0x7C), (0x3F, 0x4A, 0x44), (0x33, 0x2A, 0x20)
    cx, left = cx2(w), 6
    gable_roof(d, cx, 10, 42, 42, roof)
    planks_v(d, (left, 38, w - 6, h - 6), body, shade(body, 0.85), 7)
    rect(d, left, h - 10, w - 6, h - 6, (0x6E, 0x66, 0x5C))
    sign_board(d, cx - text_width("HARBOR") // 2 - 4, 48, "HARBOR", timber, (0xE8, 0xDD, 0xC0))
    door(d, cx - 9, h - 38, 18, 32, timber, shade(timber, 0.7))
    window(d, left + 10, 62, 13, 11, (0xE8, 0xB9, 0x6A), timber)
    window(d, w - 6 - 23, 62, 13, 11, (0xE8, 0xB9, 0x6A), timber)
    speckle(d, rng, (left + 2, 44, w - 8, h - 12), 16, [shade(body, 0.92), shade(body, 1.08)])
    return img


def cx2(w: int) -> int:
    return w // 2


# ---------------------------------------------------------------------------
# Town props.
# ---------------------------------------------------------------------------
def pine_tree(rng: random.Random) -> Image.Image:
    w, h = 40, 56
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    green, dark = (0x2F, 0x45, 0x27), (0x22, 0x33, 0x1F)
    rect(d, w // 2 - 2, h - 12, w // 2 + 2, h - 2, (0x4A, 0x38, 0x28))
    for i, (top, half) in enumerate([(4, 10), (14, 14), (26, 17), (38, 19)]):
        for y in range(top, top + 14):
            span = int(half * (y - top) / 14)
            d.line([(w // 2 - span, y), (w // 2 + span, y)], fill=green if i % 2 == 0 else dark)
    speckle(d, rng, (6, 8, 34, 52), 18, [(0x3D, 0x5A, 0x44)])
    return img


def lamppost(rng: random.Random) -> Image.Image:
    img = Image.new("RGBA", (16, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    iron, glass = (0x2E, 0x2A, 0x26), (0xF0, 0xC9, 0x6E)
    rect(d, 7, 20, 9, 62, iron)
    rect(d, 5, 60, 11, 63, shade(iron, 0.8))
    rect(d, 4, 8, 12, 20, iron)
    rect(d, 5, 9, 11, 19, glass)
    rect(d, 6, 10, 8, 14, shade(glass, 1.1))  # hot spot
    rect(d, 3, 6, 13, 9, shade(iron, 0.75))
    d.point((8, 5), fill=iron)
    return img


def bench(rng: random.Random) -> Image.Image:
    img = Image.new("RGBA", (56, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    wood, dark = (0x6E, 0x51, 0x38), (0x54, 0x40, 0x2C)
    for y in (2, 8):
        rect(d, 4, y, 52, y + 5, wood)
        d.line([(4, y + 4), (51, y + 4)], fill=dark)
    rect(d, 4, 16, 52, 21, wood)
    d.line([(4, 20), (51, 20)], fill=dark)
    rect(d, 7, 12, 10, 30, dark)
    rect(d, 46, 12, 49, 30, dark)
    rect(d, 6, 21, 9, 30, dark)
    rect(d, 47, 21, 50, 30, dark)
    return img


def route_sign(rng: random.Random) -> Image.Image:
    img = Image.new("RGBA", (64, 52), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    timber, ink = (0x54, 0x40, 0x2C), (0xE8, 0xDD, 0xC0)
    rect(d, 29, 16, 33, 50, shade(timber, 0.85))
    rect(d, 4, 2, 56, 16, timber)
    rect(d, 5, 3, 55, 15, shade(timber, 0.8))
    draw_text(d, 8, 6, "DOCK", ink)
    # arrow pointing east
    rect(d, 34, 7, 44, 11, ink)
    d.polygon([(44, 5), (44, 13), (52, 9)], fill=ink)
    return img


def job_board_sprite(rng: random.Random) -> Image.Image:
    img = Image.new("RGBA", (96, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    timber, paper, ink = (0x54, 0x40, 0x2C), (0xD9, 0xCB, 0xA6), (0x43, 0x35, 0x28)
    rect(d, 0, 2, 96, 12, shade(timber, 0.75))  # shelter roof
    rect(d, 2, 12, 8, 62, timber)   # posts
    rect(d, 88, 12, 94, 62, timber)
    rect(d, 12, 16, 84, 52, timber)  # board frame
    rect(d, 15, 19, 81, 49, (0x8A, 0x6F, 0x4A))
    for i, (px, py, pw, ph) in enumerate([(20, 23, 16, 20), (40, 22, 18, 14), (62, 24, 14, 18), (42, 40, 16, 7)]):
        rect(d, px, py, px + pw, py + ph, paper if i % 2 == 0 else shade(paper, 0.92))
        for ly in range(py + 3, py + ph - 2, 4):
            d.line([(px + 2, ly), (px + pw - 3, ly)], fill=shade(ink, 1.5))
        d.point((px + pw // 2, py + 1), fill=(0xA8, 0x3C, 0x32))  # pin
    return img


def trash_bin(rng: random.Random) -> Image.Image:
    img = Image.new("RGBA", (20, 28), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    metal = (0x5A, 0x62, 0x5C)
    rect(d, 3, 6, 17, 26, metal)
    for x in (6, 10, 14):
        d.line([(x, 8), (x, 24)], fill=shade(metal, 0.8))
    rect(d, 2, 3, 18, 7, shade(metal, 0.7))
    rect(d, 8, 1, 12, 4, shade(metal, 0.7))
    return img


def rock(rng: random.Random) -> Image.Image:
    img = Image.new("RGBA", (24, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    gray = (0x7A, 0x75, 0x68)
    d.polygon([(3, 14), (1, 10), (5, 4), (12, 1), (19, 4), (23, 9), (21, 14)], fill=gray)
    d.polygon([(5, 4), (12, 1), (14, 6), (7, 8)], fill=shade(gray, 1.15))
    d.line([(3, 14), (21, 14)], fill=shade(gray, 0.75))
    return img


def bush(rng: random.Random) -> Image.Image:
    img = Image.new("RGBA", (24, 18), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    green = (0x3D, 0x5A, 0x44)
    for cx, cy, r in [(7, 12, 6), (13, 9, 7), (18, 12, 5)]:
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=green)
    speckle(d, rng, (2, 3, 22, 16), 10, [(0x4F, 0x6B, 0x4A), shade(green, 0.8)])
    return img


def parcel(rng: random.Random) -> Image.Image:
    img = Image.new("RGBA", (16, 14), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    box, tape = (0xA8, 0x7A, 0x5C), (0x8A, 0x6F, 0x4A)
    rect(d, 1, 2, 15, 13, box)
    rect(d, 7, 2, 9, 13, tape)
    d.line([(1, 4), (14, 4)], fill=shade(box, 0.85))
    rect(d, 10, 6, 14, 9, (0xD9, 0xCB, 0xA6))  # shipping label
    return img


def marker_flag(rng: random.Random) -> Image.Image:
    img = Image.new("RGBA", (14, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    pole, flag = (0x4A, 0x38, 0x28), (0xE8, 0xA5, 0x4B)
    rect(d, 2, 2, 4, 23, pole)
    d.polygon([(4, 2), (13, 5), (4, 9)], fill=flag)
    rect(d, 0, 21, 6, 24, shade(pole, 0.8))
    return img


def woodpile(rng: random.Random) -> Image.Image:
    img = Image.new("RGBA", (28, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    bark, cut = (0x6E, 0x51, 0x38), (0xC9, 0xB4, 0x89)
    rows = [(8, 10, 5), (10, 6, 4)]
    for x0, y0, count in rows:
        for i in range(count):
            x = x0 + i * 4
            d.ellipse([x, y0, x + 3, y0 + 3], fill=bark)
            d.point((x + 1, y0 + 1), fill=cut)
    return img


# ---------------------------------------------------------------------------
# Home furniture.
# ---------------------------------------------------------------------------
def bed_sprite(rng: random.Random) -> Image.Image:
    img = Image.new("RGBA", (76, 48), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    frame, blanket, pillow = (0x5C, 0x43, 0x2E), (0x5B, 0x7D, 0x8A), (0xE6, 0xDC, 0xC3)
    rect(d, 2, 2, 74, 46, frame)
    rect(d, 5, 5, 71, 43, blanket)
    rect(d, 5, 5, 71, 12, shade(blanket, 0.85))  # folded top
    rect(d, 9, 9, 26, 36, pillow)
    rect(d, 9, 9, 26, 12, shade(pillow, 0.95))
    d.line([(5, 42), (71, 42)], fill=shade(blanket, 0.8))
    return img


def table_sprite(rng: random.Random) -> Image.Image:
    img = Image.new("RGBA", (68, 40), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    wood = (0x6B, 0x4E, 0x33)
    rect(d, 2, 2, 66, 38, wood)
    rect(d, 4, 4, 64, 36, shade(wood, 1.12))
    d.line([(4, 19), (63, 19)], fill=shade(wood, 0.9))
    rect(d, 30, 12, 38, 20, (0xD9, 0xCB, 0xA6))  # little plate
    rect(d, 46, 24, 52, 29, (0x8A, 0x6F, 0x4A))  # mug
    return img


def stool_sprite(rng: random.Random) -> Image.Image:
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    wood = (0x5C, 0x43, 0x2E)
    rect(d, 2, 2, 14, 14, wood)
    rect(d, 3, 3, 13, 13, shade(wood, 1.15))
    return img


def crates_sprite(rng: random.Random) -> Image.Image:
    img = Image.new("RGBA", (52, 52), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    wood, dark = (0x7A, 0x5F, 0x3D), (0x63, 0x4B, 0x30)

    def crate(x: int, y: int, s: int) -> None:
        rect(d, x, y, x + s, y + s, wood)
        rect(d, x + 1, y + 1, x + s - 1, y + s - 1, shade(wood, 1.08))
        d.line([(x, y), (x + s - 1, y + s - 1)], fill=dark)
        d.line([(x + s - 1, y), (x, y + s - 1)], fill=dark)
        rect(d, x, y, x + s, y + 2, dark)
        rect(d, x, y + s - 2, x + s, y + s, dark)

    crate(4, 22, 44)
    crate(10, 2, 30)
    return img


def rug_sprite(rng: random.Random) -> Image.Image:
    img = Image.new("RGBA", (80, 60), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    base, border, motif = (0x7E, 0x4A, 0x44), (0x63, 0x3A, 0x36), (0xA8, 0x7A, 0x5C)
    rect(d, 0, 0, 80, 60, base)
    rect(d, 3, 3, 77, 57, border)
    rect(d, 6, 6, 74, 54, base)
    d.polygon([(40, 12), (62, 30), (40, 48), (18, 30)], fill=motif)
    d.polygon([(40, 18), (54, 30), (40, 42), (26, 30)], fill=base)
    return img


def mat_sprite(rng: random.Random) -> Image.Image:
    img = Image.new("RGBA", (40, 18), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    mat = (0x8A, 0x6F, 0x4A)
    rect(d, 0, 0, 40, 18, mat)
    for y in range(3, 18, 5):
        d.line([(2, y), (37, y)], fill=shade(mat, 0.85))
    return img


def heater_sprite(rng: random.Random) -> Image.Image:
    img = Image.new("RGBA", (28, 40), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    iron, dark, glow = (0x4A, 0x4A, 0x4E), (0x36, 0x36, 0x3A), (0xE8, 0xA5, 0x4B)
    rect(d, 10, 0, 14, 10, dark)          # pipe
    rect(d, 4, 10, 24, 38, iron)          # body
    rect(d, 4, 10, 24, 13, shade(iron, 1.2))
    rect(d, 8, 18, 20, 30, dark)          # fire door
    rect(d, 10, 21, 18, 27, glow)         # embers
    rect(d, 11, 22, 14, 26, shade(glow, 1.2))
    rect(d, 6, 36, 10, 40, dark)          # feet
    rect(d, 18, 36, 22, 40, dark)
    return img


def kitchen_sprite(rng: random.Random) -> Image.Image:
    img = Image.new("RGBA", (72, 48), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    wood, dark, steel = (0x7A, 0x5F, 0x3D), (0x54, 0x40, 0x2C), (0x8A, 0x8D, 0x86)
    rect(d, 2, 12, 70, 46, wood)          # counter body
    rect(d, 2, 8, 70, 14, shade(wood, 1.2))   # counter top
    for x in (18, 34, 50):                # cupboard doors
        rect(d, x - 6, 18, x + 6, 42, shade(wood, 0.9))
        d.point((x + 3, 29), fill=dark)
    rect(d, 8, 2, 14, 8, steel)           # kettle body
    rect(d, 10, 0, 12, 3, shade(steel, 0.8))
    d.line([(14, 4), (18, 6)], fill=steel)    # spout
    rect(d, 40, 4, 56, 8, (0xD9, 0xCB, 0xA6))  # cutting board
    rect(d, 58, 2, 64, 10, (0xC7, 0x52, 0x46))  # jar
    return img


def workbench_sprite(rng: random.Random) -> Image.Image:
    img = Image.new("RGBA", (76, 44), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    wood, dark, metal = (0x6E, 0x51, 0x38), (0x54, 0x40, 0x2C), (0x7A, 0x75, 0x68)
    rect(d, 2, 14, 74, 22, wood)          # thick top
    rect(d, 2, 14, 74, 16, shade(wood, 1.15))
    rect(d, 6, 22, 12, 42, dark)         # legs
    rect(d, 64, 22, 70, 42, dark)
    rect(d, 12, 34, 64, 38, shade(dark, 1.1))  # stretcher
    rect(d, 8, 8, 16, 14, metal)         # vise
    rect(d, 10, 5, 14, 9, shade(metal, 0.85))
    rect(d, 30, 10, 34, 14, (0xC7, 0x52, 0x46))  # hammer head
    rect(d, 33, 8, 35, 12, (0x8A, 0x6F, 0x4A))   # handle
    rect(d, 46, 11, 58, 13, shade(metal, 1.1))   # saw blade
    rect(d, 58, 9, 62, 15, dark)                # saw handle
    speckle(d, rng, (4, 16, 72, 21), 8, [shade(wood, 0.9)])
    return img


# ---------------------------------------------------------------------------
# UI paper panel (StyleBoxTexture with timber frame).
# ---------------------------------------------------------------------------
def paper_panel(rng: random.Random) -> Image.Image:
    size, border = 48, 8
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    paper, timber = (0xE8, 0xDC, 0xC0), (0x3D, 0x2F, 0x1F)
    rect(d, 0, 0, size, size, timber)
    rect(d, border, border, size - border, size - border, paper)
    rect(d, 2, 2, size - 2, 4, shade(timber, 1.25))  # frame highlight
    rect(d, 2, 2, 4, size - 2, shade(timber, 1.25))
    speckle(d, rng, (border + 1, border + 1, size - border - 1, size - border - 1), 30,
            [shade(paper, 0.96), shade(paper, 1.03)])
    return img


# ---------------------------------------------------------------------------
# Player character sheet: 3 columns (idle, step_a, step_b) x 4 rows (down, up,
# left, right), each cell 20x28. Left row is mirrored for right at load time.
# ---------------------------------------------------------------------------
SKIN = (0xE0, 0xB5, 0x8F)
BEANIE = (0xC7, 0x52, 0x46)
JACKET = (0x4A, 0x6B, 0x7A)
PANTS = (0x3A, 0x3F, 0x4A)
BOOTS = (0x33, 0x2A, 0x20)

NPC_PALETTES = {
    "npc_merta": ((0x54, 0x40, 0x2C), (0x8A, 0x6F, 0x4A)),   # store owner: timber apron
    "npc_otto": ((0xE8, 0xA5, 0x4B), (0xD9, 0x7B, 0x4F)),    # harbor keeper: slicker yellow
    "npc_rafe": ((0x4A, 0x4A, 0x4E), (0x5A, 0x62, 0x5C)),    # repair worker: shop grays
    "npc_inge": ((0x6B, 0x5A, 0x7A), (0x8A, 0x7B, 0x96)),    # elder: lavender shawl
    "npc_pippa": ((0x4F, 0x6B, 0x4A), (0x6B, 0x8F, 0x5E)),   # kid: moss cap
}


def _char_base(d: ImageDraw.ImageDraw, ox: int, oy: int, step: int, facing: str,
               hat: tuple, jacket: tuple) -> None:
    leg_a = 1 if step == 1 else (-1 if step == 2 else 0)
    # boots
    if facing in ("down", "up"):
        rect(d, ox + 5, oy + 24 + max(0, leg_a), ox + 9, oy + 28, BOOTS)
        rect(d, ox + 11, oy + 24 + max(0, -leg_a), ox + 15, oy + 28, BOOTS)
        rect(d, ox + 5, oy + 19, ox + 9, oy + 25 + max(0, leg_a), PANTS)
        rect(d, ox + 11, oy + 19, ox + 15, oy + 25 + max(0, -leg_a), PANTS)
    else:
        front = 2 * leg_a
        rect(d, ox + 7 + front, oy + 24, ox + 11 + front, oy + 28, BOOTS)
        rect(d, ox + 9 - front, oy + 24, ox + 13 - front, oy + 28, BOOTS)
        rect(d, ox + 7 + front, oy + 19, ox + 11 + front, oy + 25, PANTS)
        rect(d, ox + 9 - front, oy + 19, ox + 13 - front, oy + 25, PANTS)
    # jacket body
    rect(d, ox + 4, oy + 8, ox + 16, oy + 20, jacket)
    rect(d, ox + 4, oy + 8, ox + 16, oy + 10, shade(jacket, 1.1))
    # arms
    arm_swing = leg_a if facing in ("down", "up") else 0
    rect(d, ox + 2, oy + 9 + max(0, arm_swing), ox + 4, oy + 17 + max(0, arm_swing), shade(jacket, 0.85))
    rect(d, ox + 16, oy + 9 + max(0, -arm_swing), ox + 18, oy + 17 + max(0, -arm_swing), shade(jacket, 0.85))
    # head
    rect(d, ox + 6, oy + 1, ox + 14, oy + 8, SKIN)
    if facing == "down":
        rect(d, ox + 6, oy + 1, ox + 14, oy + 4, hat)
        rect(d, ox + 5, oy + 3, ox + 15, oy + 5, shade(hat, 0.85))
        d.point((ox + 8, oy + 6), fill=(0x29, 0x20, 0x15))
        d.point((ox + 12, oy + 6), fill=(0x29, 0x20, 0x15))
    elif facing == "up":
        rect(d, ox + 6, oy + 1, ox + 14, oy + 8, shade(hat, 0.9))
    else:  # left profile
        rect(d, ox + 6, oy + 1, ox + 14, oy + 4, hat)
        rect(d, ox + 5, oy + 3, ox + 15, oy + 5, shade(hat, 0.85))
        rect(d, ox + 5, oy + 5, ox + 7, oy + 8, SKIN)
        d.point((ox + 7, oy + 6), fill=(0x29, 0x20, 0x15))


def _character_sheet(hat: tuple, jacket: tuple) -> Image.Image:
    cell_w, cell_h = 20, 28
    img = Image.new("RGBA", (cell_w * 3, cell_h * 4), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for row, facing in enumerate(["down", "up", "left", "right"]):
        for col, step in enumerate([0, 1, 2]):
            _char_base(d, col * cell_w, row * cell_h, step, facing, hat, jacket)
    return img


def player_sheet(rng: random.Random) -> Image.Image:
    return _character_sheet(BEANIE, JACKET)


def _npc_sheet_factory(hat: tuple, jacket: tuple):
    def builder(rng: random.Random) -> Image.Image:
        return _character_sheet(hat, jacket)
    return builder


# ---------------------------------------------------------------------------
def main() -> None:
    buildings = {
        "player_cabin": player_cabin,
        "general_store": general_store,
        "repair_shed": repair_shed,
        "harbor_office": harbor_office,
    }
    props = {
        "pine_tree": pine_tree,
        "lamppost": lamppost,
        "bench": bench,
        "route_sign": route_sign,
        "job_board": job_board_sprite,
        "trash_bin": trash_bin,
        "rock": rock,
        "bush": bush,
        "parcel": parcel,
        "marker_flag": marker_flag,
        "woodpile": woodpile,
    }
    furniture = {
        "bed": bed_sprite,
        "table": table_sprite,
        "stool": stool_sprite,
        "crates": crates_sprite,
        "rug": rug_sprite,
        "mat": mat_sprite,
        "workbench": workbench_sprite,
        "heater": heater_sprite,
        "kitchen": kitchen_sprite,
    }
    batches = {
        OUT_PROPS / "buildings": buildings,
        OUT_PROPS / "town": props,
        OUT_PROPS / "furniture": furniture,
        OUT_UI: {"paper_panel": paper_panel},
        OUT_CHARACTERS: dict(
            {"player_sheet": player_sheet},
            **{name: _npc_sheet_factory(*palette) for name, palette in NPC_PALETTES.items()},
        ),
    }
    for folder, batch in batches.items():
        folder.mkdir(parents=True, exist_ok=True)
        for name, builder in batch.items():
            rng = random.Random(f"asahi-sprites-{name}")
            builder(rng).save(folder / f"{name}.png")
            print(f"wrote {folder.relative_to(ROOT)}/{name}.png")


if __name__ == "__main__":
    main()
