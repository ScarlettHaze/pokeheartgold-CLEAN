#!/usr/bin/env python3
"""Run the headless battle test: Black 2's battle rules in HeartGold, with no graphics (stage 2 of
docs/bw2_battle_port/DEPENDENCY_MAP.md).

    make GEN5_BATTLE=1 GEN5_HEADLESS_TEST=1 heartgold
    python3 tools/bw2_port/headless_test.py [scenario name ...] [--rom ROM] [--map XMAP] [--show]

The ROM boots into the test (src/battle_gen5/hg/headless_hg.c) and waits. For each scenario below, this script boots
the ROM in DeSmuME (the py-desmume package), writes the scenario into gGen5Headless, sets ready, runs frames until the
battle ends, then reads the log the null view wrote (src/battle_gen5/headless/null_view.c) and checks it. The layout
of gGen5Headless is include/battle_gen5/compat/gen5_headless.h's; the sizes below must follow it.
"""
import argparse
import re
import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

# gen5_headless.h
MAGIC = 0x4C483547
STATUS = ["booting", "waiting", "running", "done", "failed"]
LOG_KINDS = {1: "message", 2: "message_std", 3: "message_set", 4: "message_move", 5: "move_effect", 6: "damage",
             7: "hp", 8: "faint", 9: "switch_in", 10: "switch_out", 11: "ability", 12: "stat_up", 13: "stat_down",
             14: "choice", 15: "result", 16: "assert", 17: "trainer_message", 18: "text",
             19: "graphics"}
CHOICE = {"fight": 1, "switch": 2, "run": 3, "yes": 4, "no": 5, "forget_move": 6, "item": 7}
CHOICE_MAX = 64
LOG_WORDS = 6144
MON_FORMAT = "<HBB4HHHI6B6B"  # Gen5HeadlessMon, 32 bytes
SIDE_HEADER = "<BBHI"  # Gen5HeadlessSide before its mons, 8 bytes
HEADER = "<6I"  # magic, status, ready, logWords, logOverflow, result
SCENARIO_OFFSET = struct.calcsize(HEADER)
SCENARIO_SIZE = 8 + 2 * (8 + 6 * 32) + 4 + 4 * CHOICE_MAX
LOG_OFFSET = SCENARIO_OFFSET + SCENARIO_SIZE
RESULTS = ["defeat", "victory", "draw", "flee", "flee_foe", "capture", "6", "not_set"]
# Frames to wait for the ROM to boot, and at most for a battle
BOOT_FRAMES = 600
BATTLE_FRAMES = 20000

assert struct.calcsize(MON_FORMAT) == 32 and SCENARIO_SIZE == 668


def mon(species, level, moves, item=0, ability=0, personality=0, ivs=(31,) * 6, evs=(0,) * 6, form=0):
    return dict(species=species, level=level, moves=list(moves) + [0] * (4 - len(moves)), item=item, ability=ability,
                personality=personality, ivs=ivs, evs=evs, form=form)


# The test's trainer ID (headless_main.c), and a personality that makes a Pokémon shiny with it: the two halves of
# each XORed together are equal. wild_single's Charizard is shiny; every other Pokémon is not
TRAINER_ID = 0x12345678
SHINY_PERSONALITY = ((TRAINER_ID >> 16) ^ (TRAINER_ID & 0xFFFF)) << 16


def is_shiny(personality):
    return ((TRAINER_ID >> 16) ^ (TRAINER_ID & 0xFFFF) ^ (personality >> 16) ^ (personality & 0xFFFF)) < 8


def fight(slot, target=0):
    """A move from its slot (0-3), at a position (in doubles: 1 and 3 are the foe's, 0 and 2 the player's)"""
    return ("fight", slot | target << 4)


def use_item(item, party_slot=0):
    """An item from the bag, on a Pokémon of the player's party (a ball needs none)"""
    return ("item", item | party_slot << 12)


# Species, moves and items are national numbers, the same in both games for these. Items: 1 Master Ball,
# 4 Poké Ball, 57 X Attack, 155 Oran Berry
SCENARIOS = {
    # Charizard's Flamethrower knocks out a level 5 Bulbasaur on the first turn
    "wild_single": dict(
        seed=1,
        player=[mon(6, 50, [53, 17, 163, 89], personality=SHINY_PERSONALITY)],
        foe=[mon(1, 5, [33, 45])],
        choices=[("fight", 0)],
        expect=dict(result="victory", moves=[53], faints=[1]),
    ),
    # A trainer's two Pokémon against the player's two, the AI choosing for the trainer: the battle has to end, with
    # no assertion, whoever wins
    "trainer_single_ai": dict(
        seed=2,
        trainer=dict(trainer_class=3, ai_flags=0x7),
        player=[mon(9, 40, [57, 58, 44, 182]), mon(25, 40, [85, 98, 86, 21])],
        foe=[mon(3, 40, [22, 75, 79, 74]), mon(65, 40, [94, 60, 105, 50])],
        choices=[("fight", 0)] * 20,
        expect=dict(result_in=["victory", "defeat"]),
    ),
    # A double battle against a trainer: Charizard (faster) burns down Oddish on the right, then Blastoise's Surf,
    # which hits both foes and its ally, knocks out Bulbasaur
    "trainer_double": dict(
        seed=3,
        style=1,
        trainer=dict(trainer_class=3, ai_flags=0x7),
        player=[mon(9, 50, [57]), mon(6, 50, [53])],
        foe=[mon(1, 10, [33]), mon(43, 10, [71])],
        choices=[fight(0), fight(0, 3)] * 4,
        expect=dict(result="victory", moves=[53, 57], faints=[1, 3]),
    ),
    # The player switches out on the first turn: Charizard (party slot 1) comes in for Pikachu and wins
    "switch_out": dict(
        seed=4,
        player=[mon(25, 5, [84]), mon(6, 50, [53])],
        foe=[mon(19, 3, [33])],
        choices=[("switch", 1)] + [fight(0)] * 4,
        expect=dict(result="victory", moves=[53], faints=[1], switch_ins=[1]),
    ),
    # Charizard (faster) knocks out Magikarp; the player then sends in party slot 2 (Blastoise) rather than the
    # first one able (Pidgey), and Blastoise wins
    "switch_after_faint": dict(
        seed=5,
        trainer=dict(trainer_class=3, ai_flags=0x7),
        player=[mon(129, 5, [150]), mon(16, 5, [33]), mon(9, 60, [57])],
        foe=[mon(6, 30, [53])],
        choices=[fight(0), ("switch", 2)] + [fight(0)] * 4,
        expect=dict(result="victory", moves=[53, 57], faints=[0, 1], switch_ins=[2]),
    ),
    # A held item: Pidgey (31 HP) holds an Oran Berry. Seismic Toss does 12: 31, 19, 7 and the berry heals 10 to 17,
    # 5, then out. Without the berry it would take three throws, with it four
    "held_oran_berry": dict(
        seed=6,
        player=[mon(6, 12, [69])],
        foe=[mon(16, 10, [33], item=155)],
        choices=[fight(0)] * 8,
        expect=dict(result="victory", faints=[1], move_counts={69: 4}),
    ),
    # A bag item: an X Attack on Charizard (party slot 0) raises its Attack, then Charizard wins
    "bag_x_attack": dict(
        seed=7,
        player=[mon(6, 50, [53])],
        foe=[mon(19, 3, [33])],
        choices=[use_item(57, 0)] + [fight(0)] * 4,
        expect=dict(result="victory", items=[57], stat_up_messages=[0], moves=[53]),
    ),
    # Catching: a Master Ball always catches
    "catch_master_ball": dict(
        seed=8,
        player=[mon(6, 50, [53])],
        foe=[mon(10, 3, [33])],
        choices=[use_item(1)],
        expect=dict(result="capture"),
    ),
    # Catching with Poké Balls: Caterpie (catch rate 255) at full HP takes a few throws with this seed
    "catch_poke_ball": dict(
        seed=9,
        player=[mon(6, 50, [53])],
        foe=[mon(10, 2, [33])],
        choices=[use_item(4)] * 20,
        expect=dict(result="capture"),
    ),
}


def pack_side(mons, trainer=None):
    header = struct.pack(SIDE_HEADER, len(mons), 1 if trainer else 0, trainer["trainer_class"] if trainer else 0,
                         trainer["ai_flags"] if trainer else 0)
    body = b"".join(struct.pack(MON_FORMAT, m["species"], m["level"], m["form"], *m["moves"], m["item"], m["ability"],
                                m["personality"], *m["ivs"], *m["evs"]) for m in mons)
    return header + body + bytes(32 * (6 - len(mons)))


def pack_scenario(scenario):
    choices = [CHOICE[kind] << 16 | (param & 0xFFFF) for kind, param in scenario.get("choices", [])]
    data = struct.pack("<IBB2x", scenario["seed"], scenario.get("style", 0), scenario.get("weather", 0))
    data += pack_side(scenario["player"]) + pack_side(scenario["foe"], scenario.get("trainer"))
    data += struct.pack("<I", len(choices)) + struct.pack(f"<{CHOICE_MAX}I", *(choices + [0] * (CHOICE_MAX - len(choices))))
    assert len(data) == SCENARIO_SIZE
    return data


def symbol_address(xmap, name):
    match = re.search(rf"^\s+([0-9A-F]{{8}}) [0-9A-F]{{8}} \.bss\s+{name}\s", xmap.read_text(errors="replace"), re.M)
    if not match:
        sys.exit(f"{name} is not in {xmap}: build with GEN5_BATTLE=1 GEN5_HEADLESS_TEST=1")
    return int(match[1], 16)


class Emulator:
    def __init__(self, rom):
        import os

        # No screen or sound card needed: SDL's dummy drivers let DeSmuME start without them
        os.environ.setdefault("SDL_VIDEODRIVER", "dummy")
        os.environ.setdefault("SDL_AUDIODRIVER", "dummy")
        from desmume.emulator import DeSmuME

        self.emu = DeSmuME()
        self.emu.volume_set(0)
        self.emu.open(str(rom))

    def frames(self, n):
        for _ in range(n):
            self.emu.cycle(with_joystick=False)

    def read32(self, address):
        return self.emu.memory.unsigned.read_long(address)

    def read(self, address, size):
        return bytes(self.emu.memory.unsigned[address + i] for i in range(size))

    def write(self, address, data):
        for i in range(0, len(data), 4):
            self.emu.memory.write_long(address + i, struct.unpack_from("<I", data.ljust(i + 4, b"\0"), i)[0])

    def close(self):
        self.emu.destroy()


def decode_log(words):
    entries = []
    i = 0
    while i < len(words):
        head = words[i]
        kind, count, ident = head >> 24, (head >> 16) & 0xFF, head & 0xFFFF
        entries.append((LOG_KINDS.get(kind, f"kind{kind}"), ident, words[i + 1:i + 1 + count]))
        i += 1 + count
    return entries


def describe(entry):
    kind, ident, args = entry
    if kind == "assert":
        name = b"".join(struct.pack("<I", w) for w in args).rstrip(b"\0").decode("ascii", "replace")
        return f"assert {name}:{ident}"
    if kind == "text":
        return f"text {ident} {decode_text(args)!r}"
    if kind == "result":
        return f"result {RESULTS[ident] if ident < len(RESULTS) else ident}"
    return f"{kind} {ident} {' '.join(str(a) for a in args)}".rstrip()


def run(emulator, base, name, scenario, show):
    emulator.frames(BOOT_FRAMES)
    magic, status = emulator.read32(base), emulator.read32(base + 4)
    if magic != MAGIC or STATUS[status] != "waiting":
        return [f"the ROM is not waiting for a scenario (magic {magic:#x}, status {status})"]
    emulator.write(base + SCENARIO_OFFSET, pack_scenario(scenario))
    emulator.write(base + 8, struct.pack("<I", 1))
    for _ in range(BATTLE_FRAMES):
        emulator.frames(1)
        status = emulator.read32(base + 4)
        if STATUS[status] in ("done", "failed"):
            break
    header = struct.unpack(HEADER, emulator.read(base, struct.calcsize(HEADER)))
    words = struct.unpack(f"<{header[3]}I", emulator.read(base + LOG_OFFSET, 4 * header[3]))
    log = decode_log(words)
    if show:
        for entry in log:
            print(f"  {describe(entry)}")
    problems = []
    if STATUS[header[1]] != "done":
        problems.append(f"the battle did not end: status {STATUS[header[1]]}")
    if header[4]:
        problems.append(f"the log overflowed by {header[4]} entries")
    problems += [describe(e) for e in log if e[0] == "assert"]
    expect = scenario.get("expect", {})
    result = RESULTS[header[5]] if header[5] < len(RESULTS) else str(header[5])
    if "result" in expect and result != expect["result"]:
        problems.append(f"result {result}, expected {expect['result']}")
    if "result_in" in expect and result not in expect["result_in"]:
        problems.append(f"result {result}, expected one of {expect['result_in']}")
    used = [e[1] for e in log if e[0] == "message_move"]
    for move in expect.get("moves", []):
        if move not in used:
            problems.append(f"move {move} was not used (used: {used})")
    for move, count in expect.get("move_counts", {}).items():
        if used.count(move) != count:
            problems.append(f"move {move} was used {used.count(move)} times, expected {count}")
    fainted = [e[1] for e in log if e[0] == "faint"]
    for pos in expect.get("faints", []):
        if pos not in fainted:
            problems.append(f"position {pos} did not faint (fainted: {fainted})")
    # The player's Pokémon IDs are their slots in the party as given
    switched = [e[2][2] for e in log if e[0] == "switch_in" and e[1] in (0, 2) and len(e[2]) > 2]
    for slot in expect.get("switch_ins", []):
        if slot not in switched:
            problems.append(f"party slot {slot} was not sent in (sent in: {switched})")
    raised = [e[1] for e in log if e[0] == "stat_up"]
    for pos in expect.get("stat_ups", []):
        if pos not in raised:
            problems.append(f"position {pos} had no stat raised (raised: {raised})")
    # Set message 27: "<Pokémon>'s <stat> rose!", with the Pokémon's ID first; the stat-rise effect shows only for moves
    raised_mons = [e[2][0] for e in log if e[0] == "message_set" and e[1] == 27 and e[2]]
    for mon_id in expect.get("stat_up_messages", []):
        if mon_id not in raised_mons:
            problems.append(f"Pokémon {mon_id} had no stat raised (raised: {raised_mons})")
    # Standard message 33: "<player> used <item>!", with the item second
    items = [e[2][1] for e in log if e[0] == "message_std" and e[1] == 33 and len(e[2]) > 1]
    for item in expect.get("items", []):
        if item not in items:
            problems.append(f"item {item} was not used (used: {items})")
    problems += check_text(log)
    problems += check_graphics(log, scenario["player"][0])
    return problems


def decode_text(words):
    chars = []
    for word in words:
        chars += [word & 0xFFFF, word >> 16]
    return "".join(chr(c) for c in chars if c not in (0, 0xFFFF))


def check_text(log):
    """Every test checks the text of the player's lead: its species' name from Black 2's messages, and its nickname
    from HeartGold, which is the species' name in capitals, before and after a round trip"""
    texts = {e[1]: decode_text(e[2]) for e in log if e[0] == "text"}
    if len(texts) != 3:
        return [f"text checks missing: {texts}"]
    name, nickname, rewritten = texts[0], texts[1], texts[2]
    problems = []
    if not name or name.upper() != nickname:
        problems.append(f"species name {name!r} and HeartGold nickname {nickname!r} differ")
    if rewritten != nickname:
        problems.append(f"nickname {nickname!r} became {rewritten!r} after a round trip")
    return problems


def check_graphics(log, lead):
    """Every test checks what Black 2's sprite and icon code reads of the player's lead, through its boxed part, and
    that Black 2's VBlank tasks ran"""
    graphics = {e[1]: e[2] for e in log if e[0] == "graphics"}
    if set(graphics) != {0, 1}:
        return [f"graphics checks missing: {graphics}"]
    species, box_sex, rare, party_sex, icon, expected_icon = graphics[0]
    problems = []
    if species != lead["species"]:
        problems.append(f"the boxed lead is species {species}, not {lead['species']}")
    if box_sex != party_sex:
        problems.append(f"the boxed lead's sex {box_sex} is not the party Pokémon's {party_sex}")
    if bool(rare) != is_shiny(lead["personality"]):
        problems.append(f"the boxed lead's shininess is {rare}, not {is_shiny(lead['personality'])}")
    if icon != expected_icon:
        problems.append(f"the lead's icon is file {icon}, not {expected_icon}")
    if graphics[1][0] == 0:
        problems.append("no VBlank task ran")
    return problems


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("scenarios", nargs="*", help="scenarios to run (all by default): " + ", ".join(SCENARIOS))
    parser.add_argument("--rom", type=Path, default=ROOT / "build/heartgold.us.gen5/pokeheartgold.us.nds")
    parser.add_argument("--map", type=Path, default=ROOT / "build/heartgold.us.gen5/main.elf.xMAP")
    parser.add_argument("--show", action="store_true", help="print each battle's log")
    args = parser.parse_args()
    names = args.scenarios or list(SCENARIOS)
    if len(names) > 1:
        # DeSmuME starts once per process (a second start crashes): one process for each scenario
        import subprocess

        flags = ["--rom", str(args.rom), "--map", str(args.map)] + (["--show"] if args.show else [])
        codes = [subprocess.run([sys.executable, __file__, name, *flags]).returncode
                 for name in names]
        sys.exit(1 if any(codes) else 0)
    base = symbol_address(args.map, "gGen5Headless")
    failed = 0
    for name in names:
        emulator = Emulator(args.rom)
        try:
            problems = run(emulator, base, name, SCENARIOS[name], args.show)
        finally:
            emulator.close()
        print(f"{name}: {'ok' if not problems else 'FAILED'}")
        for problem in problems:
            print(f"    {problem}")
        failed += bool(problems)
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
