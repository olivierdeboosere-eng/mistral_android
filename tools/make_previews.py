"""Genere docs/sprites.png et docs/levels.png (PNG purs, sans dependance)."""

import struct
import sys
import zlib
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import make_levels

ROOT = Path(__file__).resolve().parent.parent

PAL = [
    (0, 0, 0), (255, 255, 255), (255, 0, 0), (0, 255, 0),
    (0, 0, 255), (255, 255, 0), (0, 255, 255), (255, 0, 255),
    (128, 128, 128), (192, 192, 192), (128, 0, 0), (0, 128, 0),
    (0, 0, 128), (128, 128, 0), (0, 128, 128), (128, 0, 128),
]

PATTERNS = {
    "brick": [
        "22222222", "22222222", "22222222", "20000002",
        "22222222", "22222222", "02000200", "22222222",
    ],
    "cell": [
        "   5    ", "  555   ", " 55555  ", "55555555",
        "55555555", " 55555  ", "  555   ", "   5    ",
    ],
    "portal": [
        "33333333", "36777763", "36777763", "36777763",
        "36777763", "36777763", "36777763", "33333333",
    ],
    "enemy1": [
        " 77777  ", " 71117  ", " 77777  ", " 73337  ",
        "77777777", " 77777  ", " 72 27  ", " 7   7  ",
    ],
    "enemy2": [
        " 77777  ", " 71117  ", " 77777  ", " 73337  ",
        "77777777", " 77777  ", " 27 72  ", " 7   7  ",
    ],
    "player1": [
        " 111111 ", " 141141 ", " 111111 ", " 133331 ",
        " 111111 ", " 111111 ", "61111116", "61111116",
        " 111111 ", " 111111 ", " 111111 ", " 111111 ",
        " 111111 ", " 111111 ", " 112211 ", " 112211 ",
    ],
    "player2": [
        " 111111 ", " 141141 ", " 111111 ", " 133331 ",
        " 111111 ", " 111111 ", "61111116", "61111116",
        " 111111 ", " 111111 ", " 111111 ", " 111111 ",
        " 111111 ", " 111111 ", " 111111 ", " 1  1   ",
    ],
}


def write_png(path, w, h, pixels):
    raw = b"".join(
        b"\x00" + b"".join(struct.pack("BBB", *p) for p in row) for row in pixels
    )

    def chunk(tag, data):
        return (
            struct.pack(">I", len(data))
            + tag
            + data
            + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
        )

    png = (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
        + chunk(b"IDAT", zlib.compress(raw))
        + chunk(b"IEND", b"")
    )
    path.write_bytes(png)


def blank(w, h):
    return [[PAL[0]] * w for _ in range(h)]


def blit(img, rows, x0, y0, scale):
    for j, row in enumerate(rows):
        for i, ch in enumerate(row):
            if ch != " ":
                c = PAL[int(ch)]
                for dy in range(scale):
                    for dx in range(scale):
                        img[y0 + j * scale + dy][x0 + i * scale + dx] = c


def sprites_png():
    s = 8
    w = 4 * (8 * s + 2 * s)
    h = 16 * s + 2 * s + 8 * s + 4 * s
    img = blank(w, h)
    x = s
    for name in ("player1", "player2", "enemy1", "enemy2"):
        blit(img, PATTERNS[name], x, s, s)
        x += 8 * s + 2 * s
    x = s
    for name in ("brick", "cell", "portal"):
        blit(img, PATTERNS[name], x, 16 * s + 3 * s, s)
        x += 8 * s + 2 * s
    out = ROOT / "docs" / "sprites.png"
    out.parent.mkdir(exist_ok=True)
    write_png(out, w, h, img)
    print(out)


def levels_png():
    w, h = 320, 200 * len(make_levels.LEVELS)
    img = blank(w, h)
    for n, fn in enumerate(make_levels.LEVELS):
        g = fn()
        for ty, row in enumerate(g):
            for tx, ch in enumerate(row):
                x, y = tx * 8, n * 200 + ty * 8
                if ch == "#":
                    blit(img, PATTERNS["brick"], x, y, 1)
                elif ch == "o":
                    blit(img, PATTERNS["cell"], x, y, 1)
                elif ch == "X":
                    blit(img, PATTERNS["portal"], x, y, 1)
                elif ch == "E":
                    blit(img, PATTERNS["enemy1"], x, y, 1)
                elif ch == "S":
                    for j in range(8):
                        for i in range(8):
                            img[y + j][x + i] = PAL[1]
    out = ROOT / "docs" / "levels.png"
    out.parent.mkdir(exist_ok=True)
    write_png(out, w, h, img)
    print(out)


if __name__ == "__main__":
    sprites_png()
    levels_png()
