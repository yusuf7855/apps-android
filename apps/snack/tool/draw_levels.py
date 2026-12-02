#!/usr/bin/env python3
"""Draws level dumps from tool/levels.dart as a contact sheet (a level
design aid, not shipped).

    dart run tool/levels.dart --dump build/levels
    python3 tool/draw_levels.py build/levels build/levels.png
"""
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw

W, H = 360, 640
PAD = 60

KIND = {
    'ground': (110, 180, 90),
    'wood': (190, 130, 70),
    'rock': (140, 140, 150),
    'perch': (230, 160, 200),
}


def draw(level):
    img = Image.new('RGB', (W + 2 * PAD, H + 2 * PAD), (200, 230, 250))
    d = ImageDraw.Draw(img)

    def p(x, y):
        return (x + PAD, y + PAD)

    d.rectangle([p(0, 0), p(W, H)], outline=(120, 160, 200), width=2)
    for b in level['blocks']:
        pts = [p(b['poly'][i], b['poly'][i + 1]) for i in range(0, 8, 2)]
        d.polygon(pts, fill=KIND[b['kind']],
                  outline=(255, 40, 40) if b['removable'] else (60, 60, 60))
    for x, y, r in level['mushrooms']:
        d.ellipse([p(x - r, y - r), p(x + r, y + r)], fill=(230, 60, 60))
    for cx, cy, hw, ux, uy in level['seesaws']:
        d.line([p(cx - ux * hw, cy - uy * hw), p(cx + ux * hw, cy + uy * hw)],
               fill=(150, 90, 40), width=14)
    for r in level['ropes']:
        pts = [p(r[i], r[i + 1]) for i in range(0, len(r), 2)]
        d.line(pts, fill=(40, 140, 40), width=3)
        x, y = pts[0]
        d.ellipse([x - 5, y - 5, x + 5, y + 5], fill=(80, 60, 40))
    for x, y in level['balloons']:
        d.ellipse([p(x - 22, y - 22), p(x + 22, y + 22)], fill=(255, 120, 170))
    for x, y, r in level['stones']:
        d.ellipse([p(x - r, y - r), p(x + r, y + r)], fill=(120, 120, 120))
    for x, y, dx, dy, rng in level['puffers']:
        d.ellipse([p(x - 22, y - 18), p(x + 22, y + 18)], fill=(255, 255, 255),
                  outline=(100, 100, 200))
        d.line([p(x, y), p(x + dx * rng, y + dy * rng)], fill=(100, 100, 220), width=2)
    for x, y, r in level['bubbles']:
        d.ellipse([p(x - r, y - r), p(x + r, y + r)], outline=(80, 160, 230), width=3)
    for x, y in level['stars']:
        d.regular_polygon((p(x, y), 14), 5, fill=(255, 200, 0))
        d.ellipse([p(x - 34, y - 34), p(x + 34, y + 34)], outline=(255, 220, 120))
    fx, fy = level['friend']
    d.ellipse([p(fx - 30, fy - 30), p(fx + 30, fy + 30)], fill=(255, 190, 120))
    d.ellipse([p(fx - 40, fy - 40), p(fx + 40, fy + 40)], outline=(200, 0, 160), width=2)
    trace = level['trace']
    n = len(trace)
    for i in range(1, n):
        t = i / max(1, n - 1)
        c = (int(255 * t), int(60 + 100 * (1 - t)), int(255 * (1 - t)))
        a, b = trace[i - 1], trace[i]
        d.line([p(a[1], a[2]), p(b[1], b[2])], fill=c, width=3)
        for k in range(3, len(b), 2):
            d.line([p(a[k], a[k + 1]), p(b[k], b[k + 1])], fill=(90, 90, 90), width=2)
    for i in range(0, n, 20):  # a dot every 0.5 s
        x, y = trace[i][1], trace[i][2]
        d.ellipse([p(x - 3, y - 3), p(x + 3, y + 3)], fill=(0, 0, 0))
    sx, sy = level['start']
    d.ellipse([p(sx - 20, sy - 20), p(sx + 20, sy + 20)], outline=(0, 0, 0), width=2)
    d.text((8, 8), f"{level['id']} {level['status']} stars={level['starCount']}", fill=(0, 0, 0))
    return img


def main(src, out):
    files = sorted(Path(src).glob('*.json'),
                   key=lambda f: [int(x) for x in f.stem.split('-')])
    imgs = [draw(json.loads(f.read_text())) for f in files]
    if not imgs:
        print('no dumps')
        return
    cols = min(6, len(imgs))
    rows = (len(imgs) + cols - 1) // cols
    w, h = imgs[0].size
    sheet = Image.new('RGB', (cols * w, rows * h), (255, 255, 255))
    for i, im in enumerate(imgs):
        sheet.paste(im, ((i % cols) * w, (i // cols) * h))
    sheet.save(out)
    print(f'{len(imgs)} level(s) -> {out}')


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
