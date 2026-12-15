"""Readable names for the panel, loaded from the decomp when it is next to the server.

- charmap.txt: the game's character encoding (trainer names are not UTF-16)
- include/constants/species.h: species names
"""

import os
import re
import struct

_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
_charmap = {}
_species = {}


def load(decomp_root=None):
    root = decomp_root or _ROOT
    path = os.path.join(root, "charmap.txt")
    if os.path.exists(path):
        with open(path, encoding="utf-8") as f:
            for line in f:
                line = line.split("//", 1)[0].rstrip("\r\n")
                m = re.match(r"\s*([0-9A-Fa-f]{4})=(.)$", line)
                if m and m.group(1).upper() not in ("FFFF",):
                    _charmap.setdefault(int(m.group(1), 16), m.group(2))
    path = os.path.join(root, "include", "constants", "species.h")
    if os.path.exists(path):
        with open(path, encoding="utf-8") as f:
            for line in f:
                m = re.match(r"#define SPECIES_(\w+)\s+(\d+)", line)
                if m:
                    _species.setdefault(int(m.group(2)), m.group(1).replace("_", " ").title())


def decode_name(raw: bytes) -> str:
    out = []
    for (c,) in struct.iter_unpack("<H", raw[:len(raw) // 2 * 2]):
        if c == 0xFFFF or c == 0:
            break
        out.append(_charmap.get(c, "?"))
    return "".join(out)


def species_name(n) -> str:
    if n is None:
        return ""
    return _species.get(int(n), f"#{n}")
