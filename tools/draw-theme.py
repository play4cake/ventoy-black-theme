#!/usr/bin/env python3
"""EN: Draws the small pictures of p4c-black (frames, selected line, scrollbar). Standard library only.
RU: Рисует мелкие картинки p4c-black (рамки, выбранная строка, полоса прокрутки). Только стандартная библиотека.
"""
import os
import struct
import zlib

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "p4c-black")


def png(name, w, h, pixel):
    raw = b"".join(b"\0" + b"".join(bytes(pixel(x, y)) for x in range(w)) for y in range(h))

    def chunk(kind, body):
        return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", zlib.crc32(kind + body))
    with open(os.path.join(OUT, name + ".png"), "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
                + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def rounded(size, radius, fill, edge, width):
    """EN: Colour of a point in a rounded square, smoothed with 8x8 samples.
    RU: Цвет точки в скруглённом квадрате, сглаживание по 8x8 точкам.
    """
    def inside(x, y, inset):
        low, high, r = inset, size - inset, max(radius - inset, 0)
        if not (low <= x <= high and low <= y <= high):
            return False
        dx = max(low + r - x, x - (high - r), 0)
        dy = max(low + r - y, y - (high - r), 0)
        return dx * dx + dy * dy <= r * r

    def pixel(px, py):
        total = [0.0] * 4
        for i in range(64):
            x, y = px + (i % 8 + .5) / 8, py + (i // 8 + .5) / 8
            c = fill if inside(x, y, width) else edge if inside(x, y, 0) else None
            if c:
                for k in range(3):
                    total[k] += c[k] * c[3]
                total[3] += c[3]
        if not total[3]:
            return (0, 0, 0, 0)
        return tuple(round(total[k] / total[3]) for k in range(3)) + (round(total[3] / 64),)
    return pixel


def box(name, corner, radius, fill, edge, width, middle=4):
    size = corner * 2 + middle
    pixel = rounded(size, radius, fill, edge, width)
    a, b = (0, corner), (corner, middle)
    c = (corner + middle, corner)
    for part, (xs, ys) in {"nw": (a, a), "n": (b, a), "ne": (c, a), "w": (a, b), "c": (b, b), "e": (c, b),
                           "sw": (a, c), "s": (b, c), "se": (c, c)}.items():
        png("%s_%s" % (name, part), xs[1], ys[1], lambda x, y: pixel(x + xs[0], y + ys[0]))


box("menu", 16, 14, (13, 11, 28, 150), (74, 63, 140, 255), 2)
line = rounded(36, 7, (92, 72, 190, 235), (124, 196, 255, 255), 1.5)
png("select_w", 8, 36, line)       # left, middle and right only: a top edge would push the text down · только лево, середина и право: верхний край сдвинул бы текст вниз
png("select_c", 4, 36, lambda x, y: line(x + 16, y))
png("select_e", 8, 36, lambda x, y: line(x + 28, y))
box("terminal_box", 16, 10, (13, 11, 28, 245), (124, 196, 255, 255), 2)
thumb = rounded(8, 4, (124, 196, 255, 255), (124, 196, 255, 255), 0)
png("slider_n", 8, 4, thumb)
png("slider_c", 8, 4, lambda x, y: (124, 196, 255, 255))
png("slider_s", 8, 4, lambda x, y: thumb(x, y + 4))
