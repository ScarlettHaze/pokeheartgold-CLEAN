#!/usr/bin/env python3
"""Write a copy of a NARC archive with some members replaced or added.

    narc_replace.py IN OUT [INDEX=FILE]...

Each INDEX=FILE puts FILE's bytes in member INDEX. INDEX can be an existing member, or the next one after the last
to add a member. INDEX=:OTHER copies the archive's own member OTHER instead. The archive keeps its layout: no file names, members aligned to 4 bytes with 0xFF padding.
"""
import struct
import sys


def read_narc(data):
    if data[:4] != b'NARC':
        sys.exit('narc_replace.py: not a NARC archive')
    off = struct.unpack_from('<H', data, 12)[0]
    if data[off:off + 4] != b'BTAF':
        sys.exit('narc_replace.py: no BTAF block')
    btaf_size, count = struct.unpack_from('<II', data, off + 4)
    fat = [struct.unpack_from('<II', data, off + 12 + 8 * i) for i in range(count)]
    btnf = off + btaf_size
    btnf_size = struct.unpack_from('<I', data, btnf + 4)[0]
    gmif = btnf + btnf_size
    base = gmif + 8
    return data[:off], data[btnf:btnf + btnf_size], [data[base + start:base + end] for start, end in fat]


def write_narc(header, btnf, members):
    fat = b''
    images = b''
    for member in members:
        fat += struct.pack('<II', len(images), len(images) + len(member))
        images += member
        images += b'\xff' * (-len(images) % 4)
    btaf = b'BTAF' + struct.pack('<II', 12 + len(fat), len(members)) + fat
    gmif = b'GMIF' + struct.pack('<I', 8 + len(images)) + images
    body = btaf + btnf + gmif
    header = bytearray(header)
    struct.pack_into('<I', header, 8, len(header) + len(body))
    return bytes(header) + body


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    header, btnf, members = read_narc(open(sys.argv[1], 'rb').read())
    for arg in sys.argv[3:]:
        index, path = arg.split('=', 1)
        index = int(index)
        data = members[int(path[1:])] if path.startswith(':') else open(path, 'rb').read()
        if index < len(members):
            members[index] = data
        elif index == len(members):
            members.append(data)
        else:
            sys.exit('narc_replace.py: member %d is past the end (%d members)' % (index, len(members)))
    open(sys.argv[2], 'wb').write(write_narc(header, btnf, members))


if __name__ == '__main__':
    main()
