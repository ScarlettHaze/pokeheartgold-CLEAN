#!/usr/bin/env python3
"""Render each headless test battle's log as a readable PNG, with names for the Pokémon, moves and items.

    python3 tools/bw2_port/headless_test.py --show > battles.txt
    python3 tools/bw2_port/render_headless_log.py battles.txt OUT_DIR

Needs Pillow (py-desmume installs it). The test ROM draws nothing, so these stand in for screenshots until stage 3.
"""
import re
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parent))
import headless_test as h  # noqa: E402

SPECIES = {1: "Bulbasaur", 3: "Venusaur", 6: "Charizard", 9: "Blastoise", 10: "Caterpie", 16: "Pidgey", 19: "Rattata",
           25: "Pikachu", 43: "Oddish", 65: "Alakazam", 129: "Magikarp"}
MOVES = {22: "Vine Whip", 33: "Tackle", 44: "Bite", 50: "Disable", 53: "Flamethrower", 57: "Surf", 58: "Ice Beam",
         60: "Psybeam", 69: "Seismic Toss", 71: "Absorb", 74: "Growth", 75: "Razor Leaf", 79: "Sleep Powder",
         84: "Thunder Shock", 85: "Thunderbolt", 86: "Thunder Wave", 94: "Psychic", 98: "Quick Attack",
         105: "Recover", 150: "Splash", 182: "Protect", 21: "Slam"}
ITEMS = {1: "Master Ball", 4: "Poke Ball", 57: "X Attack", 155: "Oran Berry"}
EFFECT = {0: "", 1: "", 2: " (super effective)", 3: " (not very effective)"}

def names(sc):
    out = {}
    for i, m in enumerate(sc["player"]):
        out[i] = "your " + SPECIES.get(m["species"], f"#{m['species']}")
    for i, m in enumerate(sc["foe"]):
        out[12 + i] = ("the foe's " if sc.get("trainer") else "wild ") + SPECIES.get(m["species"], f"#{m['species']}")
    return out

def readable(sc, entries):
    who = names(sc)
    lines = []
    for kind, ident, args in entries:
        if kind == "message_move":
            lines.append(f"{who.get(args[0], args[0])} used {MOVES.get(ident, ident)}")
        elif kind == "damage":
            lines.append(f"    hit {who.get(args[0], args[0])}{EFFECT.get(args[1], '')}")
        elif kind == "faint":
            lines.append(f"    position {ident} fainted")
        elif kind == "switch_in" and len(args) > 2:
            lines.append(f"{who.get(args[2], args[2])} was sent out (position {ident})")
        elif kind == "switch_out":
            lines.append(f"position {ident} was called back")
        elif kind == "choice":
            k = {v: k for k, v in h.CHOICE.items()}.get(ident, ident)
            p = args[0] if args else 0
            detail = {"fight": f"move slot {p & 15}" + (f", target {p >> 4}" if p >> 4 else ""), "switch": f"party slot {p}",
                      "item": f"{ITEMS.get(p & 0xfff, p & 0xfff)}"}.get(k, "")
            lines.append(f"> player chose {k} {detail}".rstrip())
        elif kind == "message_std" and ident == 33 and len(args) > 1:
            lines.append(f"    the player used {ITEMS.get(args[1], args[1])}")
        elif kind == "message_std" and ident == 43:
            lines.append(f"    {who.get(args[0], args[0])} gained {args[1]} EXP")
        elif kind == "message_set" and ident == 27:
            lines.append(f"    {who.get(args[0], args[0])}'s stat rose")
        elif kind == "stat_up":
            lines.append(f"    position {ident}: stat up")
        elif kind == "trainer_message":
            lines.append("    the trainer speaks")
        elif kind == "result":
            lines.append(f"RESULT: {h.RESULTS[ident] if ident < len(h.RESULTS) else ident}")
        elif kind == "assert":
            lines.append(h.describe((kind, ident, args)))
    return lines

def parse(path):
    """The --show output: each scenario's log lines come before its 'name: ok' line"""
    blocks, cur = {}, []
    for line in open(path, encoding="utf-8", errors="replace"):
        m = re.match(r"^([a-z_]+): (ok|FAILED)", line)
        if m:
            blocks[m[1]] = (m[2], cur); cur = []
        elif line.startswith("  ") and not line.startswith("    "):
            parts = line.split()
            cur.append((parts[0], int(parts[1]), [int(x) for x in parts[2:] if x.isdigit()]) if parts[0] != "result"
                       else ("result", h.RESULTS.index(parts[1]) if parts[1] in h.RESULTS else 99, []))
    return blocks

def render(name, status, lines, out):
    font = ImageFont.load_default(size=18)
    title = f"{name}  [{status}]"
    W, lh = 760, 24
    img = Image.new("RGB", (W, 60 + lh * (len(lines) + 1)), "white")
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, W, 44], fill=(40, 90, 160) if status == "ok" else (170, 40, 40))
    d.text((14, 10), title, fill="white", font=ImageFont.load_default(size=22))
    for i, l in enumerate(lines):
        color = (20, 20, 20) if not l.startswith("    ") else (90, 90, 90)
        if l.startswith(">"): color = (30, 110, 50)
        if l.startswith("RESULT"): color = (40, 90, 160)
        d.text((14, 56 + i * lh), l, fill=color, font=font)
    img.save(f"{out}/{name}_log.png")

if __name__ == "__main__":
    blocks = parse(sys.argv[1])
    for name, (status, entries) in blocks.items():
        render(name, status, readable(h.SCENARIOS[name], entries), sys.argv[2])
    print("rendered", len(blocks))
