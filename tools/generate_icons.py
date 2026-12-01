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


def draw_bear(draw, size, color):
    """Cute bear face (for kids apps). Ignores [color]; uses its own palette."""
    s = size
    def circle(cx, cy, r, fill):
        draw.ellipse([s * (cx - r), s * (cy - r), s * (cx + r), s * (cy + r)], fill=fill)
    fur, inner, muzzle, ink = (168, 107, 60, 255), (242, 196, 155, 255), (246, 215, 178, 255), (59, 36, 22, 255)
    circle(0.25, 0.26, 0.14, fur); circle(0.75, 0.26, 0.14, fur)        # ears
    circle(0.25, 0.26, 0.08, inner); circle(0.75, 0.26, 0.08, inner)
    circle(0.5, 0.54, 0.36, fur)                                         # head
    draw.ellipse([s * 0.31, s * 0.55, s * 0.69, s * 0.85], fill=muzzle)  # muzzle
    circle(0.37, 0.47, 0.045, ink); circle(0.63, 0.47, 0.045, ink)       # eyes
    circle(0.385, 0.455, 0.015, (255, 255, 255, 255)); circle(0.645, 0.455, 0.015, (255, 255, 255, 255))
    draw.ellipse([s * 0.445, s * 0.6, s * 0.555, s * 0.675], fill=ink)  # nose
    draw.arc([s * 0.42, s * 0.62, s * 0.5, s * 0.74], 20, 160, fill=ink, width=int(s * 0.018))
    draw.arc([s * 0.5, s * 0.62, s * 0.58, s * 0.74], 20, 160, fill=ink, width=int(s * 0.018))
    circle(0.27, 0.62, 0.05, (255, 138, 128, 150)); circle(0.73, 0.62, 0.05, (255, 138, 128, 150))  # blush


def draw_timer(draw, size, color, width_ratio=0.085):
    """Stopwatch whose dial shows a filled time window (fasting apps)."""
    s = size
    w = int(s * width_ratio)
    cx, cy = s / 2, s * 0.54
    r = s * 0.33
    # Dial ring, same stroke as the check glyph.
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], outline=color, width=w)
    # Crown + stem on top.
    stem_w, crown_w, crown_h = s * 0.07, s * 0.2, s * 0.075
    top = cy - r - w * 0.4
    draw.rectangle([cx - stem_w / 2, top - s * 0.06, cx + stem_w / 2, top], fill=color)
    crown_top = top - s * 0.06 - crown_h
    draw.rounded_rectangle(
        [cx - crown_w / 2, crown_top, cx + crown_w / 2, crown_top + crown_h],
        radius=crown_h / 2, fill=color)
    # The "window": a 120° wedge from 12 o'clock, inset from the ring.
    inner = r - w / 2 - s * 0.07
    draw.pieslice([cx - inner, cy - inner, cx + inner, cy + inner], -90, 30, fill=color)


def draw_smile(draw, size, color, width_ratio=0.085):
    """Smiling face in a ring (mood / journal apps)."""
    s = size
    w = int(s * width_ratio)
    # Ring, same stroke as the check glyph.
    r = s * 0.36
    cx = cy = s / 2
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], outline=color, width=w)
    # Eyes: slightly tall ovals.
    ex, ey = s * 0.075, s * 0.098
    for x in (0.41, 0.59):
        draw.ellipse([s * x - ex / 2, s * 0.425 - ey / 2,
                      s * x + ex / 2, s * 0.425 + ey / 2], fill=color)
    # Smile: a round brush swept along an elliptic arc (round caps, no
    # polyline joint artifacts).
    mx, my, rx, ry = s * 0.5, s * 0.5, s * 0.15, s * 0.125
    for i in range(0, 273):
        a = math.radians(22 + i * 0.5)
        px, py = mx + rx * math.cos(a), my + ry * math.sin(a)
        draw.ellipse([px - w / 2, py - w / 2, px + w / 2, py + w / 2], fill=color)


def draw_moon(draw, size, color):
    """Crescent moon with a sparkle and a tiny star (sleep / night apps)."""
    s = size
    clear = (0, 0, 0, 0)
    # Crescent: a disk with an offset disk cut out (drawing with a clear
    # fill replaces pixels, the image is RGBA).
    cx, cy, r = s * 0.45, s * 0.53, s * 0.31
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=color)
    ox, oy, orad = s * 0.585, s * 0.415, s * 0.255
    draw.ellipse([ox - orad, oy - orad, ox + orad, oy + orad], fill=clear)

    # Four-point sparkle in the crescent's opening: concave sides, built
    # from quadratic curves through the centre's pull.
    def sparkle(x, y, R, pinch=0.22):
        pts = []
        for k in range(4):
            a = math.radians(-90 + k * 90)
            tip = (x + R * math.cos(a), y + R * math.sin(a))
            b = math.radians(-90 + k * 90 + 90)
            nxt = (x + R * math.cos(b), y + R * math.sin(b))
            ctrl = (x + R * pinch * math.cos(a + math.pi / 4) * 1.4,
                    y + R * pinch * math.sin(a + math.pi / 4) * 1.4)
            for i in range(24):
                t = i / 24
                px = (1 - t) ** 2 * tip[0] + 2 * (1 - t) * t * ctrl[0] + t * t * nxt[0]
                py = (1 - t) ** 2 * tip[1] + 2 * (1 - t) * t * ctrl[1] + t * t * nxt[1]
                pts.append((px, py))
        draw.polygon(pts, fill=color)

    sparkle(s * 0.72, s * 0.3, s * 0.115)
    d = s * 0.028
    draw.ellipse([s * 0.79 - d, s * 0.52 - d, s * 0.79 + d, s * 0.52 + d], fill=color)


def sparkle_points(x, y, radius, pinch=0.22):
    """Outline of a four-point sparkle with concave sides (quadratic curves
    pulled toward the centre)."""
    pts = []
    for k in range(4):
        a = math.radians(-90 + k * 90)
        tip = (x + radius * math.cos(a), y + radius * math.sin(a))
        b = math.radians(-90 + k * 90 + 90)
        nxt = (x + radius * math.cos(b), y + radius * math.sin(b))
        ctrl = (x + radius * pinch * math.cos(a + math.pi / 4) * 1.4,
                y + radius * pinch * math.sin(a + math.pi / 4) * 1.4)
        for i in range(24):
            t = i / 24
            pts.append(((1 - t) ** 2 * tip[0] + 2 * (1 - t) * t * ctrl[0] + t * t * nxt[0],
                        (1 - t) ** 2 * tip[1] + 2 * (1 - t) * t * ctrl[1] + t * t * nxt[1]))
    return pts


def draw_tempo(draw, size, color, width_ratio=0.085):
    """Timer dial with a hand and a spark where the ring opens (focus
    timers): the countdown arc runs out in a spark."""
    s = size
    w = s * width_ratio
    cx, cy, r = s * 0.5, s * 0.53, s * 0.33

    def brush(px, py, d=w):
        draw.ellipse([px - d / 2, py - d / 2, px + d / 2, py + d / 2], fill=color)

    # The ring, open around the spark: a round brush swept along the arc
    # (round caps, same stroke as the other line glyphs). PIL angles run
    # clockwise from 3 o'clock.
    spark_at = -66
    gap = 30
    span = 360 - 2 * gap
    for i in range(721):
        a = math.radians(spark_at + gap + span * i / 720)
        brush(cx + r * math.cos(a), cy + r * math.sin(a))
    # The hand points at the spark, from a round hub.
    ha = math.radians(spark_at)
    reach = r * 0.6
    for i in range(121):
        t = i / 120
        brush(cx + reach * t * math.cos(ha), cy + reach * t * math.sin(ha))
    brush(cx, cy, w * 2.2)
    # The spark sits on the ring line, in the gap.
    draw.polygon(
        sparkle_points(cx + r * math.cos(ha), cy + r * math.sin(ha), s * 0.125),
        fill=color)


def draw_piggy(draw, size, color):
    """Piggy bank with a coin dropping into its slot (budget / savings
    apps): a bold filled silhouette with the eye, the slot and the coin's
    rim cut out."""
    s = size
    clear = (0, 0, 0, 0)
    dy = 0.035  # optical centring: the coin sits above the body

    def box(x0, y0, x1, y1):
        return [s * x0, s * (y0 + dy), s * x1, s * (y1 + dy)]

    def brush(px, py, d):
        draw.ellipse([px - d / 2, py - d / 2, px + d / 2, py + d / 2], fill=color)

    # Legs, ear and snout first; the body goes over them.
    for x in (0.27, 0.53):
        draw.rounded_rectangle(box(x, 0.66, x + 0.115, 0.83), radius=s * 0.04, fill=color)
    # The ear: a triangle with rounded corners (the inner triangle grown by
    # a round brush along its edges).
    ear = [(s * x, s * (y + dy)) for x, y in [(0.565, 0.40), (0.65, 0.265), (0.70, 0.42)]]
    draw.polygon(ear, fill=color)
    for (x0, y0), (x1, y1) in zip(ear, ear[1:] + ear[:1]):
        for i in range(41):
            brush(x0 + (x1 - x0) * i / 40, y0 + (y1 - y0) * i / 40, s * 0.05)
    draw.rounded_rectangle(box(0.73, 0.475, 0.875, 0.645), radius=s * 0.05, fill=color)
    draw.rectangle(box(0.70, 0.475, 0.78, 0.645), fill=color)
    draw.ellipse(box(0.155, 0.32, 0.795, 0.78), fill=color)
    # Tail: a short curl on the left (round brush, like the line glyphs).
    for i in range(161):
        a = math.radians(-10 - i * 1.5)
        brush(s * 0.13 + s * 0.04 * math.cos(a), s * (0.47 + dy) + s * 0.04 * math.sin(a), s * 0.042)
    # Eye and coin slot.
    e = s * 0.03
    draw.ellipse([s * 0.655 - e, s * (0.475 + dy) - e, s * 0.655 + e, s * (0.475 + dy) + e], fill=clear)
    draw.rounded_rectangle(box(0.37, 0.375, 0.55, 0.415), radius=s * 0.02, fill=clear)
    # The coin above the slot, with its rim.
    cx, cy, r = s * 0.46, s * (0.175 + dy), s * 0.105
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=color)
    ri = r * 0.62
    draw.ellipse([cx - ri, cy - ri, cx + ri, cy + ri], outline=clear, width=int(s * 0.022))


GOLD = (246, 204, 112, 255)


def draw_mosque(draw, size, color):
    """Mosque silhouette (prayer apps): an onion dome with a crescent
    finial between two minarets, an arched door cut out of the hall. White
    asks for the warm gold of the brand; the monochrome layer only uses the
    alpha. Unlike the sleep app's moon it reads as a building at 48 px."""
    s = size
    fill = GOLD if tuple(color[:3]) == (255, 255, 255) else color
    clear = (0, 0, 0, 0)

    def box(x0, y0, x1, y1, c=fill):
        draw.rectangle([s * x0, s * y0, s * x1, s * y1], fill=c)

    # Onion dome: a flared tip that swells into the bulb and narrows again
    # at the drum (half-width along the height).
    tip, base = 0.235, 0.575
    left, right = [], []
    for i in range(161):
        u = i / 160
        if u <= 0.64:
            w = 0.212 * math.sin(math.pi / 2 * u / 0.64) ** 1.7
        else:
            w = 0.212 - 0.04 * ((u - 0.64) / 0.36) ** 2
        y = tip + (base - tip) * u
        left.append((s * (0.5 - w), s * y))
        right.append((s * (0.5 + w), s * y))
    draw.polygon(left + right[::-1], fill=fill)
    # Finial: a short rod and a crescent on top.
    box(0.492, 0.15, 0.508, 0.245)
    cx, cy, r = 0.5, 0.118, 0.042
    draw.ellipse([s * (cx - r), s * (cy - r), s * (cx + r), s * (cy + r)], fill=fill)
    o = 0.034
    draw.ellipse([s * (cx + 0.018 - o), s * (cy - 0.012 - o),
                  s * (cx + 0.018 + o), s * (cy - 0.012 + o)], fill=clear)
    # The hall under the dome and the ground line.
    box(0.305, 0.55, 0.695, 0.80)
    draw.rounded_rectangle([s * 0.1, s * 0.785, s * 0.9, s * 0.845],
                           radius=s * 0.02, fill=fill)
    # Minarets: a slim shaft, a balcony and a pointed cap.
    for x in (0.195, 0.805):
        box(x - 0.042, 0.36, x + 0.042, 0.80)
        draw.rounded_rectangle([s * (x - 0.062), s * 0.44, s * (x + 0.062), s * 0.48],
                               radius=s * 0.012, fill=fill)
        draw.polygon([(s * (x - 0.042), s * 0.362), (s * (x + 0.042), s * 0.362),
                      (s * x, s * 0.2)], fill=fill)
    # Arched door.
    d = 0.058
    draw.ellipse([s * (0.5 - d), s * (0.665 - d), s * (0.5 + d), s * (0.665 + d)], fill=clear)
    box(0.5 - d, 0.665, 0.5 + d, 0.786, c=clear)


def draw_beads(draw, size, color):
    """Prayer beads (tasbih / misbaha apps): a loop of round beads closed at
    the bottom by the long imame bead, with a tassel hanging from it."""
    s = size
    clear = (0, 0, 0, 0)
    cx, cy, ring = s * 0.5, s * 0.39, s * 0.255
    bead = s * 0.062

    def disc(x, y, r, fill=color):
        draw.ellipse([x - r, y - r, x + r, y + r], fill=fill)

    def brush_line(x0, y0, x1, y1, d):
        for i in range(61):
            t = i / 60
            disc(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, d / 2)

    # Eleven beads around the loop, leaving the bottom open for the imame
    # (PIL angles run clockwise from 3 o'clock, so 90° is straight down).
    gap = 52
    count = 11
    first = 90 + gap / 2
    span = 360 - gap
    ends = []
    for i in range(count):
        a = math.radians(first + span * i / (count - 1))
        x, y = cx + ring * math.cos(a), cy + ring * math.sin(a)
        disc(x, y, bead)
        if i in (0, count - 1):
            ends.append((x, y))
    # The cord from the last beads down to the imame.
    top = (cx, cy + ring + s * 0.035)
    for x, y in ends:
        brush_line(x, y, *top, s * 0.032)
    # The imame: a small cap bead and a long rounded bead below it.
    disc(cx, top[1] + s * 0.01, s * 0.04)
    draw.rounded_rectangle(
        [cx - s * 0.05, top[1] + s * 0.035, cx + s * 0.05, top[1] + s * 0.165],
        radius=s * 0.05, fill=color)
    # The tassel: a fan that widens downwards with a softly rounded hem,
    # its strands parted by two hairline cuts.
    t0 = top[1] + s * 0.16
    t1 = t0 + s * 0.15
    hem = [(cx + s * 0.085 * math.cos(math.radians(a)), t1 + s * 0.02 * math.sin(math.radians(a)))
           for a in range(0, 181, 10)]
    draw.polygon([(cx - s * 0.028, t0), (cx + s * 0.028, t0), *hem], fill=color)
    for k in (-1, 1):
        draw.line([(cx + k * s * 0.014, t0 + s * 0.055), (cx + k * s * 0.036, t1 + s * 0.03)],
                  fill=clear, width=max(1, int(s * 0.009)))


def draw_snack(draw, size, color):
    """A hungry hamster looking up at an apple that drops into its open
    mouth (physics snack games for kids). Like the bear it brings its own
    palette and ignores [color]; the monochrome layer only uses the alpha:
    the apple stays a separate shape above the head, so the silhouette
    still reads as "a face waiting for a falling fruit" at 48 px."""
    s = size

    def ell(cx, cy, rx, ry, fill):
        draw.ellipse([s * (cx - rx), s * (cy - ry), s * (cx + rx), s * (cy + ry)], fill=fill)

    fur, fur_dark = (246, 160, 74, 255), (214, 120, 46, 255)
    cream, pink, ink = (255, 236, 205, 255), (255, 150, 160, 255), (52, 30, 24, 255)
    mouth, tongue = (150, 36, 52, 255), (255, 112, 128, 255)
    white = (255, 255, 255, 255)
    hy = 0.035  # the face sits a little low: the apple needs room above

    # Ears behind the head.
    for x in (0.24, 0.76):
        ell(x, 0.43 + hy, 0.105, 0.1, fur_dark)
        ell(x, 0.435 + hy, 0.062, 0.058, pink)
    # Head: wide and chubby, a darker rim for depth.
    ell(0.5, 0.66 + hy, 0.37, 0.3, fur_dark)
    ell(0.5, 0.645 + hy, 0.355, 0.285, fur)
    # Cream cheeks and muzzle.
    ell(0.3, 0.74 + hy, 0.15, 0.13, cream)
    ell(0.7, 0.74 + hy, 0.15, 0.13, cream)
    ell(0.5, 0.77 + hy, 0.15, 0.14, cream)
    # Eyes looking up at the apple, with highlights.
    for x in (0.37, 0.63):
        ell(x, 0.585 + hy, 0.052, 0.06, ink)
        ell(x + 0.012, 0.562 + hy, 0.02, 0.022, white)
    # Blush (opaque: drawing replaces pixels, it does not blend).
    ell(0.235, 0.705 + hy, 0.045, 0.03, (255, 186, 170, 255))
    ell(0.765, 0.705 + hy, 0.045, 0.03, (255, 186, 170, 255))
    # Nose and the wide open mouth with a tongue.
    ell(0.5, 0.665 + hy, 0.032, 0.022, pink)
    draw.ellipse([s * 0.415, s * (0.69 + hy), s * 0.585, s * (0.875 + hy)], fill=mouth)
    draw.ellipse([s * 0.44, s * (0.79 + hy), s * 0.56, s * (0.875 + hy)], fill=tongue)
    # Two little front teeth.
    draw.rounded_rectangle([s * 0.462, s * (0.69 + hy), s * 0.497, s * (0.735 + hy)], radius=s * 0.008, fill=white)
    draw.rounded_rectangle([s * 0.503, s * (0.69 + hy), s * 0.538, s * (0.735 + hy)], radius=s * 0.008, fill=white)

    # The apple above: two lobes on top with the stem in the notch, a
    # rounder bottom, a leaf and a shine.
    red, red_dark = (240, 52, 60, 255), (190, 26, 44, 255)
    ax, ay = 0.5, 0.2
    ell(ax - 0.05, ay - 0.012, 0.1, 0.095, red_dark)
    ell(ax + 0.05, ay - 0.012, 0.1, 0.095, red_dark)
    ell(ax, ay + 0.045, 0.125, 0.1, red_dark)
    ell(ax - 0.048, ay - 0.02, 0.092, 0.085, red)
    ell(ax + 0.048, ay - 0.02, 0.092, 0.085, red)
    ell(ax, ay + 0.035, 0.115, 0.09, red)
    ell(ax - 0.075, ay - 0.025, 0.026, 0.036, (255, 150, 150, 255))
    brown = (120, 72, 40, 255)
    draw.line([(s * ax, s * (ay - 0.085)), (s * (ax + 0.02), s * (ay - 0.15))], fill=brown, width=max(1, int(s * 0.026)))
    leaf = [(s * (ax + 0.025), s * (ay - 0.11)), (s * (ax + 0.09), s * (ay - 0.17)),
            (s * (ax + 0.145), s * (ay - 0.14)), (s * (ax + 0.075), s * (ay - 0.095))]
    draw.polygon(leaf, fill=(92, 190, 72, 255))
    # Motion lines: it is falling.
    for x, y0, y1 in ((0.28, 0.1, 0.2), (0.72, 0.1, 0.2), (0.25, 0.235, 0.295), (0.75, 0.235, 0.295)):
        w = max(1, int(s * 0.024))
        draw.line([(s * x, s * y0), (s * x, s * y1)], fill=(255, 255, 255, 255), width=w)
        for y in (y0, y1):
            d = w / 2
            draw.ellipse([s * x - d, s * y - d, s * x + d, s * y + d], fill=(255, 255, 255, 255))


GLYPHS = {
    'check': draw_check,
    'drop': draw_drop,
    'bear': draw_bear,
    'timer': draw_timer,
    'smile': draw_smile,
    'moon': draw_moon,
    'tempo': draw_tempo,
    'piggy': draw_piggy,
    'mosque': draw_mosque,
    'beads': draw_beads,
    'snack': draw_snack,
}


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
