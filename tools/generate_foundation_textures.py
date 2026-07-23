#!/usr/bin/env python3
"""Generates Project Asahi's placeholder 32x32 ground tiles.

Procedural and deterministic: every tile is derived from a fixed seed and the
palette in docs/art_direction.md, so the project owns the output outright and
any batch can be regenerated or traced. Slice 3 replaces these with licensed
art; until then they give the world foundation readable surfaces.

Usage: tools/.venv/bin/python tools/generate_foundation_textures.py
"""
import random
from pathlib import Path

from PIL import Image, ImageDraw

TILE = 32
OUT_DIR = Path(__file__).resolve().parent.parent / "assets" / "art" / "tiles"


def _noise(draw: ImageDraw.ImageDraw, rng: random.Random, count: int, colors: list) -> None:
    for _ in range(count):
        x, y = rng.randrange(TILE), rng.randrange(TILE)
        draw.point((x, y), fill=rng.choice(colors))


def _base(color: tuple) -> tuple:
    image = Image.new("RGB", (TILE, TILE), color)
    return image, ImageDraw.Draw(image)


def moss(rng: random.Random) -> Image.Image:
    image, draw = _base((0x5B, 0x6B, 0x47))
    _noise(draw, rng, 90, [(0x52, 0x61, 0x40), (0x64, 0x74, 0x50), (0x4A, 0x59, 0x39)])
    return image


def asphalt(rng: random.Random) -> Image.Image:
    image, draw = _base((0x3A, 0x44, 0x50))
    _noise(draw, rng, 110, [(0x34, 0x3D, 0x48), (0x41, 0x4C, 0x59), (0x2F, 0x38, 0x42)])
    for _ in range(3):  # faint wet cracks
        x = rng.randrange(TILE)
        draw.line([(x, rng.randrange(TILE)), (x + rng.randrange(-4, 5), rng.randrange(TILE))], fill=(0x30, 0x39, 0x44))
    return image


def pavement(rng: random.Random) -> Image.Image:
    image, draw = _base((0x8A, 0x8D, 0x86))
    _noise(draw, rng, 60, [(0x82, 0x85, 0x7E), (0x92, 0x95, 0x8E)])
    draw.line([(0, 0), (TILE, 0)], fill=(0x79, 0x7C, 0x75))  # slab seams
    draw.line([(0, TILE - 1), (TILE, TILE - 1)], fill=(0x79, 0x7C, 0x75))
    draw.line([(TILE // 2, 0), (TILE // 2, TILE)], fill=(0x7E, 0x81, 0x7A))
    return image


def sand(rng: random.Random) -> Image.Image:
    image, draw = _base((0xB3, 0xA6, 0x7E))
    _noise(draw, rng, 100, [(0xAA, 0x9D, 0x76), (0xBC, 0xAF, 0x88), (0x9F, 0x93, 0x6D)])
    return image


def path(rng: random.Random) -> Image.Image:
    image, draw = _base((0x9D, 0x90, 0x70))
    _noise(draw, rng, 90, [(0x94, 0x87, 0x68), (0xA6, 0x99, 0x79), (0x8A, 0x7E, 0x60)])
    return image


def water(rng: random.Random) -> Image.Image:
    image, draw = _base((0x2C, 0x4A, 0x5A))
    _noise(draw, rng, 50, [(0x28, 0x44, 0x53), (0x31, 0x51, 0x62)])
    for _ in range(4):  # slow horizontal swell
        y = rng.randrange(TILE)
        x = rng.randrange(TILE - 8)
        draw.line([(x, y), (x + rng.randrange(4, 9), y)], fill=(0x3A, 0x5C, 0x6E))
    return image


def planks(rng: random.Random) -> Image.Image:
    image, draw = _base((0x6E, 0x51, 0x38))
    for y in range(0, TILE, 8):
        draw.line([(0, y), (TILE, y)], fill=(0x5C, 0x43, 0x2E))
        draw.line([(0, y + 1), (TILE, y + 1)], fill=(0x75, 0x58, 0x3E))
        draw.line([(rng.randrange(TILE), y), (rng.randrange(TILE), y)], fill=(0x4A, 0x38, 0x28))
    _noise(draw, rng, 40, [(0x66, 0x4B, 0x34), (0x77, 0x5A, 0x40)])
    return image


def wood_floor(rng: random.Random) -> Image.Image:
    image, draw = _base((0xB0, 0x8A, 0x5C))
    for y in range(0, TILE, 8):
        draw.line([(0, y), (TILE, y)], fill=(0x9C, 0x78, 0x4E))
    _noise(draw, rng, 50, [(0xA7, 0x82, 0x56), (0xB9, 0x93, 0x66)])
    return image


def wall_timber(rng: random.Random) -> Image.Image:
    image, draw = _base((0x77, 0x59, 0x3A))
    for x in range(0, TILE, 8):
        draw.line([(x, 0), (x, TILE)], fill=(0x68, 0x4D, 0x32))
    _noise(draw, rng, 40, [(0x70, 0x53, 0x36), (0x7F, 0x61, 0x42)])
    return image


def light_gradient() -> Image.Image:
    """Soft radial falloff used by PointLight2D night glows."""
    size = 128
    image = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    center = size // 2
    for radius in range(center, 0, -1):
        alpha = int(255 * (1.0 - radius / center) ** 1.6)
        draw.ellipse(
            [center - radius, center - radius, center + radius, center + radius],
            fill=(255, 255, 255, alpha),
        )
    return image


def rain_streak() -> Image.Image:
    image = Image.new("RGBA", (2, 10), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    draw.line([(0, 0), (0, 9)], fill=(190, 210, 230, 140))
    draw.line([(1, 2), (1, 9)], fill=(190, 210, 230, 90))
    return image


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    tiles = {
        "moss": moss,
        "asphalt": asphalt,
        "pavement": pavement,
        "sand": sand,
        "path": path,
        "water": water,
        "planks": planks,
        "wood_floor": wood_floor,
        "wall_timber": wall_timber,
    }
    for name, builder in tiles.items():
        rng = random.Random(f"asahi-foundation-{name}")
        builder(rng).save(OUT_DIR / f"{name}.png")
        print(f"wrote {name}.png")
    effects_dir = OUT_DIR.parent / "effects"
    effects_dir.mkdir(parents=True, exist_ok=True)
    light_gradient().save(effects_dir / "light_gradient.png")
    rain_streak().save(effects_dir / "rain_streak.png")
    print("wrote light_gradient.png (effects)")
    print("wrote rain_streak.png (effects)")


if __name__ == "__main__":
    main()
