#!/usr/bin/env python3
"""Copy the Gen 5 footprints out of Pokémon Black/White's footprint archive, for EXPANDED_SPECIES.

    import_bw_footprints.py BW_POKEFOOT_NARC SPECIES_JSON OUT_DIR

BW_POKEFOOT_NARC is Black/White's a/0/6/9 or, in its source, resource/pokefoot/pokefoot.narc: a palette, the cell
and animation files, then one LZ-compressed footprint per National Dex number (member species + 5). They are the
same 16x16, 32x16-tile pictures as HeartGold's (files/poketool/pokefoot/pokefoot/pokefoot_*.png), so each new
species in SPECIES_JSON is written as OUT_DIR/<species ID>.png in that format, with the retail footprints' palette.
"""
import json
import struct
import sys
import zlib

FIRST_FOOTPRINT = 5
WIDTH, HEIGHT = 32, 16


def narc_members(data):
    off = struct.unpack_from('<H', data, 12)[0]
    btaf_size, count = struct.unpack_from('<II', data, off + 4)
    fat = [struct.unpack_from('<II', data, off + 12 + 8 * i) for i in range(count)]
    btnf = off + btaf_size
    base = btnf + struct.unpack_from('<I', data, btnf + 4)[0] + 8
    return [data[base + s:base + e] for s, e in fat]


def lz10(data):
    assert data[0] == 0x10
    size = struct.unpack_from('<I', data, 0)[0] >> 8
    out = bytearray()
    i = 4
    while len(out) < size:
        flags = data[i]
        i += 1
        for bit in range(8):
            if len(out) >= size:
                break
            if flags & (0x80 >> bit):
                n = (data[i] >> 4) + 3
                disp = ((data[i] & 15) << 8 | data[i + 1]) + 1
                i += 2
                for _ in range(n):
                    out.append(out[-disp])
            else:
                out.append(data[i])
                i += 1
    return bytes(out)


def png(pixels, palette):
    """A paletted PNG like the retail footprints, which keep the tiles' colour numbers."""
    def chunk(kind, body):
        return struct.pack('>I', len(body)) + kind + body + struct.pack('>I', zlib.crc32(kind + body))
    # 4 bits per pixel, as the retail PNGs: the graphics tool makes a 4bpp NCGR from them.
    rows = b''.join(b'\0' + bytes(pixels[y * WIDTH + x] << 4 | pixels[y * WIDTH + x + 1] for x in range(0, WIDTH, 2))
                    for y in range(HEIGHT))
    return (b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', WIDTH, HEIGHT, 4, 3, 0, 0, 0))
            + chunk(b'PLTE', bytes(palette)) + chunk(b'IDAT', zlib.compress(rows, 9))
            + chunk(b'IEND', b''))


def ncgr_pixels(ncgr):
    assert ncgr[:4] == b'RGCN'
    size, offset = struct.unpack_from('<II', ncgr, 0x28)
    tiles = ncgr[0x18 + offset:0x18 + offset + size]
    assert len(tiles) == WIDTH * HEIGHT // 2
    pixels = [0] * (WIDTH * HEIGHT)
    for t in range(len(tiles) // 32):
        tx, ty = t % (WIDTH // 8), t // (WIDTH // 8)
        for p in range(64):
            b = tiles[t * 32 + p // 2]
            c = b >> 4 if p & 1 else b & 15
            pixels[(ty * 8 + p // 8) * WIDTH + tx * 8 + p % 8] = c
    return pixels


def retail_palette(path):
    """The PLTE chunk of a retail footprint PNG."""
    data = open(path, 'rb').read()
    i = 8
    while i < len(data):
        n = struct.unpack_from('>I', data, i)[0]
        if data[i + 4:i + 8] == b'PLTE':
            return data[i + 8:i + 8 + n]
        i += 12 + n
    sys.exit('import_bw_footprints.py: no palette in %s' % path)


def main():
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    members = narc_members(open(sys.argv[1], 'rb').read())
    palette = retail_palette('files/poketool/pokefoot/pokefoot/pokefoot_00000004.png')
    species = json.load(open(sys.argv[2], encoding='utf-8'))['species']
    for sp in species:
        data = members[FIRST_FOOTPRINT + sp['dexNo']]
        ncgr = lz10(data) if data[0] == 0x10 else data
        open('%s/%04d.png' % (sys.argv[3], sp['id']), 'wb').write(png(ncgr_pixels(ncgr), palette))


if __name__ == '__main__':
    main()
