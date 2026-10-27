#!/usr/bin/env python3
"""Import the species that EXPANDED_SPECIES adds from an hg-engine checkout.

    import_species.py HG_ENGINE_DIR [OUT_JSON]

Reads files/species_expansion/selection.txt (National Dex numbers) and hg-engine's data/Species.c, Evolutions.c,
BaseExperienceTable.c, IconPaletteTable.c, HeightTable.c, SpriteOffsets.c, FollowerProperties.c, BabyMons.c and
data/learnsets/learnsets.json (and files/species_expansion/body_shapes.json for the Pokedex body shapes), and writes
files/species_expansion/species.json: one record per new species, already in this decomp's names, with stand-ins
(files/species_expansion/standins.json) for the moves, abilities, items and evolution methods this game doesn't
have. Every stand-in used is listed in the record's "notes", so the data can be reviewed and redone later.

New species get IDs from 494 (after Arceus) up, in National Dex order, so the ID is the National Dex number up to
#818; "dexNo" keeps the real number. EXPANDED_SPECIES moves the eggs and the form IDs after the last new species.
"""
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(__file__))
from c_initializers import read_table

ROOT = os.path.normpath(os.path.join(os.path.dirname(__file__), '..', '..'))
FIRST_NEW_ID = 494  # right after Arceus; EXPANDED_SPECIES moves the eggs and form IDs after the new species
HG_ID_OFFSET = 50  # hg-engine's species ID is the National Dex number + 50 from Victini on


def norm(name):
    return name.replace('_', '')


def defines(path, prefix):
    text = open(os.path.join(ROOT, path)).read()
    names = re.findall(r'#define (%s\w+)\s' % prefix, text)
    return {norm(n): n for n in names}


def gen5_types(types, notes):
    """The Fairy type isn't in this game: a Pokémon that got it in Gen 6 (Cottonee, Whimsicott) keeps its Gen 5
    typing, its other type alone."""
    if 'TYPE_FAIRY' not in types:
        return list(types)
    other = [t for t in types if t != 'TYPE_FAIRY'] or ['TYPE_NORMAL']
    notes.append('type TYPE_FAIRY dropped')
    return [other[0], other[0]]


def read_selection():
    numbers = []
    for line in open(os.path.join(ROOT, 'files/species_expansion/selection.txt')):
        line = line.split('#')[0].strip()
        if not line:
            continue
        first, _, last = line.partition('-')
        numbers += range(int(first), int(last or first) + 1)
    return numbers


NUM_EGGS = 2  # SPECIES_EGG, SPECIES_BAD_EGG
NUM_RETAIL_FORMS = 12  # SPECIES_DEOXYS_ATK to SPECIES_ROTOM_MOW


def own_overworld(hg, form_dir, base_dir):
    """Whether hg-engine has a following Pokemon sprite of a form's own: some are Bulbasaur placeholders (the
    Paldean Tauros) or the normal form's (Partner Pikachu); those forms follow as the normal form."""
    from PIL import Image
    sprites = os.path.join(hg, 'data', 'graphics', 'sprites')

    def pixels(name):
        return Image.open(os.path.join(sprites, name, 'overworld.png')).convert('RGBA').tobytes()
    own = pixels(form_dir)
    return own != pixels('bulbasaur') and own != pixels(base_dir)


LEARNSET_OF = {'SPECIES_DARMANITAN_ZEN_MODE_GALARIAN': 'SPECIES_DARMANITAN_GALARIAN'}


def read_forms():
    forms = []
    for line in open(os.path.join(ROOT, 'files/species_expansion/forms.txt'), encoding='utf-8'):
        line = line.split('#')[0].split()
        if line:
            forms.append((line[0], int(line[1]), line[2]))
    return forms


def gender_ratio(value):
    # GENDER_RATIO(frac) is (u8)(frac * 254.75): the middle of the step gives back exactly value.
    return {0: 0.0, 31: 0.125, 63: 0.25, 127: 0.5, 191: 0.75, 254: 1.0, 255: 2.0}.get(value, round((value + 0.5) / 254.75, 6))


FOLLOWER_VALUES = {'OVERWORLD_CAN_ENTER': 0, 'OVERWORLD_NO_ENTRY': 1, 'OVERWORLD_BOUNCE_FAST': 0x00,
                   'OVERWORLD_BOUNCE_MED': 0x10, 'OVERWORLD_BOUNCE_SLOW': 0x11}


def follower(props):
    # tp_param.csv: too_tall is hg-engine's size (can't go indoors), and its bounce byte holds unk2_0 (low nibble) and
    # hover (high nibble).
    value = {k: FOLLOWER_VALUES.get(v, v) if isinstance(v, str) else v for k, v in props.items()}
    bounce = value.get('bounce', 0)
    return {'unk0': value.get('unk0', 0), 'tooTall': bool(value.get('size', 0)), 'unk2_0': bool(bounce & 0xF),
            'hover': bool(bounce >> 4), 'unk3': value.get('unk3', 0)}


def main():
    hg = sys.argv[1]
    out_path = sys.argv[2] if len(sys.argv) > 2 else os.path.join(ROOT, 'files/species_expansion/species.json')
    standins = json.load(open(os.path.join(ROOT, 'files/species_expansion/standins.json')))
    # hg-engine gives every new species the quadruped body shape; body_shapes.json has the real ones.
    body_shapes = json.load(open(os.path.join(ROOT, 'files/species_expansion/body_shapes.json')))['bodyTypes']

    abilities = defines('include/constants/abilities.h', 'ABILITY_')
    items = defines('include/constants/items.h', 'ITEM_')
    moves = defines('include/constants/moves.h', 'MOVE_')
    tutors = defines('include/constants/moves.h', 'TUTOR_')
    egg_groups = defines('include/constants/pokemon.h', 'EGG_GROUP_')
    old_species = defines('include/constants/species.h', 'SPECIES_')
    item_c = open(os.path.join(ROOT, 'src/item.c')).read()
    tm_block = item_c[item_c.index('sTMHMMoves[] = {'):]
    tm_moves = re.findall(r'(MOVE_\w+),\s*// (TM|HM)(\d+)', tm_block[:tm_block.index('};')])
    tm_by_move = {m: (kind, int(n)) for m, kind, n in tm_moves}

    hg_species_h = open(os.path.join(hg, 'include/constants/species.h')).read()
    hg_name = {int(v): k for k, v in re.findall(r'#define (SPECIES_\w+)\s+(\d+)\b', hg_species_h)}
    data = os.path.join(hg, 'data')
    species_data = read_table(open(os.path.join(data, 'Species.c')).read(), 'sSpeciesData')
    evolutions = read_table(open(os.path.join(data, 'Evolutions.c')).read(), '__data')
    base_exp = read_table(open(os.path.join(data, 'BaseExperienceTable.c')).read(), 'BaseExperienceTable')
    icon_pal = read_table(open(os.path.join(data, 'IconPaletteTable.c')).read(), 'gIconPalTable')
    heights = read_table(open(os.path.join(data, 'HeightTable.c')).read(), '__data')
    sprite_anims = read_table(open(os.path.join(data, 'SpriteOffsets.c')).read(), '__data')
    follower_props = read_table(open(os.path.join(data, 'FollowerProperties.c')).read(), 'FollowerProperties')
    hidden_abilities = read_table(open(os.path.join(data, 'HiddenAbilityTable.c')).read(), 'HiddenAbilityTable')
    babies = read_table(open(os.path.join(data, 'BabyMons.c')).read(), 'sBabyMons')
    learnsets = json.load(open(os.path.join(data, 'learnsets/learnsets.json')))

    selection = read_selection()
    new_ids = {}
    for k, dex in enumerate(selection):
        new_ids[hg_name[dex + HG_ID_OFFSET]] = FIRST_NEW_ID + k

    def species_ref(name, notes):
        """A species constant as this decomp names it, or None."""
        name = re.sub(r'MON_WITH_FORM\((SPECIES_\w+)\s*,.*\)', r'\1', name)
        if name in new_ids:
            return name
        if norm(name) in old_species:
            return old_species[norm(name)]
        notes.append('dropped a reference to %s' % name)
        return None

    def ability(name, notes):
        if name == 'ABILITY_NONE' or norm(name) in abilities:
            return abilities.get(norm(name), 'ABILITY_NONE')
        new = standins['abilities'].get(name)
        if new is None:
            sys.exit('import_species.py: no stand-in for %s' % name)
        notes.append('%s -> %s' % (name, new))
        return abilities[norm(new)]

    def item(name, notes):
        if name == 'ITEM_NONE' or norm(name) in items:
            return items.get(norm(name), 'ITEM_NONE')
        notes.append('held item %s dropped' % name)
        return 'ITEM_NONE'

    def move(name):
        return moves.get(norm(name))

    def evolutions_of(name, notes):
        evos = []
        extra = standins['evolutions'].get(name)
        source = extra if extra is not None else [e for e in evolutions.get(name, {'entries': []})['entries']
                                                   if e[0] != 'EVO_NONE']
        if extra is not None:
            notes.append('evolutions from standins.json')
        for method, param, target in source:
            target = species_ref(target, notes)
            if target is None:
                continue
            if target in [e['target'] for e in evos]:
                continue  # an alternative way to the same Pokémon (Linking Cord, a form)
            method, param = convert_evolution(method, param, standins, items, moves, notes)
            if method is None:
                continue
            evos.append({'method': method, 'param': param, 'target': target})
        return evos

    def moves_of(learnset, notes):
        level_moves = []
        for lm in learnset.get('LevelMoves', []):
            m = move(lm['Move'])
            if m is None:
                notes.append('level move %s dropped' % lm['Move'])
                continue
            level_moves.append([max(lm['Level'], 1), m])
        if not level_moves:
            level_moves = [[1, 'MOVE_TACKLE']]
            notes.append('no level moves left: Tackle')
        tms, hms = [], []
        for mv in learnset.get('MachineMoves', []):
            m = move(mv)
            if m in tm_by_move:
                kind, number = tm_by_move[m]
                (tms if kind == 'TM' else hms).append(number)
        egg_moves = [move(m) for m in learnset.get('EggMoves', []) if move(m)]
        tutor_moves = [tutors[norm('TUTOR' + m[len('MOVE'):])] for m in learnset.get('TutorMoves', [])
                       if norm('TUTOR' + m[len('MOVE'):]) in tutors]
        return level_moves, tms, hms, egg_moves, tutor_moves

    def personal_of(name, short, tms, hms, notes, base=None):
        sd = species_data[name]['speciesData']
        color = BODY_COLORS.get(sd['bodyColor'])
        if color is None:  # hg-engine has a few placeholders (Hisuian Lilligant: BODY_COLOR_EGG)
            color = BODY_COLORS[species_data[base]['speciesData']['bodyColor']]
            notes.append('body colour %s -> that of %s' % (sd['bodyColor'], base))
        stats = sd['baseStats']
        return {
            'species': short,
            'hp': stats['hp'], 'atk': stats['attack'], 'def': stats['defense'], 'speed': stats['speed'],
            'spatk': stats['spAttack'], 'spdef': stats['spDefense'],
            'types': gen5_types(sd['types'], notes),
            'catchRate': sd['catchRate'],
            'expYield': min(base_exp.get(name, 0), 255),
            'hp_yield': sd['evYields']['hp'], 'atk_yield': sd['evYields']['attack'],
            'def_yield': sd['evYields']['defense'], 'speed_yield': sd['evYields']['speed'],
            'spatk_yield': sd['evYields']['spAttack'], 'spdef_yield': sd['evYields']['spDefense'],
            'items': [item(sd['wildHeldItems']['common'], notes), item(sd['wildHeldItems']['rare'], notes)],
            'genderRatio': gender_ratio(sd['genderRatio']),
            'eggCycles': sd['hatchCycles'],
            'friendship': sd['baseFriendship'],
            'growthRate': sd['expRate'][len('GROWTH_'):],
            'eggGroups': [egg_groups.get(norm(g), 'EGG_GROUP_UNDISCOVERED') for g in sd['eggGroups']],
            'abilities': with_hidden_ability(dedupe_abilities([ability(a, notes) for a in sd['abilities']]),
                                             hidden_abilities.get(name), standins, notes),
            'greatMarshRate': sd['safariFleeRate'],
            'color': color,
            'flip': sd['flipSprite'],
            'tms': sorted(tms),
            'hms': sorted(hms),
        }

    records = []
    for name, new_id in new_ids.items():
        notes = []
        entry = species_data[name]
        text = entry['textData']
        metrics = dict(entry['metricsData'])
        short = name[len('SPECIES_'):]
        evos = evolutions_of(name, notes)
        level_moves, tms, hms, egg_moves, tutor_moves = moves_of(learnsets.get(name, {}), notes)

        dex_no = next(d for d in selection if hg_name[d + HG_ID_OFFSET] == name)
        metrics['bodyType'] = body_shapes[str(dex_no)]

        records.append({
            'id': new_id,
            'dexNo': dex_no,
            'species': short,
            'constant': name,
            'hgName': name,
            'name': text['name'].upper(),
            'category': text['classification'],
            'pokedexEntry': text['pokedexEntry'],
            'heightText': text['height'],
            'weightText': text['weight'],
            'personal': personal_of(name, short, tms, hms, notes),
            'evolutions': evos,
            'levelMoves': level_moves,
            'eggMoves': egg_moves,
            'tutorMoves': tutor_moves,
            'baby': species_ref(babies.get(name, name), notes) or name,
            'iconPalette': icon_pal.get(name, 0),
            'spriteHeights': heights.get(name, [0, 0, 0, 0]),
            'spriteAnim': sprite_anims[name],
            'follower': follower(follower_props.get(name, {})),
            'metrics': metrics,
            'graphics': 'data/graphics/sprites/' + graphics_dir(short),
            'notes': notes,
        })

    # The forms (forms.txt): each gets a data entry after the retail forms, like the retail forms that change stats.
    # A form without its own learnset in hg-engine (the look-only ones) takes its species' learnset.
    forms = []
    first_form_id = FIRST_NEW_ID + len(records) + NUM_EGGS + NUM_RETAIL_FORMS
    retail_ids = {m.group(1): int(m.group(2)) for m in re.finditer(r'#define (SPECIES_\w+)\s+(\d+)\b',
                  open(os.path.join(ROOT, 'include/constants/species.h')).read())}

    def species_id(base):
        constant = 'SPECIES_' + base
        return new_ids[constant] if constant in new_ids else retail_ids[old_species[norm(constant)]]

    # As in the retail game, the forms of a species have consecutive IDs: sort by species, then form.
    for base, form_no, hg_form in sorted(read_forms(), key=lambda f: (species_id(f[0]), f[1])):
        notes = []
        base_constant = 'SPECIES_' + base
        if base_constant not in new_ids and norm(base_constant) not in old_species:
            sys.exit('import_species.py: forms.txt names an unknown species %s' % base)
        name = 'SPECIES_' + hg_form
        if name not in species_data:
            sys.exit('import_species.py: hg-engine has no %s' % name)
        short = hg_form
        evos = evolutions_of(name, notes)
        # Galarian Zen Mode Darmanitan has no learnset of its own in hg-engine; it is a Galarian Darmanitan.
        learnset_name = name if name in learnsets else LEARNSET_OF.get(name, 'SPECIES_' + base)
        if learnset_name != name:
            notes.append('learnset of %s' % learnset_name[len('SPECIES_'):])
        level_moves, tms, hms, egg_moves, tutor_moves = moves_of(learnsets.get(learnset_name, {}), notes)
        forms.append({
            'id': first_form_id + len(forms),
            'species': short,
            'constant': name,
            'baseSpecies': base_constant if base_constant in new_ids else old_species[norm(base_constant)],
            'form': form_no,
            'personal': personal_of(name, short, tms, hms, notes, 'SPECIES_' + base),
            'evolutions': evos,
            'levelMoves': level_moves,
            'tutorMoves': tutor_moves,
            'iconPalette': icon_pal.get(name, 0),
            'spriteHeights': heights.get(name, [0, 0, 0, 0]),
            'spriteAnim': sprite_anims[name],
            'follower': follower(follower_props.get(name, {})),
            'graphics': 'data/graphics/sprites/' + graphics_dir(short),
            'overworld': own_overworld(hg, graphics_dir(short), graphics_dir(base)),
            'notes': notes,
        })

    # Evolutions this adds to Pokémon already in the game (to the new species).
    old_evolutions = []
    for base, evos in standins['oldSpeciesEvolutions'].items():
        notes = []
        out = []
        for method, param, target in evos:
            method, param = convert_evolution(method, param, standins, items, moves, notes)
            out.append({'method': method, 'param': param, 'target': target})
        old_evolutions.append({'baseSpecies': base, 'evos': out})

    json.dump({'firstId': FIRST_NEW_ID, 'species': records, 'forms': forms, 'oldSpeciesEvolutions': old_evolutions},
              open(out_path, 'w'), indent=1, ensure_ascii=False)
    print('wrote %d species and %d forms to %s' % (len(records), len(forms), out_path))


BODY_COLORS = {'BODY_COLOR_RED': 0, 'BODY_COLOR_BLUE': 1, 'BODY_COLOR_YELLOW': 2, 'BODY_COLOR_GREEN': 3,
               'BODY_COLOR_BLACK': 4, 'BODY_COLOR_BROWN': 5, 'BODY_COLOR_PURPLE': 6, 'BODY_COLOR_GRAY': 7,
               'BODY_COLOR_WHITE': 8, 'BODY_COLOR_PINK': 9}


def with_hidden_ability(pair, hidden, standins, notes):
    """The game has no hidden abilities: one listed in standins.json's hiddenAbilitiesInSlotTwo (Zen Mode, which the
    battle code knows) takes an empty second slot."""
    if pair[1] == 'ABILITY_NONE' and hidden in standins.get('hiddenAbilitiesInSlotTwo', []):
        notes.append('hidden ability %s in the second slot' % hidden)
        return [pair[0], hidden]
    return pair


def dedupe_abilities(pair):
    """A stand-in can make both abilities the same: keep one."""
    return [pair[0], 'ABILITY_NONE' if pair[1] == pair[0] else pair[1]]


def graphics_dir(short):
    return short.lower()


def convert_evolution(method, param, standins, items, moves, notes):
    """hg-engine's method and parameter as one this game has (or one EXPANDED_SPECIES adds)."""
    same = {'EVO_LEVEL', 'EVO_TRADE', 'EVO_FRIENDSHIP', 'EVO_LEVEL_MALE', 'EVO_LEVEL_FEMALE', 'EVO_FRIENDSHIP_DAY',
            'EVO_FRIENDSHIP_NIGHT', 'EVO_LEVEL_DAY', 'EVO_LEVEL_NIGHT', 'EVO_OTHER_PARTY_MON',
            'EVO_LEVEL_ATK_GT_DEF', 'EVO_LEVEL_ATK_EQ_DEF', 'EVO_LEVEL_ATK_LT_DEF'}
    item_methods = {'EVO_STONE', 'EVO_TRADE_ITEM', 'EVO_ITEM_DAY', 'EVO_ITEM_NIGHT', 'EVO_STONE_MALE',
                    'EVO_STONE_FEMALE'}
    if method == 'EVO_TRADE_SPECIFIC_MON':
        notes.append('trade with a specific Pokémon -> trade')
        return 'EVO_TRADE', 0
    if method in same:
        if isinstance(param, str) and param.startswith('SPECIES_'):
            param = re.sub(r'MON_WITH_FORM\((SPECIES_\w+)\s*,.*\)', r'\1', param)
        return method, param
    if method in item_methods:
        if norm(param) in items:
            return method, items[norm(param)]
        new = standins['items'].get(param)
        if new is None:
            notes.append('evolution with %s dropped' % param)
            return None, None
        notes.append('%s -> %s' % (param, new))
        return method, new
    if method == 'EVO_HAS_MOVE':
        if norm(param) in moves:
            return method, moves[norm(param)]
        notes.append('evolution knowing %s -> level %d' % (param, standins['moveEvolutionLevel']))
        return 'EVO_LEVEL', standins['moveEvolutionLevel']
    new = standins['methods'].get(method)
    if new is None:
        sys.exit('import_species.py: no stand-in for evolution method %s' % method)
    notes.append('%s %s -> %s %s' % (method, param, new[0], new[1] if new[1] is not None else param))
    return new[0], (new[1] if new[1] is not None else param)


if __name__ == '__main__':
    main()
