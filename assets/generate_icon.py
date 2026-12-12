"""Generate GlowUp's square app icon using only the Python standard library."""

from __future__ import annotations

import math
import os
import struct
import zlib

SIZE = 512
SCALE = 2
W = SIZE * SCALE
IVORY = (247, 244, 236, 255)
INK = (55, 56, 58, 255)
MID = (104, 102, 99, 255)
LIGHT = (177, 171, 160, 255)
SKIN = (226, 218, 205, 255)

pixels = bytearray(W * W * 4)


def dot(x: float, y: float, color: tuple[int, int, int, int]) -> None:
    x, y = round(x * SCALE), round(y * SCALE)
    if 0 <= x < W and 0 <= y < W:
        i = (y * W + x) * 4
        pixels[i : i + 4] = bytes(color)


def disk(x: float, y: float, r: float, color: tuple[int, int, int, int]) -> None:
    cx, cy, radius = x * SCALE, y * SCALE, r * SCALE
    x0, x1 = max(0, int(cx - radius)), min(W - 1, int(cx + radius))
    y0, y1 = max(0, int(cy - radius)), min(W - 1, int(cy + radius))
    rr = radius * radius
    rgba = bytes(color)
    for py in range(y0, y1 + 1):
        for px in range(x0, x1 + 1):
            if (px - cx) ** 2 + (py - cy) ** 2 <= rr:
                i = (py * W + px) * 4
                pixels[i : i + 4] = rgba


def line(points: list[tuple[float, float]], color=INK, width=2.0) -> None:
    radius = width / 2
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        distance = math.hypot(x1 - x0, y1 - y0)
        steps = max(1, int(distance * SCALE * 1.7))
        for step in range(steps + 1):
            t = step / steps
            disk(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, radius, color)


def bezier(p0, p1, p2, p3, color=INK, width=2.0, count=72):
    points = []
    for i in range(count + 1):
        t = i / count
        u = 1 - t
        x = u**3 * p0[0] + 3 * u**2 * t * p1[0] + 3 * u * t**2 * p2[0] + t**3 * p3[0]
        y = u**3 * p0[1] + 3 * u**2 * t * p1[1] + 3 * u * t**2 * p2[1] + t**3 * p3[1]
        points.append((x, y))
    line(points, color, width)


def ellipse(cx, cy, rx, ry, color, stroke=None, width=2):
    cx, cy, rx, ry = cx * SCALE, cy * SCALE, rx * SCALE, ry * SCALE
    for y in range(max(0, int(cy - ry)), min(W - 1, int(cy + ry)) + 1):
        for x in range(max(0, int(cx - rx)), min(W - 1, int(cx + rx)) + 1):
            d = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2
            if d <= 1 and (stroke is None or d >= (1 - width / max(rx, ry)) ** 2):
                i = (y * W + x) * 4
                pixels[i : i + 4] = bytes(stroke or color)


def poly(points, color):
    scaled = [(x * SCALE, y * SCALE) for x, y in points]
    min_x, max_x = max(0, int(min(x for x, _ in scaled))), min(W - 1, int(max(x for x, _ in scaled)))
    min_y, max_y = max(0, int(min(y for _, y in scaled))), min(W - 1, int(max(y for _, y in scaled)))
    for y in range(min_y, max_y + 1):
        for x in range(min_x, max_x + 1):
            inside = False
            j = len(scaled) - 1
            for i in range(len(scaled)):
                xi, yi = scaled[i]
                xj, yj = scaled[j]
                if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / ((yj - yi) or 1e-9) + xi:
                    inside = not inside
                j = i
            if inside:
                i = (y * W + x) * 4
                pixels[i : i + 4] = bytes(color)


# Full-bleed warm paper tone: no pre-rounded corners or frame.
for i in range(0, len(pixels), 4):
    pixels[i : i + 4] = bytes(IVORY)

# Four fine ring badges, spaced on the left with simple grooming/wellness marks.
badge_x = 91
for badge_y in (176, 245, 314, 383):
    ellipse(badge_x, badge_y, 24, 24, IVORY, stroke=LIGHT, width=1.7)
# Dumbbell
line([(80, 176), (102, 176)], MID, 2.1)
line([(79, 170), (79, 182)], MID, 2.1)
line([(84, 172), (84, 180)], MID, 2.1)
line([(98, 172), (98, 180)], MID, 2.1)
line([(103, 170), (103, 182)], MID, 2.1)
# Face + tiny sparkle
ellipse(91, 247, 9, 12, IVORY, stroke=MID, width=1.5)
line([(86, 245), (89, 245)], MID, 1.3)
line([(94, 245), (97, 245)], MID, 1.3)
bezier((87, 252), (89, 255), (93, 255), (95, 252), MID, 1.1, 14)
line([(105, 237), (105, 245)], MID, 1.1)
line([(101, 241), (109, 241)], MID, 1.1)
# Lotus / calm balance
bezier((77, 319), (81, 305), (89, 310), (91, 321), MID, 1.5, 20)
bezier((91, 321), (92, 307), (101, 305), (105, 319), MID, 1.5, 20)
bezier((78, 321), (85, 324), (98, 324), (104, 321), MID, 1.4, 18)
line([(82, 327), (100, 327)], MID, 1.2)
# Rising chart
line([(81, 393), (81, 374), (103, 374)], MID, 1.5)
line([(84, 389), (91, 383), (96, 385), (103, 376)], MID, 1.8)
line([(98, 376), (103, 376), (103, 381)], MID, 1.5)

# Shoulders and neck, in a quiet fine-illustration style.
bezier((175, 423), (181, 367), (215, 354), (256, 354), INK, 3.1)
bezier((256, 354), (302, 354), (335, 370), (341, 424), INK, 3.1)
bezier((218, 371), (225, 349), (224, 328), (222, 312), MID, 2.2)
bezier((291, 312), (289, 335), (289, 352), (300, 369), MID, 2.2)
# Hair silhouette: broad natural shoulder-length shape.
bezier((199, 250), (175, 187), (202, 120), (260, 119), INK, 17)
bezier((260, 119), (322, 114), (344, 169), (320, 245), INK, 17)
bezier((196, 226), (182, 263), (189, 302), (203, 326), INK, 12)
bezier((321, 224), (335, 265), (328, 307), (311, 329), INK, 12)
# Face and ear shapes
ellipse(259, 231, 56, 78, SKIN)
ellipse(203, 239, 8, 16, SKIN)
ellipse(315, 239, 8, 16, SKIN)
bezier((206, 235), (211, 243), (211, 249), (207, 254), MID, 1.3, 12)
bezier((312, 235), (307, 243), (307, 249), (311, 254), MID, 1.3, 12)
# Layered fringe and side locks.
bezier((202, 225), (190, 175), (212, 125), (258, 125), INK, 8)
bezier((258, 125), (302, 119), (326, 160), (319, 220), INK, 8)
bezier((204, 207), (221, 207), (233, 193), (240, 168), INK, 7)
bezier((240, 168), (244, 190), (259, 204), (277, 208), INK, 7)
bezier((277, 208), (291, 206), (306, 195), (314, 177), INK, 7)
bezier((201, 227), (202, 273), (206, 306), (218, 326), INK, 7)
bezier((317, 225), (317, 273), (312, 307), (301, 326), INK, 7)
# Hair texture highlights
bezier((199, 192), (199, 164), (214, 143), (228, 136), LIGHT, 1.4, 32)
bezier((310, 145), (327, 165), (329, 192), (323, 213), LIGHT, 1.4, 32)
bezier((193, 270), (193, 294), (199, 310), (207, 319), LIGHT, 1.1, 20)
# Defined brows, calm eyes, nose, and a composed expression.
bezier((219, 224), (228, 216), (239, 216), (246, 222), INK, 2.8, 20)
bezier((272, 222), (281, 216), (292, 217), (299, 224), INK, 2.8, 20)
bezier((221, 233), (227, 238), (235, 238), (241, 233), MID, 1.7, 16)
bezier((277, 233), (283, 238), (291, 238), (297, 233), MID, 1.7, 16)
disk(231, 234, 1.7, INK)
disk(287, 234, 1.7, INK)
bezier((258, 237), (256, 250), (252, 261), (258, 264), MID, 1.5, 18)
bezier((246, 277), (253, 281), (264, 281), (271, 276), MID, 1.7, 20)
# Fine cheek shading and collar
bezier((218, 258), (221, 264), (226, 266), (231, 265), LIGHT, 1.1, 12)
bezier((286, 265), (291, 266), (296, 263), (299, 258), LIGHT, 1.1, 12)
bezier((230, 373), (240, 391), (271, 391), (284, 372), MID, 1.7, 22)
bezier((237, 359), (246, 369), (268, 369), (279, 359), LIGHT, 1.5, 18)

# Minimal crown floating above the head, flanked by four-point stars.
line([(225, 102), (225, 81), (240, 94), (258, 68), (275, 94), (291, 81), (291, 102), (225, 102)], INK, 3.1)
line([(229, 108), (287, 108)], MID, 1.5)
for sx, sy, r in ((174, 129, 8), (341, 115, 7), (357, 159, 4)):
    line([(sx, sy-r), (sx, sy+r)], MID, 1.35)
    line([(sx-r, sy), (sx+r, sy)], MID, 1.35)
    line([(sx-r//2, sy-r//2), (sx+r//2, sy+r//2)], LIGHT, 0.8)

# Growth arc under the portrait sweeps up into an arrow at the right.
bezier((139, 426), (214, 461), (326, 456), (372, 405), MID, 2.8, 96)
bezier((372, 405), (397, 379), (403, 346), (403, 313), MID, 2.8, 64)
line([(390, 329), (403, 310), (416, 329)], INK, 3.4)

# Downsample by averaging 2x2 pixels for smooth antialiased illustration lines.
out = bytearray(SIZE * SIZE * 4)
for y in range(SIZE):
    for x in range(SIZE):
        samples = []
        for oy in (0, 1):
            for ox in (0, 1):
                i = (((y * 2 + oy) * W) + x * 2 + ox) * 4
                samples.append(pixels[i : i + 4])
        j = (y * SIZE + x) * 4
        for c in range(4):
            out[j + c] = sum(sample[c] for sample in samples) // 4

def png_chunk(kind: bytes, data: bytes) -> bytes:
    body = kind + data
    return struct.pack('!I', len(data)) + body + struct.pack('!I', zlib.crc32(body) & 0xFFFFFFFF)

png = b'\x89PNG\r\n\x1a\n'
png += png_chunk(b'IHDR', struct.pack('!2I5B', SIZE, SIZE, 8, 6, 0, 0, 0))
scanlines = b''.join(b'\x00' + out[y * SIZE * 4 : (y + 1) * SIZE * 4] for y in range(SIZE))
png += png_chunk(b'IDAT', zlib.compress(scanlines, 9)) + png_chunk(b'IEND', b'')
os.makedirs(os.path.join('assets', 'icon'), exist_ok=True)
with open(os.path.join('assets', 'icon', 'glowup_icon.png'), 'wb') as icon:
    icon.write(png)
print('Generated assets/icon/glowup_icon.png (512x512)')
