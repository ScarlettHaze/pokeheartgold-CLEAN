#!/usr/bin/env python3
"""Make files/species_expansion/bw_battle_bg.bin (a NARC), Black/White's 3D battle backgrounds (BW_BATTLE_BACKGROUNDS).

    make_bw_battle_bg.py BATTGRA_NARC BATT_BG_TBL_NARC OUT_NARC

BATTGRA_NARC is Black/White's battle models (in its source, resource/battle/battgra_wb.narc) and BATT_BG_TBL_NARC its
tables of which models make each background and platform (resource/battle/batt_bg_tbl/batt_bg_tbl.narc).

Member 0 of the archive written is the table src/battle/bw_battle_bg.inc reads; the others are the models and their
animations, as Black/White has them. The table has, for each of this game's backgrounds (BattleBg), then for each of
its terrains (Terrain), four seasons, and for each, the members of the model and of its joint, texture and material
animations (0 when there is none): one model for a background, two for a platform (the player's, then the enemy's).
Black/White's season goes with the month, as in that game.
"""
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bw_pokegra as bw  # noqa: E402  (narc_members)

NO_FILE = 0xFFFF
SEASONS = 4
TYPES = 4  # model, joint, texture and material animations

# Black/White's backgrounds (batt_bg_tbl.h, BATT_FIELD_ID_*) and platforms (BATT_BG_OBONID_*).
GRASS, GRASS_SEASONS, CITY, CITY_SEASONS, CAVE, DARK_CAVE, FOREST, MOUNTAIN, SEA, INDOOR, DESERT = range(11)
GHOST_ROOM, FIGHTING_ROOM, DARK_ROOM, PSYCHIC_ROOM, N_ROOM, GHETSIS_ROOM, CHAMPION_ROOM = range(12, 19)
(GROUND, GROUND_SEASONS, FLOOR, FLOOR_INDOORS, CAVE_FLOOR, LAWN, LAWN_SEASONS, ROCK, WATER, WATER_INDOORS, SAND,
 SAND_INDOORS, MARSH, ICE, PALACE, GHOST_STAGE, FIGHTING_STAGE, DARK_STAGE, PSYCHIC_STAGE, N_STAGE, GHETSIS_STAGE,
 CHAMPION_STAGE, TALL_GRASS_SEASONS, TALL_GRASS, ASPHALT, LEAVES) = range(26)

# This game's backgrounds (BattleBg): Black/White's background, and its season when it has none of its own.
BACKGROUNDS = [
    (GRASS_SEASONS, None),  # BATTLE_BG_GENERAL
    (SEA, None),  # OCEAN
    (CITY_SEASONS, None),  # CITY
    (FOREST, None),  # FOREST
    (MOUNTAIN, None),  # MOUNTAIN
    (GRASS_SEASONS, 3),  # SNOW: winter
    (INDOOR, None),  # BUILDING_1
    (INDOOR, None),  # BUILDING_2
    (INDOOR, None),  # BUILDING_3
    (CAVE, None),  # CAVE_1
    (DARK_CAVE, None),  # CAVE_2
    (CAVE, None),  # CAVE_3
    (PSYCHIC_ROOM, None),  # WILL
    (GHOST_ROOM, None),  # KOGA
    (FIGHTING_ROOM, None),  # BRUNO
    (DARK_ROOM, None),  # KAREN
    (CHAMPION_ROOM, None),  # LANCE
    (GHETSIS_ROOM, None),  # DISTORTION_WORLD
    (INDOOR, None),  # BATTLE_TOWER
    (INDOOR, None),  # BATTLE_FACTORY
    (INDOOR, None),  # BATTLE_ARCADE
    (INDOOR, None),  # BATTLE_CASTLE
    (INDOOR, None),  # BATTLE_HALL
]

# This game's terrains (Terrain): Black/White's platform, and its season when it has none of its own.
TERRAINS = [
    (GROUND_SEASONS, None),  # TERRAIN_PLAIN
    (SAND, None),  # SAND
    (TALL_GRASS_SEASONS, None),  # GRASS
    (MARSH, None),  # PUDDLE
    (ROCK, None),  # MOUNTAIN
    (CAVE_FLOOR, None),  # CAVE
    (GROUND_SEASONS, 3),  # SNOW: winter
    (WATER, None),  # WATER
    (ICE, None),  # ICE
    (FLOOR_INDOORS, None),  # BUILDING
    (MARSH, None),  # GREAT_MARSH
    (GROUND, None),  # UNKNOWN
    (PSYCHIC_STAGE, None),  # WILL
    (GHOST_STAGE, None),  # KOGA
    (FIGHTING_STAGE, None),  # BRUNO
    (DARK_STAGE, None),  # KAREN
    (CHAMPION_STAGE, None),  # LANCE
    (GHETSIS_STAGE, None),  # DISTORTION_WORLD
    (FLOOR_INDOORS, None),  # BATTLE_TOWER
    (FLOOR_INDOORS, None),  # BATTLE_FACTORY
    (FLOOR_INDOORS, None),  # BATTLE_ARCADE
    (FLOOR_INDOORS, None),  # BATTLE_CASTLE
    (FLOOR_INDOORS, None),  # BATTLE_HALL
    (GHETSIS_STAGE, None),  # GIRATINA
]


def write_narc(path, files):
    fat = b''
    img = b''
    for f in files:
        start = len(img)
        img += f
        fat += struct.pack('<II', start, len(img))
        img += b'\xff' * (-len(img) % 4)
    btaf = b'BTAF' + struct.pack('<IHH', 12 + len(fat), len(files), 0) + fat
    btnf = b'BTNF' + struct.pack('<IIHH', 16, 4, 0, 1)
    gmif = b'GMIF' + struct.pack('<I', 8 + len(img)) + img
    total = 16 + len(btaf) + len(btnf) + len(gmif)
    open(path, 'wb').write(b'NARC' + struct.pack('<HHIHH', 0xFFFE, 0x0100, total, 16, 3) + btaf + btnf + gmif)


def main():
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    models = bw.narc_members(open(sys.argv[1], 'rb').read())
    tables = bw.narc_members(open(sys.argv[2], 'rb').read())
    bg_table, stage_table = tables[1], tables[2]
    files = [b'']  # member 0, the table
    members = {}

    def member(f):
        if f == NO_FILE:
            return 0
        if f not in members:
            members[f] = len(files)
            files.append(bw.decompress(models[f]))
        return members[f]

    table = b''
    for field, fixed_season in BACKGROUNDS:
        t = struct.unpack_from('<32H', bg_table, field * 64)  # [type][season], seasons then animations
        for season in range(SEASONS):
            s = fixed_season if fixed_season is not None else season
            if t[s] == NO_FILE:
                s = 0
            table += struct.pack('<4H', *(member(t[k * 8 + s]) for k in range(TYPES)))
    for stage, fixed_season in TERRAINS:
        t = struct.unpack_from('<33H', stage_table, stage * 66)[1:]  # [type][season * 2 + side]
        for season in range(SEASONS):
            s = fixed_season if fixed_season is not None else season
            if t[s * 2] == NO_FILE:
                s = 0
            for side in range(2):
                table += struct.pack('<4H', *(member(t[k * 8 + s * 2 + side]) for k in range(TYPES)))
    files[0] = table
    write_narc(sys.argv[3], files)
    print('wrote %s: %d members, %d bytes' % (sys.argv[3], len(files), os.path.getsize(sys.argv[3])))


if __name__ == '__main__':
    main()
