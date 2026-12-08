#!/usr/bin/env python3
"""Change the species (and form) of party Pokemon in a DeSmuME savestate, for testing new species and forms.

    SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy python3 tools/scripts/emu_set_party.py ROM STATE_IN STATE_OUT \
        SLOT=SPECIES[:FORM][@EXP][!ABILITY][%HP][^MOVE][&ITEM] ...

SLOT is the party slot (0-5) and must hold a Pokemon, or be the first empty one, which gets a copy of slot 0; SPECIES is a SPECIES_* name (include/constants/species*.h) or
a number, FORM a number, and EXP sets the experience points. ABILITY (an ABILITY_* name or a number) sets the
ability, HP the current HP, as in a battle where the ability works at low HP, and MOVE (a MOVE_* name or a number)
the first move, with 10 PP, and ITEM (an ITEM_* name or a number) the held item. Only these change: the level, stats, moves and nickname
stay, so the summary shows the new species' sprite, types and abilities with the old Pokemon's numbers. With EXP above
the current level's, the next battle won levels the Pokemon up to the level EXP gives (and evolves it). Use it from the field,
where the party in RAM is the one that counts; the change is saved with the game's own save.

The party is found by its header (6, then the count) followed by a Pokemon whose checksum is right; every copy
found (the save data and any buffer holding it) is changed. Each Pokemon is
decrypted and encrypted the way src/pokemon.c does it (GetSubstruct, MonEncryptSegment, CalcMonChecksum).
"""
import os
import re
import struct
import sys

from desmume.emulator import DeSmuME

ROOT = os.path.normpath(os.path.join(os.path.dirname(__file__), '..', '..'))
MAIN_RAM = (0x02000000, 0x02400000)
MON_SIZE = 236  # BoxPokemon (136) and the party part (100)
BLOCK_ORDERS = [  # GetSubstruct's offsets, indexed by (pid & 0x3E000) >> 13
    (0, 1, 2, 3), (0, 1, 3, 2), (0, 2, 1, 3), (0, 3, 1, 2), (0, 2, 3, 1), (0, 3, 2, 1),
    (1, 0, 2, 3), (1, 0, 3, 2), (2, 0, 1, 3), (3, 0, 1, 2), (2, 0, 3, 1), (3, 0, 2, 1),
    (1, 2, 0, 3), (1, 3, 0, 2), (2, 1, 0, 3), (3, 1, 0, 2), (2, 3, 0, 1), (3, 2, 0, 1),
    (1, 2, 3, 0), (1, 3, 2, 0), (2, 1, 3, 0), (3, 1, 2, 0), (2, 3, 1, 0), (3, 2, 1, 0),
    (0, 1, 2, 3), (0, 1, 3, 2), (0, 2, 1, 3), (0, 3, 1, 2), (0, 2, 3, 1), (0, 3, 2, 1),
    (1, 0, 2, 3), (1, 0, 3, 2),
]


def crypt(data, seed):
    words = list(struct.unpack('<%dH' % (len(data) // 2), data))
    for i in range(len(words)):
        seed = (seed * 1103515245 + 24691) & 0xFFFFFFFF
        words[i] ^= seed >> 16
    return struct.pack('<%dH' % len(words), *words)


def checksum(blocks):
    return sum(struct.unpack('<64H', blocks)) & 0xFFFF


def block_offset(pid, which):
    return BLOCK_ORDERS[(pid & 0x3E000) >> 13][which] * 32


def species_ids():
    ids = {}
    for name in ('include/constants/species.h', 'include/constants/species_expanded.h', 'include/constants/abilities.h',
                 'include/constants/moves.h', 'include/constants/items.h'):
        path = os.path.join(ROOT, name)
        if os.path.exists(path):
            for m in re.finditer(r'#define ((?:SPECIES|ABILITY|MOVE|ITEM)_\w+)\s+(\d+)', open(path).read()):
                ids.setdefault(m.group(1), int(m.group(2)))
    return ids


def valid_mon(mon):
    pid, _, chk = struct.unpack_from('<IHH', mon)
    return pid != 0 and checksum(crypt(mon[8:136], chk)) == chk


def find_parties(ram):
    found = []
    for m in re.finditer(re.escape(struct.pack('<I', 6)), ram):
        at = m.start()
        if at % 4 or at + 8 + MON_SIZE > len(ram):
            continue
        count = struct.unpack_from('<I', ram, at + 4)[0]
        if 1 <= count <= 6 and valid_mon(ram[at + 8:at + 8 + MON_SIZE]):
            found.append((at, count))
    if not found:
        raise SystemExit('party not found')
    return found


def main():
    rom, state_in, state_out = sys.argv[1:4]
    ids = species_ids()
    emu = DeSmuME()
    emu.open(rom)
    emu.savestate.load_file(state_in)
    ram = emu.memory.unsigned[MAIN_RAM[0]:MAIN_RAM[1]]
    for at, count in find_parties(ram):
        print('party at 0x%08X, %d Pokemon' % (MAIN_RAM[0] + at, count))
        set_party(emu, ram, at, count, ids)
    emu.savestate.save_file(state_out)


def set_party(emu, ram, at, count, ids):
    for arg in sys.argv[4:]:
        slot, _, what = arg.partition('=')
        slot = int(slot)
        what, _, item = what.partition('&')
        what, _, move = what.partition('^')
        what, _, hp = what.partition('%')
        what, _, ability = what.partition('!')
        what, _, exp = what.partition('@')
        species, _, form = what.partition(':')
        species = ids[species] if species in ids else int(species)
        assert slot <= count, 'slot %d is empty' % slot
        base = at + 8 + slot * MON_SIZE
        if slot == count:
            first = bytes(ram[at + 8:at + 8 + MON_SIZE])
            emu.memory.unsigned[MAIN_RAM[0] + base:MAIN_RAM[0] + base + MON_SIZE:1] = first
            count += 1
            emu.memory.unsigned[MAIN_RAM[0] + at + 4:MAIN_RAM[0] + at + 8:1] = struct.pack('<I', count)
            ram = ram[:base] + first + ram[base + MON_SIZE:]
        mon = bytearray(ram[base:base + 136])
        pid, flags, chk = struct.unpack_from('<IHH', mon)
        blocks = bytearray(crypt(bytes(mon[8:136]), chk))
        a = block_offset(pid, 0)
        old = struct.unpack_from('<H', blocks, a)[0]
        struct.pack_into('<H', blocks, a, species)
        if exp:
            struct.pack_into('<I', blocks, a + 8, int(exp))
        if item:
            struct.pack_into('<H', blocks, a + 2, ids[item] if item in ids else int(item))
        if ability:
            blocks[a + 13] = ids[ability] if ability in ids else int(ability)
        if move:
            b = block_offset(pid, 1)
            struct.pack_into('<H', blocks, b, ids[move] if move in ids else int(move))
            blocks[b + 8] = 10
        if form:
            b = block_offset(pid, 1) + 0x18
            blocks[b] = (blocks[b] & 0x07) | (int(form) << 3)
        chk = checksum(bytes(blocks))
        struct.pack_into('<H', mon, 6, chk)
        mon[8:136] = crypt(bytes(blocks), chk)
        emu.memory.unsigned[MAIN_RAM[0] + base:MAIN_RAM[0] + base + 136:1] = bytes(mon)
        if hp:
            # The party part (status, level, ball capsule, HP, ...) is encrypted with the personality.
            party = bytearray(crypt(bytes(ram[base + 136:base + MON_SIZE]), pid))
            struct.pack_into('<H', party, 6, int(hp))
            emu.memory.unsigned[MAIN_RAM[0] + base + 136:MAIN_RAM[0] + base + MON_SIZE:1] = crypt(bytes(party), pid)
        print('slot %d: species %d -> %d%s%s%s%s' % (slot, old, species, ', form %s' % form if form else '',
                                                    ', exp %s' % exp if exp else '',
                                                    ', ability %s' % ability if ability else '',
                                                    ', HP %s' % hp if hp else '') + (', item %s' % item if item else ''))


if __name__ == '__main__':
    main()
