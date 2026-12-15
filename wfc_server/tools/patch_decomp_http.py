#!/usr/bin/env python3
"""Make the decomp build talk plain HTTP to NAS and DLS, so the DS needs no SSL certificate.

The DWC HTTP client accepts both "http://" and "https://" URLs (lib/NitroDWC/src/auth_http.c:442);
only the URL strings in lib/NitroDWC/asm/dwc_lib_data.s say https. This rewrites them, and --revert
puts them back. A patched build no longer matches the retail ROM, so build with:

    make COMPARE=0            (HeartGold)
    make soulsilver COMPARE=0 (SoulSilver)

Run from anywhere:  python3 wfc_server/tools/patch_decomp_http.py [--revert]
"""

import argparse
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
TARGET = os.path.join(ROOT, "lib", "NitroDWC", "asm", "dwc_lib_data.s")
MARK = " ; wfc_server: was https"

# Only the NAS and DLS URLs; the bare "https://" prefix used by the URL parser stays as it is.
URL = re.compile(r'^(\t\.asciz ")https(://(?:nas[^"]*/ac|%s/download|/download)")$')
PATCHED = re.compile(r'^(\t\.asciz ")http(://[^"]*")' + re.escape(MARK) + r"$")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--revert", action="store_true", help="restore the original https URLs")
    args = ap.parse_args()
    if not os.path.exists(TARGET):
        sys.exit(f"not found: {TARGET}")
    with open(TARGET, encoding="utf-8") as f:
        lines = f.read().split("\n")
    changed = 0
    for i, line in enumerate(lines):
        if args.revert:
            m = PATCHED.match(line)
            if m:
                lines[i] = f"{m.group(1)}https{m.group(2)}"
                changed += 1
        else:
            m = URL.match(line)
            if m:
                lines[i] = f"{m.group(1)}http{m.group(2)}{MARK}"
                changed += 1
    with open(TARGET, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    verb = "restored" if args.revert else "patched"
    print(f"{verb} {changed} URL(s) in {os.path.relpath(TARGET, ROOT)}")
    if changed and not args.revert:
        print("now build with: make COMPARE=0   (or: make soulsilver COMPARE=0)")


if __name__ == "__main__":
    main()
