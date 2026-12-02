#!/usr/bin/env python3
"""Make Professor Oak's intro Pokémon sprite from a battle sprite (OAK_INTRO_VICTINI).

    make_oak_intro_sprite.py FRONT.PNG INTRO_DIR OUT_DIR

The intro's Marill (files/demo/intro/intro/intro_00000063.NCLR, _64.NCGR and _65.NCER) has two poses, cells 0 and
1, and the Poké Ball in cell 2. This writes copies where both poses are the two 80x80 frames of FRONT.PNG (a 160x80,
16-colour battle sprite) and the ball is kept. Palette 0 becomes the sprite's palette; palette 1, the ball's, is
kept. The new pose stands where Marill's normal pose stood (same feet line and centre), so the intro's animation
(intro_00000066.NANR, unchanged) still lines up.
"""
import math
import struct
import sys
from pathlib import Path

from PIL import Image

FRAME = 80
# One 80x80 picture as six objects: (x, y, width, height, shape, size) from its top-left corner.
LAYOUT = [
    (0, 0, 64, 64, 0, 3),
    (64, 0, 16, 32, 2, 2),
    (64, 32, 16, 32, 2, 2),
    (0, 64, 32, 16, 1, 2),
    (32, 64, 32, 16, 1, 2),
    (64, 64, 16, 16, 0, 1),
]
SHAPES = {(0, 0): (8, 8), (0, 1): (16, 16), (0, 2): (32, 32), (0, 3): (64, 64), (1, 0): (16, 8), (1, 1): (32, 8),
          (1, 2): (32, 16), (1, 3): (64, 32), (2, 0): (8, 16), (2, 1): (8, 32), (2, 2): (16, 32), (2, 3): (32, 64)}


def read_cells(ncer):
    count, attr, off = struct.unpack_from('<HHI', ncer, 0x18)
    assert attr == 1, 'expected cells with bounding boxes'
    base = 0x18 + off
    oams = base + count * 16
    cells = []
    for i in range(count):
        n, _cattr, oo = struct.unpack_from('<HHI', ncer, base + i * 16)
        cells.append([struct.unpack_from('<HHH', ncer, oams + oo + j * 6) for j in range(n)])
    return cells, oams


def signed(v, bits):
    return v - (1 << bits) if v >= 1 << (bits - 1) else v


def cell_pixels(cell, tiles):
    """Opaque pixel positions of a cell, relative to its origin."""
    pts = []
    for a0, a1, a2 in cell:
        y, x = signed(a0 & 0xFF, 8), signed(a1 & 0x1FF, 9)
        w, h = SHAPES[(a0 >> 14, a1 >> 14)]
        t = a2 & 0x3FF
        for ty in range(h // 8):
            for tx in range(w // 8):
                td = tiles[(t + ty * (w // 8) + tx) * 32:][:32]
                for py in range(8):
                    for px in range(8):
                        b = td[py * 4 + px // 2]
                        if (b >> 4 if px & 1 else b & 15):
                            pts.append((x + tx * 8 + px, y + ty * 8 + py))
    return pts


def frame_tiles(img, fx):
    """4bpp tiles of one 80x80 frame, in LAYOUT order (1D mapping)."""
    out = bytearray()
    for x0, y0, w, h, _s, _z in LAYOUT:
        for ty in range(h // 8):
            for tx in range(w // 8):
                for py in range(8):
                    for px in range(0, 8, 2):
                        lo = img.getpixel((fx + x0 + tx * 8 + px, y0 + ty * 8 + py)) & 15
                        hi = img.getpixel((fx + x0 + tx * 8 + px + 1, y0 + ty * 8 + py)) & 15
                        out.append(lo | hi << 4)
    return bytes(out)


def main():
    front, intro, out = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])
    out.mkdir(parents=True, exist_ok=True)
    nclr = bytearray((intro / 'intro_00000063.NCLR').read_bytes())
    ncgr = (intro / 'intro_00000064.NCGR').read_bytes()
    ncer = (intro / 'intro_00000065.NCER').read_bytes()
    tiles = ncgr[0x30:]
    cells, oam_start = read_cells(ncer)

    img = Image.open(front)
    assert img.mode == 'P' and img.size == (2 * FRAME, FRAME), 'expected a 160x80 paletted battle sprite'

    # Where Marill's normal pose (cell 0) stands: its feet line and horizontal centre.
    pts = cell_pixels(cells[0], tiles)
    feet = max(y for _x, y in pts)
    centre = (min(x for x, _y in pts) + max(x for x, _y in pts)) / 2
    opaque = [(x, y) for y in range(FRAME) for x in range(FRAME) if img.getpixel((x, y)) & 15]
    left = round(centre - (min(x for x, _y in opaque) + max(x for x, _y in opaque)) / 2)
    top = feet - max(y for _x, y in opaque)

    # Tiles: frame 0, frame 1, then the ball's.
    ball = cells[2]
    ball_tiles = b''.join(tiles[(a2 & 0x3FF) * 32:][:32 * 4] for _a0, _a1, a2 in ball)  # one 16x16 object
    assert len(ball) == 1 and SHAPES[(ball[0][0] >> 14, ball[0][1] >> 14)] == (16, 16)
    per_frame = sum(w * h // 64 for _x, _y, w, h, _s, _z in LAYOUT)
    new_tiles = frame_tiles(img, 0) + frame_tiles(img, FRAME) + ball_tiles

    a0_keep = cells[0][0][0] & 0x3F00  # mode bits besides y and shape
    a1_keep = cells[0][0][1] & 0x3E00
    a2_keep = cells[0][0][2] & 0x0C00

    def pose(first_tile):
        return [((a0_keep | (s << 14) | ((top + y) & 0xFF)),
                 (a1_keep | (z << 14) | ((left + x) & 0x1FF)),
                 (a2_keep | (first_tile + sum(ww * hh // 64 for _a, _b, ww, hh, _c, _d in LAYOUT[:i]))))
                for i, (x, y, _w, _h, s, z) in enumerate(LAYOUT)]

    a0, a1, a2 = ball[0]
    new_cells = [pose(0), pose(per_frame), [(a0, a1, (a2 & ~0x3FF) | (2 * per_frame))]]

    # NCER: the cells block rebuilt, the blocks after it (labels, extension) kept.
    kbec_size = struct.unpack_from('<I', ncer, 0x14)[0]
    rest = ncer[0x10 + kbec_size:]
    head = bytearray(ncer[0x18:0x30])
    cell_rows = b''
    oam_rows = b''
    for cell in new_cells:
        xs, ys = [], []
        for c0, c1, _c2 in cell:
            w, h = SHAPES[(c0 >> 14, c1 >> 14)]
            x, y = signed(c1 & 0x1FF, 9), signed(c0 & 0xFF, 8)
            xs += [x, x + w]
            ys += [y, y + h]
        radius = math.ceil(max(math.hypot(x, y) for x in (min(xs), max(xs)) for y in (min(ys), max(ys))) / 4)
        cattr = 0x800 | radius
        cell_rows += struct.pack('<HHIhhhh', len(cell), cattr, len(oam_rows),
                                 max(xs) - 1, max(ys) - 1, min(xs), min(ys))
        oam_rows += b''.join(struct.pack('<HHH', *o) for o in cell)
    body = bytes(head) + cell_rows + oam_rows
    body += b'\0' * (-len(body) % 4)
    kbec = b'KBEC' + struct.pack('<I', len(body) + 8) + body
    total = 0x10 + len(kbec) + len(rest)
    (out / 'intro_00000065.NCER').write_bytes(ncer[:8] + struct.pack('<I', total) + ncer[12:16] + kbec + rest)

    # NCGR: same header, new tile data.
    hdr = bytearray(ncgr[:0x30])
    struct.pack_into('<I', hdr, 0x08, 0x30 + len(new_tiles))
    struct.pack_into('<I', hdr, 0x14, 0x20 + len(new_tiles))
    struct.pack_into('<I', hdr, 0x28, len(new_tiles))
    (out / 'intro_00000064.NCGR').write_bytes(bytes(hdr) + new_tiles)

    # NCLR: palette 0 from the sprite.
    pal = img.getpalette()[:48]
    for i in range(16):
        r, g, b = pal[3 * i:3 * i + 3]
        struct.pack_into('<H', nclr, 0x28 + 2 * i, (r >> 3) | (g >> 3) << 5 | (b >> 3) << 10)
    (out / 'intro_00000063.NCLR').write_bytes(bytes(nclr))


if __name__ == '__main__':
    main()
