#!/usr/bin/env python3
"""Make files/species_expansion/bw_pokegra.bin (a NARC), Black/White's animated battle sprites (BW_ANIMATED_SPRITES).

    make_bw_pokegra.py BW_POKEGRA_NARC OUT_NARC

BW_POKEGRA_NARC is Black/White's a/0/0/4 or, in its source, resource/pokegra/pokegra_wb.narc (read with
bw_pokegra.py). The archive written has, LZ-compressed, the members of this game's pokegra.narc, six per species
(species * 6): back female, back male, front female, front male, normal palette, shiny palette. A sprite member holds
the Black/White sprite's bitmap of parts, its cells and its animations in the format src/bw_sprite.inc reads; a
female member is empty when the species looks the same either way. The palettes are Black/White's.

Black/White draws each part of a sprite as its own quad, moved, turned and scaled by the animations, and so does
src/bw_sprite.inc. The sprite's origin (its feet) goes where this game's own sprite has its feet in its 80x80 picture
(bottom of its box, centred), so that the sprite heights (height.narc) and shadows still fit. Front sprites are shown
at their size and back sprites at twice it, as Black/White shows them in battle. Species without a sprite of their own
in this game (the forms and eggs) and Spinda (whose spots are drawn on this game's picture) keep this game's sprites.
"""
import os
import struct
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bw_pokegra as bw  # noqa: E402

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
PNG_DIRS = [os.path.join(ROOT, 'files', 'poketool', 'pokegra', 'pokegra'),
            os.path.join(ROOT, 'files', 'species_expansion', 'pokegra')]
LAST_SPECIES = 649
FRAME = 80
SPINDA = 327  # its spots are drawn on this game's picture, so it keeps that


def picture_box(species, facing, female):
    """Opaque box of frame 1 of this game's own sprite, or None."""
    for d in PNG_DIRS:
        base = os.path.join(d, '%04d' % species)
        if not os.path.isdir(base):
            continue
        for gender in (('female', 'male') if female else ('male', 'female')):
            path = os.path.join(base, gender, facing + '.png')
            if os.path.exists(path) and os.path.getsize(path):
                return Image.open(path).crop((0, 0, FRAME, FRAME)).point(lambda p: 255 if p else 0).getbbox()
    return None


def build_sprite(members, first, female, scale, box):
    s = bw.Sprite(members, first, female)
    # Black/White's origin (the feet) goes where this game's own sprite has its feet (bottom of the box, centred).
    # Back sprites are shown at twice their size around that point, as Black/White shows them.
    origin_x, origin_y = round((box[0] + box[2]) / 2), box[3]

    # Objects: where their pixels are in the sprite's bitmap (256 pixels wide, 2D-mapped tiles), position from the
    # cell's origin and flips. Drawn last to first.
    objs = []
    cells = []
    rows = 0
    for cell in s.cells:
        first_obj = len(objs)
        for a0, a1, a2 in reversed(cell):
            w, h = bw.SHAPES[(a0 >> 14, a1 >> 14)]
            y, x = bw.signed(a0 & 0xFF, 8), bw.signed(a1 & 0x1FF, 9)
            affine = a0 & 0x100
            if affine and a0 & 0x200:
                x, y = x + w // 2, y + h // 2
            flags = 0 if affine else (1 if a1 & 0x1000 else 0) | (2 if a1 & 0x2000 else 0)
            tile = a2 & 0x3FF
            col, row = tile % 32 * 8, tile // 32 * 8
            rows = max(rows, min(row + h, 128))
            objs.append(struct.pack('<hhBBBBHH', x, y, w, h, flags, 0, col, row))
        cells.append(struct.pack('<HH', first_obj, len(objs) - first_obj))
    pixels = bytearray()
    for j in range(rows):
        for i in range(0, 256, 2):
            pixels.append(s.pixel(i, j) | s.pixel(i + 1, j) << 4)

    seqs = []
    frames = []
    for seq in s.cell_anims_timed:
        seqs.append(struct.pack('<HHHH', len(frames), len(seq), sum(d for d, _e in seq) or 1, 0))
        for duration, (cell, rot, sx, sy, tx, ty) in seq:
            frames.append(struct.pack('<HHHhhhh', cell, max(duration, 1), rot, sx, sy, tx, ty))

    multi_cells = []
    nodes = []
    for mc in s.multi_cells:
        multi_cells.append(struct.pack('<HH', len(nodes), len(mc)))
        for anim, x, y, _flags in reversed(mc):
            nodes.append(struct.pack('<Hhhh', anim, x, y, 0))
    multi_frames = [struct.pack('<HH', mc, max(d, 1)) for d, (mc, *_rest) in s.multi_anims_timed[0]]

    blocks = [objs, cells, seqs, frames, multi_cells, nodes, multi_frames]
    header_size = 0x38  # struct BwSpriteHeader
    offsets = []
    body = b''
    for block in blocks:
        offsets.append(header_size + len(body))
        body += b''.join(block)
    offsets.append(header_size + len(body))
    body += bytes(pixels)
    # Scale in sixteenths; the bitmap's height in rows of tiles.
    header = struct.pack('<hhBBBB', origin_x, origin_y, scale * 16, origin_x, origin_y, rows // 8)
    header += struct.pack('<8H', *([len(b) for b in blocks] + [0]))
    header += struct.pack('<8I', *offsets)
    assert len(header) == header_size
    data = header + body
    return data + b'\0' * (-len(data) % 4)


def lz10(data):
    """LZ77 type 0x10, as MI_UncompressLZ8 reads it."""
    out = bytearray(struct.pack('<I', len(data) << 8 | 0x10))
    heads = {}
    i = 0
    n = len(data)
    while i < n:
        flag_at = len(out)
        out.append(0)
        for bit in range(8):
            if i >= n:
                break
            best_len, best_disp = 0, 0
            for j in reversed(heads.get(data[i:i + 3], [])[-32:]):
                if i - j > 0x1000:
                    break
                length = 0
                while length < 18 and i + length < n and data[j + length] == data[i + length]:
                    length += 1
                if length > best_len:
                    best_len, best_disp = length, i - j
                    if length == 18:
                        break
            if best_len >= 3:
                out[flag_at] |= 0x80 >> bit
                d = best_disp - 1
                out += bytes([(best_len - 3) << 4 | d >> 8, d & 0xFF])
                step = best_len
            else:
                out.append(data[i])
                step = 1
            for k in range(i, i + step):
                heads.setdefault(data[k:k + 3], []).append(k)
            i += step
    return bytes(out) + b'\0' * (-len(out) % 4)


def write_narc(path, files):
    fat = b''
    img = b''
    for f in files:
        start = len(img)
        img += f
        fat += struct.pack('<II', start, len(img))
        img += b'\xff' * (-len(img) % 4)
    btaf = b'BTAF' + struct.pack('<IHH', 12 + len(fat), len(files), 0) + fat
    btnf = b'BTNF' + struct.pack('<IIHH', 16, 4, 0, 1)
    gmif = b'GMIF' + struct.pack('<I', 8 + len(img)) + img
    total = 16 + len(btaf) + len(btnf) + len(gmif)
    open(path, 'wb').write(b'NARC' + struct.pack('<HHIHH', 0xFFFE, 0x0100, total, 16, 3) + btaf + btnf + gmif)


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    members = bw.narc_members(open(sys.argv[1], 'rb').read())
    files = [b''] * 6  # species 0
    for species in range(1, LAST_SPECIES + 1):
        first = species * bw.MEMBERS_PER_SPECIES
        out = []
        for facing, set_first, scale in (('back', bw.BACK, 2), ('front', bw.FRONT, 1)):
            for female in (True, False):
                has_female = len(members[first + set_first + bw.F_CHAR_BITMAP]) > 0
                box = picture_box(species, facing, female)
                if species == SPINDA or box is None or (female and not has_female):
                    out.append(b'')
                else:
                    out.append(build_sprite(members, first + set_first, female, scale, box))
        if species == SPINDA or not any(out):
            out += [b'', b'']
        else:
            out += [bw.decompress(members[first + bw.NORMAL_PAL]), bw.decompress(members[first + bw.SHINY_PAL])]
        files += out
    write_narc(sys.argv[2], [lz10(f) if f else f for f in files])
    print('wrote %s: %d members, %d bytes' % (sys.argv[2], len(files), os.path.getsize(sys.argv[2])))


if __name__ == '__main__':
    main()
