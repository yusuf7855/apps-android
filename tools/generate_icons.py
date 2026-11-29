#!/usr/bin/env python3
"""Generates launcher icons and splash images from an app's factory.json.

    python3 tools/generate_icons.py apps/habit

Outputs apps/<app>/assets/branding/:
  icon.png               1024x1024, opaque (iOS rejects alpha)
  icon_foreground.png    adaptive icon foreground (glyph in the 66% safe zone)
  icon_background.png    adaptive icon background (brand gradient)
  icon_monochrome.png    Android 13 themed icon
  splash.png             splash logo (gradient badge + glyph)
  splash_android12.png   Android 12+ splash (1152px, badge inside 768px circle)

Then run `dart run flutter_launcher_icons` and
`dart run flutter_native_splash:create` inside the app directory.
Replace these with designer-made assets whenever you have them.
"""
import json
import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw

SS = 4  # supersampling for smooth edges


def hex_color(h):
    h = h.lstrip('#')
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def gradient(size, c1, c2):
    """Diagonal linear gradient from top-left (c1) to bottom-right (c2)."""
    w = h = size
    img = Image.new('RGB', (w, h))
    px = img.load()
    for y in range(h):
        for x in range(w):
            t = (x + y) / (w + h - 2)
            px[x, y] = tuple(int(c1[i] + (c2[i] - c1[i]) * t) for i in range(3))
    return img


def gradient_fast(size, c1, c2):
    small = gradient(64, c1, c2)
    return small.resize((size, size), Image.BICUBIC)


def draw_check(draw, size, color, width_ratio=0.085):
    s = size
    w = int(s * width_ratio)
    # Ring
    r = s * 0.36
    cx = cy = s / 2
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], outline=color, width=w)
    # Check mark
    pts = [(s * 0.335, s * 0.51), (s * 0.45, s * 0.625), (s * 0.67, s * 0.39)]
    draw.line(pts, fill=color, width=w, joint='curve')
    for p in (pts[0], pts[-1]):
        draw.ellipse([p[0] - w / 2, p[1] - w / 2, p[0] + w / 2, p[1] + w / 2], fill=color)


def drop_path(size, scale=1.0):
    s = size
    cx = s / 2
    top = s * (0.5 - 0.36 * scale)
    radius = s * 0.24 * scale
    cy = s * (0.5 + 0.1 * scale)
    pts = []
    # Lower circle arc from angle -30° → 210° (through the bottom).
    for i in range(0, 121):
        a = math.radians(-30 + i * 2)
        pts.append((cx + radius * math.cos(a), cy + radius * math.sin(a)))
    pts.append((cx, top))
    return pts


def draw_drop(draw, size, color):
    draw.polygon(drop_path(size), fill=color)


GLYPHS = {'check': draw_check, 'drop': draw_drop}


def glyph_layer(size, glyph, color=(255, 255, 255, 255), scale=1.0):
    big = size * SS
    layer = Image.new('RGBA', (big, big), (0, 0, 0, 0))
    inner = int(big * scale)
    tmp = Image.new('RGBA', (inner, inner), (0, 0, 0, 0))
    GLYPHS[glyph](ImageDraw.Draw(tmp), inner, color)
    off = (big - inner) // 2
    layer.paste(tmp, (off, off), tmp)
    return layer.resize((size, size), Image.LANCZOS)


def badge(size, c1, c2, glyph, circle_ratio=1.0):
    """Gradient circle with the glyph, on transparent background."""
    big = size * SS
    img = Image.new('RGBA', (big, big), (0, 0, 0, 0))
    d = int(big * circle_ratio)
    off = (big - d) // 2
    mask = Image.new('L', (big, big), 0)
    ImageDraw.Draw(mask).ellipse([off, off, off + d, off + d], fill=255)
    img.paste(gradient_fast(big, c1, c2), (0, 0), mask)
    img = img.resize((size, size), Image.LANCZOS)
    g = glyph_layer(size, glyph, scale=circle_ratio * 0.62)
    img.alpha_composite(g)
    return img


def main(app_dir):
    app = Path(app_dir)
    cfg = json.loads((app / 'factory.json').read_text())
    icon = cfg.get('icon', {})
    glyph = icon.get('glyph', 'check')
    c1, c2 = (hex_color(c) for c in icon.get('colors', ['#7C5CFF', '#E85DFF']))
    out = app / 'assets' / 'branding'
    out.mkdir(parents=True, exist_ok=True)

    # iOS / legacy icon: opaque gradient + glyph.
    base = gradient_fast(1024, c1, c2).convert('RGBA')
    base.alpha_composite(glyph_layer(1024, glyph, scale=0.78))
    base.convert('RGB').save(out / 'icon.png')

    gradient_fast(1024, c1, c2).save(out / 'icon_background.png')
    glyph_layer(1024, glyph, scale=0.52).save(out / 'icon_foreground.png')
    glyph_layer(1024, glyph, scale=0.52).save(out / 'icon_monochrome.png')

    badge(512, c1, c2, glyph).save(out / 'splash.png')
    badge(1152, c1, c2, glyph, circle_ratio=768 / 1152 * 0.9).save(out / 'splash_android12.png')
    print(f'generated branding for {cfg["appId"]} → {out}')


if __name__ == '__main__':
    if len(sys.argv) != 2:
        print(__doc__)
        sys.exit(64)
    main(sys.argv[1])
