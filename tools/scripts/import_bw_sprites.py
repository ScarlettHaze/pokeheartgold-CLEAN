#!/usr/bin/env python3
"""Use Black/White's own front sprites and palettes for the new species (EXPANDED_SPECIES).

    import_bw_sprites.py BW_POKEGRA_NARC [SPECIES_JSON]

BW_POKEGRA_NARC is Black/White's a/0/0/4 or, in its source, resource/pokegra/pokegra_wb.narc: 20 members per
species (National Dex number * 20): the front then the back as male and female character data (tiles and a
256x128 bitmap), cells, cell animations, multi-cells and multi-cell animations, then the normal and shiny palettes.
Black/White draws a Pokémon as parts that its animations move; HeartGold draws one 80x80 picture in two frames.

For each new species in SPECIES_JSON (files/species_expansion/species.json) this puts the parts together the way
Black/White shows them at the start of the Pokémon's animation (frame 1) and in the pose of that animation that
differs most from it while fitting in 80x80 with it (frame 2), and writes them as files/species_expansion/pokegra/<id>/{male,female}/front.png, standing where
the current sprite (hg-engine's) stands: same feet line and centre, so sprite heights and shadows still fit. The
species' palettes become Black/White's (front.png holds the normal one and back.png the shiny one). Black/White's
back sprites are drawn at the front sprites' size and shown at twice that in battle, which is too big for 80x80,
so the back sprites stay hg-engine's, recoloured to the new palettes.

A species whose pose doesn't fit in 80x80 keeps all of hg-engine's sprites; the script lists them.

With --fronts-only, run again on sprites it has already made, it only makes the front sprites again (standing where
they stand now) and leaves the back sprites as they are.
"""
import json
import math
import os
import struct
import sys

from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
POKEGRA = os.path.join(ROOT, 'files', 'species_expansion', 'pokegra')
FRAME = 80
MEMBERS_PER_SPECIES = 20
FRONT, BACK = 0, 9  # first member of the front and back sets
M_CHAR_BITMAP, F_CHAR_BITMAP, CELLS, CELL_ANIM, MULTI_CELLS, MULTI_CELL_ANIM = 2, 3, 4, 5, 6, 7
NORMAL_PAL, SHINY_PAL = 18, 19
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


def read_animations(data, times=None):
    """NANR/NMAR: per sequence, per frame, (index, rotation, x scale, y scale, x offset, y offset). With times (a
    list), appends to it each sequence's frame durations (in frames of the game)."""
    count, _frames, seq_off, frame_off, elem_off = struct.unpack_from('<HHIII', data, 0x18)
    seqs = []
    for s in range(count):
        n, _start, kind, _mode, first = struct.unpack_from('<HHIII', data, 0x18 + seq_off + 16 * s)
        frames = []
        durations = []
        for j in range(n):
            pos, time = struct.unpack_from('<IH', data, 0x18 + frame_off + first + 8 * j)
            durations.append(max(time, 1))
            p = 0x18 + elem_off + pos
            if kind & 0xFFFF == 0:
                frames.append((struct.unpack_from('<H', data, p)[0], 0, 0x1000, 0x1000, 0, 0))
            elif kind & 0xFFFF == 1:
                frames.append(struct.unpack_from('<HHiihh', data, p))
            else:
                idx, _pad, x, y = struct.unpack_from('<HHhh', data, p)
                frames.append((idx, 0, 0x1000, 0x1000, x, y))
        seqs.append(frames)
        if times is not None:
            times.append(durations)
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
        self.cell_times = []
        self.multi_times = []
        self.cell_anims = read_animations(decompress(members[first + CELL_ANIM]), self.cell_times)
        self.multi_anims = read_animations(decompress(members[first + MULTI_CELL_ANIM]), self.multi_times)
        multi = decompress(members[first + MULTI_CELLS])
        count, _pad, cell_off, node_off = struct.unpack_from('<HHII', multi, 0x18)
        self.multi_cells = []
        for i in range(count):
            n, _anims, at = struct.unpack_from('<HHI', multi, 0x18 + cell_off + 8 * i)
            self.multi_cells.append([struct.unpack_from('<Hhhh', multi, 0x18 + node_off + at + 8 * k)
                                     for k in range(n)])

    def pixel(self, x, y):
        b = self.bitmap[(y * self.width + x) // 2]
        return b >> 4 if x & 1 else b & 15

    def first_multi_cell(self):
        return self.multi_anims[0][0][0]

    def length(self, multi_cell):
        return max(len(self.cell_anims[node[0]]) for node in self.multi_cells[multi_cell])

    def duration(self):
        """Frames of the game the animation (the multi-cell animation's first sequence) lasts."""
        return sum(self.multi_times[0])

    def pose_at(self, time):
        """The pose time frames into the animation, as the game plays it: (multi-cell, frame of the multi-cell
        animation, frame of each of the multi-cell's nodes' animations). The multi-cell animation moves, turns and
        scales the whole Pokémon; each node's animation runs on its own timing all along."""
        time %= self.duration()
        k, t = 0, time
        while k < len(self.multi_times[0]) - 1 and t >= self.multi_times[0][k]:
            t -= self.multi_times[0][k]
            k += 1
        multi_cell = self.multi_anims[0][k][0]
        frames = []
        for anim, _x, _y, _flags in self.multi_cells[multi_cell]:
            durations = self.cell_times[anim]
            t = time % sum(durations)
            j = 0
            while j < len(durations) - 1 and t >= durations[j]:
                t -= durations[j]
                j += 1
            frames.append(j)
        return multi_cell, k, tuple(frames)

    def render_at(self, time, rigid=False):
        multi_cell, k, frames = self.pose_at(time)
        return self.render(multi_cell, frames, self.multi_anims[0][k][1:], rigid)

    def turn_at(self, time):
        """How far the pose time frames in turns or stretches any part (0 when every part only moves): the largest
        angle in turns, or change of scale."""
        multi_cell, k, frames = self.pose_at(time)
        transforms = [self.multi_anims[0][k][1:4]]
        for n, (anim, _x, _y, _flags) in enumerate(self.multi_cells[multi_cell]):
            seq = self.cell_anims[anim]
            transforms.append(seq[min(frames[n], len(seq) - 1)][1:4])
        worst = 0
        for rot, sx, sy in transforms:
            turn = (rot & 0xFFFF) / 65536
            worst = max(worst, min(turn, 1 - turn), abs(abs(sx) / 4096 - 1), abs(abs(sy) / 4096 - 1))
        return worst

    def render(self, multi_cell, frame, whole=(0, 0x1000, 0x1000, 0, 0), rigid=False):
        """{(x, y): colour} of the pose, around the multi-cell's origin. The first node and object are on top.
        frame is the frame of every node's animation, or a tuple of one frame per node; whole is the rotation,
        scales and offsets of the whole Pokémon (the multi-cell animation's). rigid leaves out every turn and
        stretch (keeping flips and moves), so the pixels are drawn as they are."""
        def affine(rot, sx, sy, tx, ty):
            if rigid:
                return (-1 if sx < 0 else 1, 0, 0, -1 if sy < 0 else 1, round(tx), round(ty))
            angle = rot / 65536 * 2 * math.pi
            cos, sin = math.cos(angle), math.sin(angle)
            sx, sy = sx / 4096, sy / 4096
            return (cos * sx, -sin * sy, sin * sx, cos * sy, tx, ty)

        def concat(m, n):  # m after n
            a, b, c, d, e, f = m
            p, q, r, s_, t, u = n
            return (a * p + b * r, a * q + b * s_, c * p + d * r, c * q + d * s_, a * t + b * u + e, c * t + d * u + f)

        outer = affine(*whole)
        out = {}
        nodes = self.multi_cells[multi_cell]
        for n in reversed(range(len(nodes))):
            anim, nx, ny, _flags = nodes[n]
            seq = self.cell_anims[anim]
            f = frame[n] if isinstance(frame, tuple) else frame
            cell, rot, sx, sy, tx, ty = seq[min(f, len(seq) - 1)]
            m = concat(outer, affine(rot, sx, sy, nx + tx, ny + ty))
            det = m[0] * m[3] - m[1] * m[2]
            if abs(det) < 1e-9:  # a part shrunk away
                continue
            inv = (m[3] / det, -m[1] / det, -m[2] / det, m[0] / det)
            for a0, a1, a2 in reversed(self.cells[cell]):
                w, h = SHAPES[(a0 >> 14, a1 >> 14)]
                y, x = signed(a0 & 0xFF, 8), signed(a1 & 0x1FF, 9)
                aff = a0 & 0x100
                if aff and a0 & 0x200:  # double size: the position is that of the doubled area
                    x, y = x + w // 2, y + h // 2
                hflip = not aff and a1 & 0x1000
                vflip = not aff and a1 & 0x2000
                tile = a2 & 0x3FF
                col, row = tile % 32 * 8, tile // 32 * 8  # 2D mapping in the 256x128 bitmap
                # Where the object lands: transform its corners, then sample each pixel of that box back.
                corners = [(m[0] * cx + m[1] * cy + m[4], m[2] * cx + m[3] * cy + m[5])
                           for cx, cy in ((x, y), (x + w, y), (x, y + h), (x + w, y + h))]
                for py in range(math.floor(min(c[1] for c in corners)), math.ceil(max(c[1] for c in corners))):
                    for px in range(math.floor(min(c[0] for c in corners)), math.ceil(max(c[0] for c in corners))):
                        gx, gy = px + 0.5 - m[4], py + 0.5 - m[5]
                        u = inv[0] * gx + inv[1] * gy
                        v = inv[2] * gx + inv[3] * gy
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


def read_palette(data):
    data = decompress(data)
    colours = [struct.unpack_from('<H', data, 0x28 + 2 * i)[0] for i in range(16)]
    return [(c & 31) << 3 | (c & 31) >> 2 for c in colours], [(c >> 5 & 31) << 3 | (c >> 5 & 31) >> 2 for c in colours], \
        [(c >> 10 & 31) << 3 | (c >> 10 & 31) >> 2 for c in colours]


def flat(palette):
    r, g, b = palette
    return [v for i in range(16) for v in (r[i], g[i], b[i])]


def opaque_box(img, x0):
    box = img.crop((x0, 0, x0 + FRAME, FRAME)).point(lambda p: 255 if p else 0).getbbox()
    return box


def pieces(pose):
    """How many separate pieces (of 8 or more pixels, touching corners counting) the pose is in."""
    left, count = set(pose), 0
    while left:
        stack, size = [left.pop()], 0
        while stack:
            x, y = stack.pop()
            size += 1
            for dx in (-1, 0, 1):
                for dy in (-1, 0, 1):
                    if (x + dx, y + dy) in left:
                        left.remove((x + dx, y + dy))
                        stack.append((x + dx, y + dy))
        count += size >= 8
    return count


def fits(points):
    xs = [x for x, _y in points]
    ys = [y for _x, y in points]
    return max(xs) - min(xs) < FRAME and max(ys) - min(ys) < FRAME


def save(img, path):
    img.save(path, bits=4)


def main():
    fronts_only = '--fronts-only' in sys.argv
    if fronts_only:
        sys.argv.remove('--fronts-only')
    if len(sys.argv) not in (2, 3):
        sys.exit(__doc__)
    members = narc_members(open(sys.argv[1], 'rb').read())
    species_path = sys.argv[2] if len(sys.argv) > 2 else os.path.join(ROOT, 'files', 'species_expansion',
                                                                       'species.json')
    species = json.load(open(species_path, encoding='utf-8'))['species']
    kept = []
    for sp in species:
        first = sp['dexNo'] * MEMBERS_PER_SPECIES
        out_dir = os.path.join(POKEGRA, '%04d' % sp['id'])
        paths = {g: {f: os.path.join(out_dir, g, f + '.png') for f in ('front', 'back')} for g in ('male', 'female')}
        present = {g: os.path.getsize(paths[g]['front']) > 0 for g in paths}
        ref_gender = 'male' if present['male'] else 'female'
        current = Image.open(paths[ref_gender]['front'])
        ref = opaque_box(current, 0)
        feet, centre = ref[3], (ref[0] + ref[2]) / 2

        def load(gender):
            female = gender == 'female' and len(members[first + FRONT + F_CHAR_BITMAP]) > 0
            return Sprite(members, first + FRONT, female)

        # Where frame 1 stands: the current sprite's feet line and centre
        ref_first = load(ref_gender)
        ref_first = ref_first.render_at(0)
        place_x = round(centre - (min(x for x, _y in ref_first) + max(x for x, _y in ref_first) + 1) / 2)
        place_y = feet - max(y for _x, y in ref_first) - 1

        def inside(pose):
            return all(0 <= x + place_x < FRAME and 0 <= y + place_y < FRAME for x, y in pose)

        def shift_needed(points):
            # How far frame 1 must move (in x plus in y) to bring these points inside the frame
            xs = [x + place_x for x, _y in points]
            ys = [y + place_y for _x, y in points]
            return max(0, -min(xs), max(xs) - FRAME + 1) + max(0, -min(ys), max(ys) - FRAME + 1)

        poses = {}
        for gender in ('male', 'female'):
            if not present[gender]:
                continue
            front = load(gender)
            first_pose = front.render_at(0)
            # Frame 2: the pose of the animation that differs most from frame 1 (most pixels changed) and fits in
            # the frame with it, without moving frame 1 from where it stands, else frame 1 again. (The animations
            # loop, so their last pose is often the first.) Poses are taken at each frame of the game, each part's
            # animation on its own timing, as the game plays them.
            # If no pose fits around frame 1 where it stands, frame 1 may move as little as it can for one.
            # Turning or stretching 80x80 pixel art breaks its outlines, so only poses where the parts just move
            # are used (drawn pixel for pixel), unless none differs from frame 1: then the poses' turns and
            # stretches are left out.
            second, best, best_moved = first_pose, 0, 0
            times = {}
            for t in range(front.duration()):
                times.setdefault(front.pose_at(t), t)
            clean = [t for t in sorted(times.values()) if front.turn_at(t) < 0.01]
            if not any(front.render_at(t, True) != first_pose for t in clean):
                clean = sorted(times.values())
            # Nor poses where a part comes off the Pokémon (more separate pieces than frame 1), if others differ.
            whole = [t for t in clean if pieces(front.render_at(t, True)) <= pieces(first_pose)]
            if any(front.render_at(t, True) != first_pose for t in whole):
                clean = whole
            for t in clean:
                pose = front.render_at(t, True)
                changed = sum(1 for k in set(first_pose) | set(pose) if first_pose.get(k) != pose.get(k))
                if not fits(list(first_pose) + list(pose)):
                    continue
                stays = not inside(first_pose) or inside(pose)
                if stays and (best_moved or changed > best):
                    second, best, best_moved = pose, changed, 0
                elif not stays and (best_moved or not best):
                    moved = shift_needed(list(first_pose) + list(pose))
                    if not best or moved < best_moved or (moved == best_moved and changed > best):
                        second, best, best_moved = pose, changed, moved
            poses[gender] = [first_pose, second]
        everything = [p for frames in poses.values() for f in frames for p in f]
        left = min(x for x, _y in everything)
        right = max(x for x, _y in everything) + 1
        top = min(y for _x, y in everything)
        bottom = max(y for _x, y in everything) + 1
        if right - left > FRAME or bottom - top > FRAME:
            kept.append('%s (%dx%d)' % (sp['constant'], right - left, bottom - top))
            continue
        # Black/White's pose, standing where the current sprite stands but inside the frame.
        ref_pose = poses[ref_gender][0]
        dx = round(centre - (min(x for x, _y in ref_pose) + max(x for x, _y in ref_pose) + 1) / 2)
        dx = min(max(dx, -left), FRAME - right)
        dy = feet - max(y for _x, y in poses[ref_gender][0]) - 1
        dy = min(max(dy, -top), FRAME - bottom)

        normal = read_palette(members[first + NORMAL_PAL])
        shiny = read_palette(members[first + SHINY_PAL])
        for gender, frames in poses.items():
            img = Image.new('P', (2 * FRAME, FRAME), 0)
            img.putpalette(flat(normal))
            for n, pose in enumerate(frames):
                for (x, y), c in pose.items():
                    img.putpixel((n * FRAME + x + dx, y + dy), c)
            save(img, paths[gender]['front'])

        if fronts_only:
            continue
        # hg-engine's back sprites, with each of its colours replaced by the closest pair of Black/White colours.
        def rgb(pal, i):
            return pal[3 * i:3 * i + 3]
        for gender in ('male', 'female'):
            if not os.path.getsize(paths[gender]['back']):
                continue
            back = Image.open(paths[gender]['back'])
            hg_shiny = back.getpalette()[:48]
            hg_normal = current.getpalette()[:48]
            bw_normal, bw_shiny = flat(normal), flat(shiny)
            mapping = [0]
            for i in range(1, 16):
                def cost(j):
                    return sum((a - b) ** 2 for a, b in zip(rgb(hg_normal, i), rgb(bw_normal, j))) + \
                        sum((a - b) ** 2 for a, b in zip(rgb(hg_shiny, i), rgb(bw_shiny, j)))
                mapping.append(min(range(1, 16), key=cost))
            img = Image.frombytes('P', back.size, bytes(mapping[p] for p in back.tobytes()))
            img.putpalette(bw_shiny)
            save(img, paths[gender]['back'])
    print('Black/White front sprites for %d species; hg-engine\'s kept for %d, whose pose is bigger than 80x80:'
          % (len(species) - len(kept), len(kept)))
    for k in kept:
        print('  ' + k)


if __name__ == '__main__':
    main()
