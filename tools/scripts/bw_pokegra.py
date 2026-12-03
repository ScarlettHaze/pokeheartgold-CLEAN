"""Black/White's Pokémon sprites (pokegra_wb.narc, a/0/0/4): reading the archive and putting a sprite together.

The archive has 20 members per species (National Dex number * 20): the front then the back, each as male and female
character data (tiles, then a 256x128 bitmap of the parts), cells, cell animations, multi-cells and multi-cell
animations; then the normal and shiny palettes. Black/White draws a Pokémon as parts that its animations move.
"""
import math
import struct

MEMBERS_PER_SPECIES = 20
FRONT, BACK = 0, 9  # first member of the front and back sets
NORMAL_PAL, SHINY_PAL = 18, 19
M_CHAR_BITMAP, F_CHAR_BITMAP, CELLS, CELL_ANIM, MULTI_CELLS, MULTI_CELL_ANIM = 2, 3, 4, 5, 6, 7
SHAPES = {(0, 0): (8, 8), (0, 1): (16, 16), (0, 2): (32, 32), (0, 3): (64, 64), (1, 0): (16, 8), (1, 1): (32, 8),
          (1, 2): (32, 16), (1, 3): (64, 32), (2, 0): (8, 16), (2, 1): (8, 32), (2, 2): (16, 32), (2, 3): (32, 64)}


def narc_members(data):
    off = struct.unpack_from('<H', data, 12)[0]
    btaf_size, count = struct.unpack_from('<II', data, off + 4)
    fat = [struct.unpack_from('<II', data, off + 12 + 8 * i) for i in range(count)]
    btnf = off + btaf_size
    base = btnf + struct.unpack_from('<I', data, btnf + 4)[0] + 8
    return [data[base + s:base + e] for s, e in fat]


def decompress(data):
    """LZ77 types 0x10 and 0x11, as Black/White stores most members; anything else is returned as is."""
    if not data or data[0] not in (0x10, 0x11):
        return data
    size = struct.unpack_from('<I', data, 0)[0] >> 8
    out = bytearray()
    i = 4
    while len(out) < size:
        flags = data[i]
        i += 1
        for bit in range(8):
            if len(out) >= size:
                break
            if not flags & (0x80 >> bit):
                out.append(data[i])
                i += 1
                continue
            if data[0] == 0x10:
                n, disp = (data[i] >> 4) + 3, ((data[i] & 15) << 8 | data[i + 1]) + 1
                i += 2
            elif data[i] >> 4 == 0:
                n = ((data[i] & 15) << 4 | data[i + 1] >> 4) + 0x11
                disp = ((data[i + 1] & 15) << 8 | data[i + 2]) + 1
                i += 3
            elif data[i] >> 4 == 1:
                n = ((data[i] & 15) << 12 | data[i + 1] << 4 | data[i + 2] >> 4) + 0x111
                disp = ((data[i + 2] & 15) << 8 | data[i + 3]) + 1
                i += 4
            else:
                n, disp = (data[i] >> 4) + 1, ((data[i] & 15) << 8 | data[i + 1]) + 1
                i += 2
            for _ in range(n):
                out.append(out[-disp])
    return bytes(out)


def signed(v, bits):
    return v - (1 << bits) if v >= 1 << (bits - 1) else v


def read_animations(data, timed=False):
    """NANR/NMAR: per sequence, per frame, (index, rotation, x scale, y scale, x offset, y offset), or with timed
    (frames shown, that tuple)."""
    count, _frames, seq_off, frame_off, elem_off = struct.unpack_from('<HHIII', data, 0x18)
    seqs = []
    for s in range(count):
        n, _start, kind, _mode, first = struct.unpack_from('<HHIII', data, 0x18 + seq_off + 16 * s)
        frames = []
        for j in range(n):
            pos, time = struct.unpack_from('<IH', data, 0x18 + frame_off + first + 8 * j)
            p = 0x18 + elem_off + pos
            if kind & 0xFFFF == 0:
                frames.append((struct.unpack_from('<H', data, p)[0], 0, 0x1000, 0x1000, 0, 0))
            elif kind & 0xFFFF == 1:
                frames.append(struct.unpack_from('<HHiihh', data, p))
            else:
                idx, _pad, x, y = struct.unpack_from('<HHhh', data, p)
                frames.append((idx, 0, 0x1000, 0x1000, x, y))
            if timed:
                frames[-1] = (time, frames[-1])
        seqs.append(frames)
    return seqs


class Sprite:
    """One facing of a species: its parts, how they are put together, and its animations."""

    def __init__(self, members, first, female):
        bitmap = decompress(members[first + (F_CHAR_BITMAP if female else M_CHAR_BITMAP)])
        tiles_high, tiles_wide = struct.unpack_from('<HH', bitmap, 0x18)
        self.width = tiles_wide * 8
        self.bitmap = bitmap[0x30:]
        cells = decompress(members[first + CELLS])
        count, attr, off = struct.unpack_from('<HHI', cells, 0x18)
        base = 0x18 + off
        size = 16 if attr == 1 else 8
        oams = base + count * size
        self.cells = []
        for i in range(count):
            n, _attr, at = struct.unpack_from('<HHI', cells, base + i * size)
            self.cells.append([struct.unpack_from('<HHH', cells, oams + at + 6 * j) for j in range(n)])
        self.cell_anims = read_animations(decompress(members[first + CELL_ANIM]))
        self.multi_anims = read_animations(decompress(members[first + MULTI_CELL_ANIM]))
        self.cell_anims_timed = read_animations(decompress(members[first + CELL_ANIM]), True)
        self.multi_anims_timed = read_animations(decompress(members[first + MULTI_CELL_ANIM]), True)
        multi = decompress(members[first + MULTI_CELLS])
        count, _pad, cell_off, node_off = struct.unpack_from('<HHII', multi, 0x18)
        self.multi_cells = []
        for i in range(count):
            n, _anims, at = struct.unpack_from('<HHI', multi, 0x18 + cell_off + 8 * i)
            self.multi_cells.append([struct.unpack_from('<Hhhh', multi, 0x18 + node_off + at + 8 * k)
                                     for k in range(n)])

    def pixel(self, x, y):
        i = (y * self.width + x) // 2
        if x >= self.width or i >= len(self.bitmap):  # an object reaching past the bitmap
            return 0
        b = self.bitmap[i]
        return b >> 4 if x & 1 else b & 15

    def first_multi_cell(self):
        return self.multi_anims[0][0][0]

    def length(self, multi_cell):
        return max(len(self.cell_anims[node[0]]) for node in self.multi_cells[multi_cell])

    def render(self, multi_cell, frame):
        """{(x, y): colour} of the pose, around the multi-cell's origin. The first node and object are on top."""
        out = {}
        for anim, nx, ny, _flags in reversed(self.multi_cells[multi_cell]):
            seq = self.cell_anims[anim]
            cell, rot, sx, sy, tx, ty = seq[min(frame, len(seq) - 1)]
            angle = rot / 65536 * 2 * math.pi
            cos, sin = math.cos(angle), math.sin(angle)
            sx, sy = sx / 4096, sy / 4096
            for a0, a1, a2 in reversed(self.cells[cell]):
                w, h = SHAPES[(a0 >> 14, a1 >> 14)]
                y, x = signed(a0 & 0xFF, 8), signed(a1 & 0x1FF, 9)
                affine = a0 & 0x100
                if affine and a0 & 0x200:  # double size: the position is that of the doubled area
                    x, y = x + w // 2, y + h // 2
                hflip = not affine and a1 & 0x1000
                vflip = not affine and a1 & 0x2000
                tile = a2 & 0x3FF
                col, row = tile % 32 * 8, tile // 32 * 8  # 2D mapping in the 256x128 bitmap
                # Where the object lands: transform its corners, then sample each pixel of that box back.
                corners = []
                for cx, cy in ((x, y), (x + w, y), (x, y + h), (x + w, y + h)):
                    u, v = cx * sx, cy * sy
                    corners.append((cos * u - sin * v + nx + tx, sin * u + cos * v + ny + ty))
                for py in range(math.floor(min(c[1] for c in corners)), math.ceil(max(c[1] for c in corners))):
                    for px in range(math.floor(min(c[0] for c in corners)), math.ceil(max(c[0] for c in corners))):
                        gx, gy = px + 0.5 - nx - tx, py + 0.5 - ny - ty
                        u = (cos * gx + sin * gy) / sx
                        v = (-sin * gx + cos * gy) / sy
                        i, j = math.floor(u - x), math.floor(v - y)
                        if not (0 <= i < w and 0 <= j < h):
                            continue
                        if hflip:
                            i = w - 1 - i
                        if vflip:
                            j = h - 1 - j
                        c = self.pixel(col + i, row + j)
                        if c:
                            out[(px, py)] = c
        return out


