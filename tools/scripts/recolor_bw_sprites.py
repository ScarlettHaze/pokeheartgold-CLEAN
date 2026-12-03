#!/usr/bin/env python3
"""Recolour the new species' battle sprites (hg-engine's) to Black/White's palettes, for EXPANDED_SPECIES.

    recolor_bw_sprites.py BW_POKEGRA_NARC [SPECIES_JSON]

BW_POKEGRA_NARC is Black/White's a/0/0/4 or, in its source, resource/pokegra/pokegra_wb.narc: 20 members per
species (National Dex number * 20), the last two the normal and shiny palettes.

The sprites in files/species_expansion/pokegra/<id>/ come from hg-engine (import_species_graphics.py), with its
own colours: front.png holds the normal palette and back.png the shiny one, and both pictures use the same colour
numbers. Each of hg-engine's colours is paired with a different Black/White colour, closest normal colours first
(the shiny colours settle ties), and takes that colour's normal and shiny values. A colour with no Black/White
colour close to it keeps hg-engine's values. The background colour is Black/White's. The pictures themselves are
not changed. Run it once, on the sprites as import_species_graphics.py writes them.
"""
import json
import os
import struct
import sys

from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
POKEGRA = os.path.join(ROOT, 'files', 'species_expansion', 'pokegra')
MEMBERS_PER_SPECIES = 20
NORMAL_PAL, SHINY_PAL = 18, 19


def narc_members(data):
    off = struct.unpack_from('<H', data, 12)[0]
    btaf_size, count = struct.unpack_from('<II', data, off + 4)
    fat = [struct.unpack_from('<II', data, off + 12 + 8 * i) for i in range(count)]
    btnf = off + btaf_size
    base = btnf + struct.unpack_from('<I', data, btnf + 4)[0] + 8
    return [data[base + s:base + e] for s, e in fat]


def read_palette(data):
    """16 colours of an NCLR as (r, g, b), 8 bits each."""
    assert data[:4] == b'RLCN', 'expected an uncompressed palette'
    out = []
    for i in range(16):
        c = struct.unpack_from('<H', data, 0x28 + 2 * i)[0]
        out.append(tuple((v << 3) | (v >> 2) for v in (c & 31, c >> 5 & 31, c >> 10 & 31)))
    return out


def png_palette(img):
    pal = img.getpalette()[:48]
    pal += [0] * (48 - len(pal))
    return [tuple(pal[3 * i:3 * i + 3]) for i in range(16)]


def distance(a, b):
    return sum((x - y) ** 2 for x, y in zip(a, b))


# Squared distance (summed over red, green and blue) under which two colours count as the same one.
SAME_COLOUR = 1200


def match(hg_normal, hg_shiny, normal, shiny, used):
    """{hg-engine colour number used in the pictures: the Black/White colour number it takes}, where there is one."""
    pairs = sorted((distance(hg_normal[i], normal[j]) + distance(hg_shiny[i], shiny[j]) / 4, i, j)
                   for i in used for j in range(1, 16) if distance(hg_normal[i], normal[j]) <= SAME_COLOUR)
    out = {}
    taken = set()
    for _cost, i, j in pairs:
        if i not in out and j not in taken:
            out[i] = j
            taken.add(j)
    return out


def main():
    if len(sys.argv) not in (2, 3):
        sys.exit(__doc__)
    members = narc_members(open(sys.argv[1], 'rb').read())
    species_path = sys.argv[2] if len(sys.argv) > 2 else os.path.join(ROOT, 'files', 'species_expansion',
                                                                       'species.json')
    species = json.load(open(species_path, encoding='utf-8'))['species']
    unmatched = set()
    for sp in species:
        first = sp['dexNo'] * MEMBERS_PER_SPECIES
        normal = read_palette(members[first + NORMAL_PAL])
        shiny = read_palette(members[first + SHINY_PAL])
        for gender in ('male', 'female'):
            front_path = os.path.join(POKEGRA, '%04d' % sp['id'], gender, 'front.png')
            back_path = os.path.join(POKEGRA, '%04d' % sp['id'], gender, 'back.png')
            if not os.path.getsize(front_path):
                continue
            front, back = Image.open(front_path), Image.open(back_path)
            hg_normal, hg_shiny = png_palette(front), png_palette(back)
            used = (set(front.tobytes()) | set(back.tobytes())) - {0}  # colour 0 is the background
            matched = match(hg_normal, hg_shiny, normal, shiny, used)
            # Colour 0, the background (transparent in the game), is Black/White's too.
            new_normal = [normal[0]] + [normal[matched[i]] if i in matched else hg_normal[i] for i in range(1, 16)]
            new_shiny = [shiny[0]] + [shiny[matched[i]] if i in matched else hg_shiny[i] for i in range(1, 16)]
            front.putpalette([v for colour in new_normal for v in colour])
            back.putpalette([v for colour in new_shiny for v in colour])
            front.save(front_path, bits=4)
            back.save(back_path, bits=4)
            unmatched.update('%s %s colour %d' % (sp['constant'], gender, i) for i in used - set(matched))
    print('recoloured the sprites of %d species; %d colours have no close Black/White colour and stay as they are'
          % (len(species), len(unmatched)))


if __name__ == '__main__':
    main()
