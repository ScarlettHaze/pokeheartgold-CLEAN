"""Dependency map of pokebw2's battle engine, from dsd's configs (delinks, symbols, relocs).

Usage: python3 depmap.py <pokebw2 checkout> <out.json>

Only the checkout's config/b2_us is read: a sparse clone of config/ is enough.
"""
import json
import re
import sys
from collections import defaultdict
from pathlib import Path

repo = Path(sys.argv[1])
cfg = repo / "config/b2_us/arm9"

SEC_RE = re.compile(r"^\s+(\.\w+)\s+start:(0x[0-9a-f]+)\s+end:(0x[0-9a-f]+)")


def module_dirs():
    yield "main", cfg
    for d in sorted((cfg / "overlays").iterdir()):
        yield f"overlay({int(d.name[2:])})", d
    for name in ("itcm", "dtcm", "autoload_2", "autoload_3", "ltd_autoload_0"):
        if (cfg / name).is_dir():
            yield name, cfg / name


files = {}           # (module, file) -> {"complete", "size", "sections"}
ranges = defaultdict(list)  # module -> [(start, end, file)]
symbols = defaultdict(list)  # module -> [(addr, name, size)]
relocs = defaultdict(list)   # module -> [(from, kind, to, target_modules)]

for mod, d in module_dirs():
    cur = None
    dl = d / "delinks.txt"
    if dl.exists():
        for line in dl.read_text().splitlines():
            if line and not line[0].isspace() and line.endswith(":"):
                cur = line[:-1]
                files[(mod, cur)] = {"complete": False, "text": 0, "data": 0}
            elif cur and line.strip() == "complete":
                files[(mod, cur)]["complete"] = True
            elif cur:
                m = SEC_RE.match(line)
                if m:
                    s, e = int(m[2], 16), int(m[3], 16)
                    ranges[mod].append((s, e, cur))
                    key = "text" if m[1] in (".text", ".init", ".itcm", ".dtcm") else "data"
                    files[(mod, cur)][key] += e - s
    sy = d / "symbols.txt"
    if sy.exists():
        for line in sy.read_text().splitlines():
            parts = line.split()
            if not parts:
                continue
            addr = re.search(r"addr:(0x[0-9a-f]+)", line)
            size = re.search(r"size=(0x[0-9a-f]+)", line)
            if addr:
                symbols[mod].append((int(addr[1], 16), parts[0], int(size[1], 16) if size else 0,
                                     "function" in line))
    rl = d / "relocs.txt"
    if rl.exists():
        for line in rl.read_text().splitlines():
            m = re.match(r"from:(0x[0-9a-f]+) kind:(\S+) to:(0x[0-9a-f]+) module:(\S+)", line)
            if not m:
                continue
            tm = m[4]
            if tm.startswith("overlays("):
                targets = [f"overlay({x})" for x in tm[9:-1].split(",")]
            else:
                targets = [tm]
            relocs[mod].append((int(m[1], 16), m[2], int(m[3], 16), targets))

for mod in ranges:
    ranges[mod].sort()
for mod in symbols:
    symbols[mod].sort()


def file_at(mod, addr):
    for s, e, f in ranges.get(mod, ()):
        if s <= addr < e:
            return f
    return None


import bisect
_keys = {}


def sym_at(mod, addr):
    """The symbol at addr, or the function containing it."""
    syms = symbols.get(mod, [])
    keys = _keys.setdefault(mod, [s[0] for s in syms])
    i = bisect.bisect_right(keys, addr) - 1
    while i >= 0 and keys[i] == addr and i > 0 and keys[i - 1] == addr:
        i -= 1
    if i >= 0:
        a, n, sz, fn = syms[i]
        if a == addr or (sz and addr < a + sz):
            return n
    return f"{mod}:{addr:#x}"


_rkeys = {}


def file_at(mod, addr):
    rs = ranges.get(mod, [])
    keys = _rkeys.setdefault(mod, [r[0] for r in rs])
    i = bisect.bisect_right(keys, addr) - 1
    if i >= 0 and rs[i][0] <= addr < rs[i][1]:
        return rs[i][2]
    return None


# The battle engine: the overlays a battle loads, by their files' paths
BATTLE_PREFIXES = ("src/battle/", "src/move_effect/")
# ov012 (field events, the musical) and ov172/ov330 (Entree Forest) only hold a few battle files: they're dependencies
BATTLE_OVERLAYS = (166, 167, 168, 169, 170, 171, 213, 285, 286, 287, 288, 289)
battle_mods = [f"overlay({n})" for n in BATTLE_OVERLAYS]
# Battle files that live in other modules (main's or a shared overlay's)
battle_files_elsewhere = sorted((m, f) for (m, f) in files if f.startswith(BATTLE_PREFIXES) and m not in battle_mods)

# Edges from battle code to anything outside battle code
ambiguous = []
out_edges = defaultdict(lambda: {"calls": 0, "data_refs": 0, "functions": set(), "from_files": set()})
for mod in battle_mods:
    for frm, kind, to, targets in relocs[mod]:
        src_file = file_at(mod, frm)
        # dsd lists every overlay a pointer could be in when they share addresses: one of them being the battle's
        # own means it is the battle's (the others aren't loaded with it)
        if any(t in battle_mods for t in targets):
            continue
        if len(targets) > 1:
            ambiguous.append((mod, frm, kind, to, targets))
            continue
        for tmod in targets:
            tfile = file_at(tmod, to) or f"<unmapped {tmod}>"
            e = out_edges[(tmod, tfile)]
            if "call" in kind:
                e["calls"] += 1
            else:
                e["data_refs"] += 1
            e["functions"].add(sym_at(tmod, to))
            if src_file:
                e["from_files"].add(src_file)

# Transitive closure in main (and the autoloads): every main file the battle reaches, directly or through main
relocs_by_file = defaultdict(list)
for mod, rl in relocs.items():
    if mod.startswith("overlay("):
        continue
    for r in rl:
        sf = file_at(mod, r[0])
        if sf:
            relocs_by_file[(mod, sf)].append(r)
seen = set(k for k in out_edges)
frontier = list(seen)
while frontier:
    mod, f = frontier.pop()
    if mod.startswith("overlay("):
        continue  # don't follow into other overlays: they're listed as direct deps
    for frm, kind, to, targets in relocs_by_file.get((mod, f), ()):
        for tmod in targets:
            if tmod.startswith("overlay("):
                continue
            tf = file_at(tmod, to)
            if tf and (tmod, tf) not in seen:
                seen.add((tmod, tf))
                frontier.append((tmod, tf))

battle_size = {"text": 0, "data": 0, "files": 0, "complete": 0}
battle_files = []
for (m, f), info in sorted(files.items()):
    if m in battle_mods:
        battle_size["text"] += info["text"]
        battle_size["data"] += info["data"]
        battle_size["files"] += 1
        battle_size["complete"] += info["complete"]
        battle_files.append({"module": m, "file": f, **info})

out = {
    "battle_modules": battle_mods,
    "battle_files": battle_files,
    "battle_files_elsewhere": [{"module": m, "file": f, **files[(m, f)]} for m, f in battle_files_elsewhere],
    "battle_size": battle_size,
    "direct": [
        {"module": m, "file": f, "calls": e["calls"], "data_refs": e["data_refs"],
         "functions": sorted(e["functions"]), "from_files": sorted(e["from_files"]),
         "complete": files.get((m, f), {}).get("complete"), "text": files.get((m, f), {}).get("text", 0)}
        for (m, f), e in sorted(out_edges.items(), key=lambda kv: -len(kv[1]["functions"]))
    ],
    "ambiguous": [[m, hex(f), k, hex(t), ts] for m, f, k, t, ts in ambiguous],
    "closure_main": [
        {"module": m, "file": f, **files.get((m, f), {}), "direct": (m, f) in out_edges}
        for (m, f) in sorted(seen) if not m.startswith("overlay(")
    ],
}
Path(sys.argv[2]).write_text(json.dumps(out, indent=1))
print("battle modules:", battle_mods)
print("battle size:", battle_size)
print("direct deps:", len(out_edges), "closure (non-overlay):", sum(1 for k in seen if not k[0].startswith("overlay(")))
