#!/usr/bin/env python3
"""Make the model (an NSBTX texture set) of a following Pokemon from its frames and palettes.

    make_follower_model.py SMALL_TEMPLATE LARGE_TEMPLATE PNG NORMAL_PAL SHINY_PAL OUT

PNG holds the 8 frames, 32x32 or 64x64 each, top to bottom, as 16-colour indices; the palettes are JASC-PAL files.
A following Pokemon's model is 8 textures of that size (4 bits per pixel, colour 0 transparent) and two palettes,
normal and shiny, so the retail model of one (SMALL_TEMPLATE for 32x32, LARGE_TEMPLATE for 64x64) is copied with
its textures and palettes replaced. Its textures are in frame order.
"""
import struct
import sys

from PIL import Image


def read_dict(data, tex0, offset):
    # A dictionary: the entry count, a lookup tree of 8 + 4 bytes per entry, then the entries and their names.
    count = data[tex0 + offset + 1]
    info = tex0 + offset + 4 + 8 + 4 * count
    unit = struct.unpack_from('<H', data, info)[0]
    return [struct.unpack_from('<H', data, info + 4 + i * unit)[0] << 3 for i in range(count)]


def jasc_palette(path):
    lines = open(path).read().split()
    if lines[0] != 'JASC-PAL':
        sys.exit('make_follower_model.py: %s is not a JASC-PAL file' % path)
    count = int(lines[2])
    values = list(map(int, lines[3:3 + 3 * count]))
    out = b''
    for i in range(16):
        r, g, b = values[3 * i:3 * i + 3] if i < count else (0, 0, 0)
        out += struct.pack('<H', (r >> 3) | ((g >> 3) << 5) | ((b >> 3) << 10))
    return out


def main():
    if len(sys.argv) != 7:
        sys.exit(__doc__)
    small, large, png, normal_pal, shiny_pal, out_path = sys.argv[1:]
    image = Image.open(png)
    if image.mode != 'P':
        sys.exit('make_follower_model.py: %s is not an indexed image' % png)
    size = image.size[0]
    if size not in (32, 64) or image.size[1] != 8 * size:
        sys.exit('make_follower_model.py: %s is not 8 frames of 32x32 or 64x64' % png)
    model = bytearray(open(small if size == 32 else large, 'rb').read())
    tex0 = struct.unpack_from('<I', model, 0x10)[0]
    tex_info, = struct.unpack_from('<H', model, tex0 + 0xE)
    tex_data, = struct.unpack_from('<I', model, tex0 + 0x14)
    pal_info, pal_data = struct.unpack_from('<II', model, tex0 + 0x34)

    pixels = image.tobytes()
    frame_bytes = size * size // 2
    for frame, offset in enumerate(read_dict(model, tex0, tex_info)):
        texels = bytearray()
        for i in range(frame * size * size, (frame + 1) * size * size, 2):
            texels.append((pixels[i] & 0xF) | ((pixels[i + 1] & 0xF) << 4))
        start = tex0 + tex_data + offset
        model[start:start + frame_bytes] = texels
    for offset, pal in zip(read_dict(model, tex0, pal_info), (normal_pal, shiny_pal)):
        start = tex0 + pal_data + offset
        model[start:start + 32] = jasc_palette(pal)
    open(out_path, 'wb').write(model)


if __name__ == '__main__':
    main()
