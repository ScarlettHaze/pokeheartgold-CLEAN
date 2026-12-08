#!/usr/bin/env python3
"""Put items in the Bag in a DeSmuME savestate, for testing new items.

    SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy python3 tools/scripts/emu_add_items.py ROM STATE_IN STATE_OUT \
        POCKET:ITEM[:QUANTITY] ...

POCKET is items or key (the general and Key Items pockets), ITEM an ITEM_* name (include/constants/items.h) or a
number, QUANTITY 1 if left out. Each item goes in the first empty slot of its pocket. Use it from the field, as
emu_set_party.py.

The Bag (include/bag_types_def.h) is found as a run of pockets whose slots all hold an item ID up to ITEM_MAX and a
quantity up to 999, empty slots last, with at least one item; the Bag shifted by whole slots passes too, so an offset
inside a Bag already found is skipped.
"""
import os
import re
import struct
import sys

from desmume.emulator import DeSmuME

ROOT = os.path.normpath(os.path.join(os.path.dirname(__file__), '..', '..'))
MAIN_RAM = (0x02000000, 0x02400000)
# The pockets in Bag order, with their sizes (include/constants/items.h).
POCKETS = [('items', 165), ('key', 50), ('tms', 101), ('mail', 12), ('medicine', 40), ('berries', 64),
           ('balls', 24), ('battle', 30)]
ITEM_MAX = 564  # with GEN5_BATTLE_ITEMS


def item_ids():
    text = open(os.path.join(ROOT, 'include/constants/items.h')).read()
    return {m.group(1): int(m.group(2)) for m in re.finditer(r'#define (ITEM_\w+)\s+(\d+)\b', text)}


def pocket_ok(ram, at, size):
    empty = False
    for i in range(size):
        item, quantity = struct.unpack_from('<HH', ram, at + 4 * i)
        if item == 0:
            if quantity:
                return False
            empty = True
        elif empty or item > ITEM_MAX or quantity == 0 or quantity > 999:
            return False
    return True


def find_bags(ram):
    total = 4 * sum(size for _, size in POCKETS)
    starts = [4 * sum(size for _, size in POCKETS[:k]) for k in range(len(POCKETS))]
    found = []
    for at in range(0, len(ram) - total, 4):
        # Some pocket's first slot holds an item (a quick test before checking every slot).
        if not any(ram[at + start] or ram[at + start + 1] for start in starts):
            continue
        offset = at
        for _, size in POCKETS:
            if not pocket_ok(ram, offset, size):
                break
            offset += 4 * size
        else:
            found.append(at)
    # A sparse Bag also passes shifted by a slot or more: keep the first offset of each Bag.
    bags = []
    for at in found:
        if not bags or at >= bags[-1] + total:
            bags.append(at)
    found = bags
    if not found:
        raise SystemExit('Bag not found')
    return found


def main():
    rom, state_in, state_out = sys.argv[1:4]
    ids = item_ids()
    emu = DeSmuME()
    emu.open(rom)
    emu.savestate.load_file(state_in)
    ram = emu.memory.unsigned[MAIN_RAM[0]:MAIN_RAM[1]]
    for bag in find_bags(ram):
        print('Bag at 0x%08X' % (MAIN_RAM[0] + bag))
        for arg in sys.argv[4:]:
            pocket, item, *quantity = arg.split(':')
            item = ids[item] if item in ids else int(item)
            at = bag + 4 * sum(size for name, size in POCKETS[:[n for n, _ in POCKETS].index(pocket)])
            while struct.unpack_from('<H', ram, at)[0] != 0:
                at += 4
            slot = struct.pack('<HH', item, int(quantity[0]) if quantity else 1)
            emu.memory.unsigned[MAIN_RAM[0] + at:MAIN_RAM[0] + at + 4:1] = slot
            ram = ram[:at] + slot + ram[at + 4:]
            print('  %s: item %d' % (pocket, item))
    emu.savestate.save_file(state_out)


if __name__ == '__main__':
    main()
