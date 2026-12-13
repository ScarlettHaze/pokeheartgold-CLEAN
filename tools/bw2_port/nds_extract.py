#!/usr/bin/env python3
"""Copy files out of an NDS ROM's file system, by path.

Usage: python3 nds_extract.py <rom.nds> <out dir> <path>...

Each path (as the ROM's file name table spells it, e.g. a/0/1/6) is written to <out dir>/<path>. The GEN5_BATTLE
build uses this to take Black 2's data from the user's own ROM, so none of it is committed.
"""
import struct
import sys
from pathlib import Path


def file_ids(rom):
    fnt_off, fnt_size = struct.unpack_from("<II", rom, 0x40)
    fnt = rom[fnt_off:fnt_off + fnt_size]
    ids = {}

    def walk(dir_id, prefix):
        sub_off, first_file = struct.unpack_from("<IH", fnt, (dir_id & 0xFFF) * 8)
        pos, file_id = sub_off, first_file
        while True:
            length = fnt[pos]
            pos += 1
            if length == 0:
                return
            name = fnt[pos:pos + (length & 0x7F)].decode("ascii")
            pos += length & 0x7F
            if length & 0x80:
                (child,) = struct.unpack_from("<H", fnt, pos)
                pos += 2
                walk(child, prefix + name + "/")
            else:
                ids[prefix + name] = file_id
                file_id += 1

    walk(0xF000, "")
    return ids


def main():
    rom_path, out_dir, *paths = sys.argv[1:]
    rom = Path(rom_path).read_bytes()
    ids = file_ids(rom)
    (fat_off,) = struct.unpack_from("<I", rom, 0x48)
    for path in paths:
        if path not in ids:
            sys.exit(f"{rom_path}: no file {path}")
        start, end = struct.unpack_from("<II", rom, fat_off + ids[path] * 8)
        dest = Path(out_dir) / path
        dest.parent.mkdir(parents=True, exist_ok=True)
        data = rom[start:end]
        if not dest.exists() or dest.read_bytes() != data:
            dest.write_bytes(data)


if __name__ == "__main__":
    main()
