#!/usr/bin/env python3
"""Copy pokebw2 sources into this repository for the GEN5_BATTLE build, with the headers they include.

Usage: python3 vendor.py <pokebw2 checkout> [--check]

Reads tools/bw2_port/vendor_files.txt: one pokebw2 source path per line (src/...), or a header (include/...) that
only the shims include. Each is copied to
src/battle_gen5/bw2/<path under src/> (named bw2_<name> if HeartGold has an object of the same name), and every header it includes, directly or not, to
include/battle_gen5/bw2/<path under include/>. A constants header that pokebw2 generates from a list in generated/,
or a message ID header (text/...) it generates from res/text/, is generated the same way. Headers that HeartGold's own libraries provide (NitroSDK, NitroSystem, the C library) and
types.h, which include/battle_gen5/compat replaces, are not copied.

A file already here is left alone if it was changed for the port (it has a "GEN5 PORT" mark), so rerunning the
script never loses those changes; with --check, it only lists what differs from pokebw2.
"""
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
SRC_OUT = ROOT / "src/battle_gen5/bw2"
INC_OUT = ROOT / "include/battle_gen5/bw2"
PORT_MARK = "GEN5 PORT"
# Provided by HeartGold's libraries or by include/battle_gen5/compat
NOT_COPIED = re.compile(r"^(nitro/|nnsys/|spl/|nitro\.h$|nnsys\.h$|types\.h$|std(arg|def|io|lib)\.h$|string\.h$|"
                        r"limits\.h$|math\.h$|ctype\.h$|wchar\.h$|errno\.h$|float\.h$|locale\.h$|time\.h$)")
INCLUDE_RE = re.compile(r'^\s*#\s*include\s*"([^"]+)"', re.M)


def generate_constants(repo, header):
    sys.path.insert(0, str(repo / "tools/data"))
    import gen_constants
    return gen_constants.generate(repo / "generated" / (Path(header).stem + ".txt"))


def generate_text_ids(repo, header):
    sys.path.insert(0, str(repo))
    from tools.text import text_ids
    return text_ids.header((repo / "res" / header).with_suffix(".txt"))


def heartgold_object_names():
    """The names of HeartGold's own objects: the linker places sections by an object's file name, so a ported file
    with the same name as one of HeartGold's would lose its code (mwldarm: "referenced but has not been written")"""
    names = set()
    for d in ("src", "lib", "asm"):
        for f in (ROOT / d).rglob("*"):
            if f.suffix in (".c", ".cpp", ".s") and "battle_gen5" not in f.parts:
                names.add(f.stem)
    return names


def main():
    repo = Path(sys.argv[1]).resolve()
    check = "--check" in sys.argv[2:]
    sources = [l.split("#")[0].strip() for l in (HERE / "vendor_files.txt").read_text().splitlines()]
    sources = [s for s in sources if s]

    wanted = {}  # destination -> text
    todo = []
    taken = heartgold_object_names()
    for s in sources:
        if s.startswith("include/"):
            todo.append(f'#include "{Path(s).relative_to("include").as_posix()}"')
            continue
        text = (repo / s).read_text()
        dest = SRC_OUT / Path(s).relative_to("src")
        if dest.stem in taken:
            dest = dest.with_name("bw2_" + dest.name)
        wanted[dest] = text
        todo.append(text)
    seen = set()
    while todo:
        for header in INCLUDE_RE.findall(todo.pop()):
            if header in seen or NOT_COPIED.match(header):
                continue
            seen.add(header)
            path = repo / "include" / header
            if path.exists():
                text = path.read_text()
            elif header.startswith("constants/") and (repo / "generated" / (Path(header).stem + ".txt")).exists():
                text = generate_constants(repo, header)
            elif header.startswith("text/") and (repo / "res" / header).with_suffix(".txt").exists():
                text = generate_text_ids(repo, header)
            else:
                sys.exit(f"{header}: not in pokebw2's include/ or generated/")
            wanted[INC_OUT / header] = text
            todo.append(text)

    for dest, text in sorted(wanted.items()):
        rel = dest.relative_to(ROOT)
        if dest.exists():
            current = dest.read_text()
            if current == text:
                continue
            if PORT_MARK in current:
                if check:
                    print(f"changed for the port: {rel}")
                continue
            if check:
                print(f"differs from pokebw2: {rel}")
                continue
        elif check:
            print(f"missing: {rel}")
            continue
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_text(text)
        print(f"copied {rel}")


if __name__ == "__main__":
    main()
