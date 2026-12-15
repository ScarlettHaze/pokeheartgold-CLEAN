#!/usr/bin/env python3
"""Patch a built/dumped .nds ROM so NAS and Mystery Gift use plain HTTP instead of HTTPS.

For emulator or flashcart users who don't want to rebuild the decomp. DWC's HTTP client accepts both
"http://" and "https://" URLs, so only the URL strings need changing. Each replacement is written in the
exact same byte span (http:// is one byte shorter than https://, so the freed byte becomes an extra NUL
terminator) — nothing in the ROM moves, every pointer stays valid.

    python3 wfc_server/tools/patch_rom_http.py pokemon.nds
    python3 wfc_server/tools/patch_rom_http.py pokemon.nds -o pokemon-http.nds   # keep the original

With conntest and NAS both on plain HTTP, set https_port back to 0 in the server config.
"""

import argparse
import os
import shutil
import sys

# The NAS and Mystery Gift URL strings in the ROM. conntest and gamestats2 are already http.
HTTPS_URLS = [
    "https://nas.nintendowifi.net/ac",
    "https://nas.test.nintendowifi.net/ac",
    "https://nas.dev.nintendowifi.net/ac",
    "https://%s/download",
    "https:///download",
]


def patch_bytes(data: bytearray):
    """Rewrite each known https URL in place. Returns a list of (url, count)."""
    report = []
    for url in HTTPS_URLS:
        old = url.encode("ascii") + b"\x00"
        new = url.replace("https://", "http://", 1).encode("ascii") + b"\x00"
        new = new + b"\x00" * (len(old) - len(new))   # pad to the original span
        assert len(new) == len(old)
        count = 0
        start = 0
        while True:
            i = data.find(old, start)
            if i == -1:
                break
            data[i:i + len(old)] = new
            count += 1
            start = i + len(old)
        report.append((url, count))
    return report


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("rom", help="path to the .nds ROM")
    ap.add_argument("-o", "--output", help="write here instead of patching in place")
    args = ap.parse_args(argv)

    if not os.path.isfile(args.rom):
        sys.exit(f"not found: {args.rom}")
    with open(args.rom, "rb") as f:
        data = bytearray(f.read())

    report = patch_bytes(data)
    total = sum(c for _, c in report)
    for url, count in report:
        print(f"  {url:40} {count}")
    if total == 0:
        sys.exit("No NAS/DLS https URLs found. Already patched, or not a Gen 4 Pokemon ROM.")

    out = args.output or args.rom
    if out == args.rom and not args.output:
        shutil.copy2(args.rom, args.rom + ".bak")
        print(f"backed up original to {args.rom}.bak")
    with open(out, "wb") as f:
        f.write(data)
    print(f"patched {total} URL(s) -> {out}")
    print("Now set https_port back to 0 in config.json (NAS runs over HTTP on port 80).")


if __name__ == "__main__":
    main()
