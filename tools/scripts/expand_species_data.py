#!/usr/bin/env python3
"""Add the new species of EXPANDED_SPECIES (include/expansion_config.h) to one of the game's data files.

    expand_species_data.py SPECIES_JSON IN OUT [LEVEL_UP_MOVES_MAX]

SPECIES_JSON is files/species_expansion/species.json (tools/scripts/import_species.py). IN is the retail file and OUT
gets a copy with the new species added where the game looks them up; IN's file name says what it is:

    personal.json, wotbl.json            entries by species ID: the new species go after Arceus, ahead of the eggs
                                         and forms (include/constants/species_expanded.h)
    evo.json                             evolutions of the new species, and the old species' new evolutions
    kowaza_list.json, waza_oshie.json    egg moves; tutor moves (one entry per species and form, eggs left out)
    height.json, johtozukan.json         by species ID up to the last species
    performance.json                     Pokeathlon stats, one record per species and form: the new species' records
                                         go at the end (see GetPokeathlonPerformanceIndex in src/pokemon.c)
    zukan_data.json                      Pokedex heights, weights, body shapes and the search lists
    zukan_hw_data_1_*.bin                Pokedex search areas, one byte per species
    a180_retail.dat                      battle sprite animations (files/a/1/8/0), one record per species in member 0,
                                         then one per new form at its ID
    tp_param.csv                         following Pokemon parameters, one row per model: the new species' models go at
                                         the end (SpeciesToOverworldModelIndexOffset in src/follow_mon.c), then those
                                         of the forms with their own (FollowMon_GetNewFormModelIndex)
    pms_retail.dat                       the species an egg hatches as (files/poketool/personal/pms.narc, not an
                                         archive): one u16 per species, egg and form
    msg_NNNN.gmm                         the per-species text banks: names, categories, Pokedex entries, heights,
                                         weights
"""
import html
import json
import os
import re
import struct
import sys

LAST_RETAIL_SPECIES = 493  # SPECIES_ARCEUS
# LEVEL_UP_LEARNSET_MAX less the terminator: 20 (wotbl.mk passes it)
LEVEL_UP_MOVES_MAX = 20
EGG_MOVES_MAX = 16  # MAX_EGG_MOVES
EVOS_PER_SPECIES_MAX = 7  # MAX_EVOS_PER_POKE
THIN_SPACE = ' '

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')


def load(path):
    with open(path, encoding='utf-8') as f:
        return json.load(f)


def save(path, data):
    with open(path, 'w', encoding='utf-8') as f:
        json.dump(data, f, indent=4, ensure_ascii=False)
        f.write('\n')


def insert_after_arceus(entries, key, new):
    for i, entry in enumerate(entries):
        if entry[key] in ('SPECIES_ARCEUS', 'ARCEUS'):
            return entries[:i + 1] + new + entries[i + 1:]
    sys.exit('expand_species_data.py: no Arceus entry')


def trim_level_moves(moves):
    # Drop extra level 1 moves first, then the lowest levels.
    moves = list(moves)
    while len(moves) > LEVEL_UP_MOVES_MAX:
        ones = [i for i, (level, _) in enumerate(moves) if level <= 1]
        del moves[ones[0] if len(ones) > 1 else 0]
    return moves


# The new forms (forms.txt) come after the retail forms, at the end of each list by data ID.
def new_forms(extra):
    return extra.get('forms', [])


def personal(data, species, extra):
    data['baseStats'] = insert_after_arceus(data['baseStats'], 'species', [sp['personal'] for sp in species])
    data['baseStats'] += [form['personal'] for form in new_forms(extra)]


def wotbl(data, species, extra):
    new = [{'species': sp['constant'],
            'learnset': [{'level': level, 'move': move} for level, move in trim_level_moves(sp['levelMoves'])]}
           for sp in species]
    data['learnsets'] = insert_after_arceus(data['learnsets'], 'species', new)
    data['learnsets'] += [{'species': form['constant'],
                           'learnset': [{'level': level, 'move': move} for level, move in trim_level_moves(form['levelMoves'])]}
                          for form in new_forms(extra)]


def evo(data, species, extra):
    table = data['evoTable']
    by_species = {entry['baseSpecies']: entry for entry in table}
    additions = [{'baseSpecies': sp['constant'], 'evos': sp['evolutions']} for sp in species if sp['evolutions']]
    additions += extra['oldSpeciesEvolutions']
    # A form's evolutions are read through its data ID (LoadMonEvolutionTable with ResolveMonForm).
    additions += [{'baseSpecies': form['constant'], 'evos': form['evolutions']} for form in new_forms(extra)
                  if form['evolutions']]
    for add in additions:
        entry = by_species.get(add['baseSpecies'])
        if entry is None:
            entry = {'baseSpecies': add['baseSpecies'], 'evos': []}
            by_species[add['baseSpecies']] = entry
            table.append(entry)
        entry['evos'] += add['evos']
        if len(entry['evos']) > EVOS_PER_SPECIES_MAX:
            sys.exit('expand_species_data.py: %s has more than %d evolutions' % (add['baseSpecies'], EVOS_PER_SPECIES_MAX))


def kowaza_list(data, species, extra):
    data['eggMoves'] += [{'species': sp['constant'], 'moves': sp['eggMoves'][:EGG_MOVES_MAX]}
                         for sp in species if sp['eggMoves']]


def waza_oshie(data, species, extra):
    data['tutor'] = insert_after_arceus(data['tutor'], 'mon', [{'mon': sp['constant'], 'moves': sp['tutorMoves']}
                                                               for sp in species])
    data['tutor'] += [{'mon': form['constant'], 'moves': form['tutorMoves']} for form in new_forms(extra)]


def height(data, species, extra):
    keys = ('femaleBack', 'maleBack', 'femaleFront', 'maleFront')
    for sp in species:
        entry = {'species': sp['constant']}
        for key, value in zip(keys, sp['spriteHeights']):
            if value >= 0:
                entry[key] = value
        data['heights'].append(entry)


def height_o(data, species, extra):
    # Two entries per form, back then front (GetMonPicHeightBySpeciesGenderForm): the male sprite's, as the form
    # pictures are the male ones (import_species_graphics.py).
    for form in new_forms(extra):
        female_back, male_back, female_front, male_front = form['spriteHeights']
        for facing, height in (('back', male_back if male_back >= 0 else female_back),
                               ('front', male_front if male_front >= 0 else female_front)):
            data['heights'].append({'species': form['baseSpecies'], 'form': form['form'], 'facing': facing,
                                    'height': max(height, 0)})


def johtozukan(data, species, extra):
    data['johtoDex'] += [{'species': sp['constant'], 'number': 0} for sp in species]


def performance_star(value):
    # 0 to 4: one star for every 30 points of the stat over 20.
    return max(0, min(4, (value - 20) // 30))


def performance(data, species, extra):
    # There are no Pokeathlon stats for the new species, so these come from the base stats.
    for sp in species:
        p = sp['personal']
        record = {'species': sp['constant'], 'form': 0}
        for name, value in (('power', p['atk']), ('stamina', (p['hp'] + p['def']) // 2),
                            ('jump', (p['speed'] + p['atk']) // 2), ('skill', (p['spatk'] + p['spdef']) // 2),
                            ('speed', p['speed'])):
            base = performance_star(value)
            record[name] = {'base': base, 'min': max(0, base - 1), 'max': min(4, base + 1)}
        record['dummy'] = [0, 1, 2, 1]
        data['performance'].append(record)


BODY_STYLES = ['quadruped', 'bipedal_tailless', 'bipedal_tail', 'serpentine', 'multiwing', 'biwing', 'insectoid',
               'head_torso', 'head_arms', 'head_legs', 'tentacles', 'fins', 'head_only', 'multibody']
DEX_TYPES = {'normal': 'TYPE_NORMAL', 'fighting': 'TYPE_FIGHTING', 'flying': 'TYPE_FLYING', 'poison': 'TYPE_POISON',
             'ground': 'TYPE_GROUND', 'rock': 'TYPE_ROCK', 'bug': 'TYPE_BUG', 'ghost': 'TYPE_GHOST',
             'steel': 'TYPE_STEEL', 'fire': 'TYPE_FIRE', 'water': 'TYPE_WATER', 'grass': 'TYPE_GRASS',
             'electric': 'TYPE_ELECTRIC', 'psychic': 'TYPE_PSYCHIC', 'ice': 'TYPE_ICE', 'dragon': 'TYPE_DRAGON',
             'dark': 'TYPE_DARK'}
LETTER_GROUPS = {'abc': 'ABC', 'def': 'DEF', 'ghi': 'GHI', 'jkl': 'JKL', 'mno': 'MNO', 'pqr': 'PQR', 'stu': 'STU',
                 'vwx': 'VWX', 'yz': 'YZ'}


def body_style(value):
    if isinstance(value, int):
        return value
    return BODY_STYLES.index(value[len('DEX_SEARCH_BODYTYPE_'):].lower())


def retail_species_names():
    names = {}
    path = os.path.join(ROOT, 'files/msgdata/msg/msg_0237.gmm')
    for m in re.finditer(r'<row id="msg_0237_[^"]*" index="(\d+)">.*?<language name="English">([^<]*)</language>',
                         open(path, encoding='utf-8').read(), re.S):
        names[int(m.group(1))] = html.unescape(m.group(2))
    return names


def zukan_data(data, species, extra):
    stats = data['mon_stats']
    national = next(o['mons'] for s in data['sorting'] if s['type'] == 'dex_order' for o in s['options']
                    if o['id'] == 'national')
    index = {name: i + 1 for i, name in enumerate(national)}
    names = retail_species_names()
    name_of = {mon: names[i] for mon, i in index.items()}
    types = {}
    body = {}

    def value(stat, version):
        return stat if isinstance(stat, int) else stat[version]

    for sp in species:
        m = sp['metrics']
        stats.append({'species': sp['constant'], 'height': m['heightDecimetres'], 'weight': m['weightHectograms'],
                      'body_style': body_style(m['bodyType']),
                      'scale_f': m['femaleTrainerScale'], 'mon_scale_f': m['femalePokemonScale'],
                      'scale_m': m['maleTrainerScale'], 'mon_scale_m': m['malePokemonScale'],
                      'ypos_f': m['femaleTrainerYOffset'], 'mon_ypos_f': m['femalePokemonYOffset'],
                      'ypos_m': m['maleTrainerYOffset'], 'mon_ypos_m': m['malePokemonYOffset']})
        index[sp['constant']] = sp['id']
        name_of[sp['constant']] = sp['name']
        types[sp['constant']] = set(sp['personal']['types'])
    stat_of = {s['species']: s for s in stats}

    def alpha(mon):
        return (name_of[mon], index[mon])

    def merge(mons, new, key):
        # The retail lists stay as they are; each new species goes in after everything that sorts before or with it.
        out = list(mons)
        for mon in sorted(new, key=key):
            i = len(out)
            while i > 0 and key(out[i - 1]) > key(mon):
                i -= 1
            out.insert(i, mon)
        return out

    new = [sp['constant'] for sp in species]
    for group in data['sorting']:
        for option in group['options']:
            oid = option['id']
            mons = option['mons']
            versions = ['altered', 'origin'] if isinstance(mons, dict) else [None]
            for version in versions:
                lst = mons[version] if version else mons
                ver = version or 'altered'
                if group['type'] == 'dex_order':
                    if oid == 'national':
                        lst = lst + new
                    elif oid == 'alphabetical':
                        lst = merge(lst, new, alpha)
                    elif oid in ('heaviest', 'lightest', 'tallest', 'shortest'):
                        stat = 'weight' if oid in ('heaviest', 'lightest') else 'height'
                        sign = -1 if oid in ('heaviest', 'tallest') else 1
                        lst = merge(lst, new, lambda mon: (sign * value(stat_of[mon][stat], ver), index[mon]))
                elif group['type'] == 'letters':
                    if len(oid) == 1:
                        lst = merge(lst, [mon for mon in new if name_of[mon][0].lower() == oid], alpha)
                elif group['type'] == 'letter_groups':
                    lst = merge(lst, [mon for mon in new if name_of[mon][0].upper() in LETTER_GROUPS[oid]], alpha)
                elif group['type'] == 'types':
                    # A Fairy species shows under its other type; the search has no Fairy option.
                    lst = lst + [mon for mon in new if DEX_TYPES[oid] in types[mon]]
                elif group['type'] == 'body_style':
                    style = BODY_STYLES.index(oid)
                    lst = lst + [mon for mon in new if value(stat_of[mon]['body_style'], ver) == style]
                if version:
                    mons[version] = lst
                else:
                    option['mons'] = lst


def area_masks(retail, species):
    # The new species have no encounter data: give them species 0's "area unknown" mask.
    return retail + bytes([retail[0]]) * len(species)


def pokepic_anims(retail, species, extra):
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from narc_replace import read_narc, write_narc
    header, btnf, members = read_narc(retail)
    if len(members[0]) != (LAST_RETAIL_SPECIES + 1) * POKEPIC_ANIM_SIZE:
        sys.exit('expand_species_data.py: a/1/8/0 member 0 is not one record per retail species')
    for sp in species:
        members[0] += pack_pokepic_anim(sp['spriteAnim'])
    # The new forms' records are at their IDs (POKEPIC_ANIM_ID); the eggs and retail forms, which use their species'
    # records, get empty ones.
    forms = new_forms(extra)
    if forms:
        members[0] += bytes(POKEPIC_ANIM_SIZE) * (forms[0]['id'] - species[-1]['id'] - 1)
        for form in forms:
            members[0] += pack_pokepic_anim(form['spriteAnim'])
    return write_narc(header, btnf, members)


POKEPIC_ANIM_SIZE = 89  # struct PokepicSpeciesAnimData


def pack_pokepic_anim(anim):
    data = b''
    for side in ('front', 'back'):
        header = anim[side + 'Header']
        data += struct.pack('<BBB', header['cryDelay'], header['animation'], header['animationDelay'])
        for frame in anim[side + 'Frames']:
            data += struct.pack('<bBbb', frame['frameNo'], frame['duration'], frame['horizontalShift'],
                                frame['verticalShift'])
    data += struct.pack('<bbB', anim['spriteYOffset'], anim['shadowXOffset'], anim['shadowSize'])
    assert len(data) == POKEPIC_ANIM_SIZE
    return data


def retail_species_ids():
    path = os.path.join(ROOT, 'include/constants/species.h')
    return {name: int(value) for name, value in re.findall(r'#define (SPECIES_\w+)\s+(\d+)\b', open(path).read())
            if int(value) <= LAST_RETAIL_SPECIES}


def baby_species(retail, species, forms=()):
    table = list(struct.unpack('<%dH' % (len(retail) // 2), retail))
    ids = retail_species_ids()
    ids.update({sp['constant']: sp['id'] for sp in species})
    new = [ids[sp['baby']] for sp in species]
    # After the species, the eggs and forms are their own entries, at their new IDs.
    after = list(range(species[-1]['id'] + 1, species[-1]['id'] + 1 + len(table) - (LAST_RETAIL_SPECIES + 1)))
    table = table[:LAST_RETAIL_SPECIES + 1] + new + after
    # A form hatches as what its species hatches as.
    table += [table[ids[form['baseSpecies']]] for form in forms]
    return struct.pack('<%dH' % len(table), *table)


def article(name):
    return ('an' if name[0] in 'AEIOU' else 'a') + ' {COLOR 255}' + name + '{COLOR 0}'


def padded_weight(text):
    m = re.match(r'([\d.,]+) lbs\.', text)
    if not m:
        return text
    return THIN_SPACE * max(0, 6 - len(m.group(1))) + text


def padded_height(text):
    m = re.match(r'(\d+)’', text)
    if not m:
        return text
    return THIN_SPACE * max(0, 2 - len(m.group(1))) + text


# The Pokédex entry window (sListWindowTemplates[11], src/application/pokedex/pokedex_windows.c) is 28 tiles wide;
# the longest retail English line is 222 pixels. The entries keep their own line breaks (Black 2's, from
# import_b2w2_dex_entries.py) where every line fits; otherwise they are wrapped again here by the widths in font 0
# (files/graphic/font/font_00000000.bin, one byte per glyph after the header) and the character codes in charmap.txt.
DEX_LINE_WIDTH = 222
DEX_LINES = 3
_glyph_widths = None


def glyph_widths():
    global _glyph_widths
    if _glyph_widths is None:
        codes = {}
        with open('charmap.txt', encoding='utf-8') as f:
            for line in f:
                m = re.match(r'\s*([0-9A-Fa-f]{4})=(.)$', line.split('//')[0].rstrip('\n'))
                if m:
                    codes.setdefault(m.group(2), int(m.group(1), 16))
        with open('files/graphic/font/font_00000000.bin', 'rb') as f:
            font = f.read()
        start, count = struct.unpack_from('<II', font, 4)
        widths = font[start:start + count]
        _glyph_widths = {c: widths[code - 1] for c, code in codes.items() if 0 < code <= count}
    return _glyph_widths


def text_width(text):
    widths = glyph_widths()
    return sum(widths[c] for c in text)


def dex_entry(sp):
    lines = sp['pokedexEntry'].split('\\\\n')
    if len(lines) <= DEX_LINES and all(text_width(line) <= DEX_LINE_WIDTH for line in lines):
        return '\\n'.join(lines)
    words = ' '.join(lines).split()
    lines = ['']
    for word in words:
        line = lines[-1] + ' ' + word if lines[-1] else word
        if text_width(line) <= DEX_LINE_WIDTH:
            lines[-1] = line
        else:
            lines.append(word)
    if len(lines) > DEX_LINES:
        sys.exit('%s: Pokédex entry needs %d lines: %r' % (sp['constant'], len(lines), lines))
    return '\\n'.join(lines)


# What each per-species bank holds for a species, and whether it has rows for the eggs after the species.
GMM_BANKS = {
    '0237': (lambda sp: sp['name'], True),
    '0238': (lambda sp: article(sp['name']), True),
    '0811': (lambda sp: '', False),
    '0812': (lambda sp: padded_weight(sp['weightText']), False),
    '0813': (lambda sp: padded_weight(sp['weightText']), False),
    '0814': (lambda sp: padded_height(sp['heightText']), False),
    '0815': (lambda sp: padded_height(sp['heightText']), False),
}
for bank in range(803, 811):
    GMM_BANKS['%04d' % bank] = (dex_entry, False)
for bank in range(817, 823):
    GMM_BANKS['%04d' % bank] = (lambda sp: sp['name'], False)
for bank in [816] + list(range(823, 829)):
    GMM_BANKS['%04d' % bank] = (lambda sp: sp['category'], False)

ROW = re.compile(r'\t<row id="(msg_\d+_[^"]*)" index="(\d+)">.*?</row>\n', re.S)


def gmm(text, bank, species):
    if bank not in GMM_BANKS:
        sys.exit('expand_species_data.py: msg_%s is not a per-species bank' % bank)
    get_text, has_eggs = GMM_BANKS[bank]
    rows = list(ROW.finditer(text))
    template = rows[1].group(0)
    first_id = rows[1].group(1)
    prefix = first_id[:first_id.index('_', 4) + 1]
    new_rows = ''
    for sp in species:
        row = template.replace('id="%s"' % first_id, 'id="%s%s"' % (prefix, sp['species'].lower()))
        row = re.sub(r'index="\d+"', 'index="%d"' % sp['id'], row)
        row = re.sub(r'(<language name="English">)[^<]*(</language>)',
                     lambda m: m.group(1) + html.escape(get_text(sp), quote=False) + m.group(2), row)
        new_rows += row
    after = rows[LAST_RETAIL_SPECIES]
    if not after.group(2) == str(LAST_RETAIL_SPECIES):
        sys.exit('expand_species_data.py: msg_%s row %d is not Arceus' % (bank, LAST_RETAIL_SPECIES))
    tail = text[after.end():]
    if has_eggs:
        shift = len(species)
        tail = re.sub(r'(<row id="[^"]*" index=")(\d+)"', lambda m: '%s%d"' % (m.group(1), int(m.group(2)) + shift), tail)
    return text[:after.end()] + new_rows + tail


JSON_KINDS = {
    'personal.json': personal,
    'wotbl.json': wotbl,
    'evo.json': evo,
    'kowaza_list.json': kowaza_list,
    'waza_oshie.json': waza_oshie,
    'height.json': height,
    'height_o.json': height_o,
    'johtozukan.json': johtozukan,
    'performance.json': performance,
    'zukan_data.json': zukan_data,
}


def main():
    global LEVEL_UP_MOVES_MAX
    if len(sys.argv) not in (4, 5):
        sys.exit(__doc__)
    if len(sys.argv) == 5:
        LEVEL_UP_MOVES_MAX = int(sys.argv[4])
    manifest = load(sys.argv[1])
    species = manifest['species']
    src, dst = sys.argv[2], sys.argv[3]
    name = os.path.basename(src)
    m = re.match(r'msg_(\d{4})\.gmm$', name)
    if name in JSON_KINDS:
        data = load(src)
        JSON_KINDS[name](data, species, manifest)
        save(dst, data)
    elif m:
        text = open(src, encoding='utf-8').read()
        open(dst, 'w', encoding='utf-8').write(gmm(text, m.group(1), species))
    elif re.match(r'zukan_hw_data_1_\w+\.bin$', name):
        open(dst, 'wb').write(area_masks(open(src, 'rb').read(), species))
    elif name == 'a180_retail.dat':
        open(dst, 'wb').write(pokepic_anims(open(src, 'rb').read(), species, manifest))
    elif name == 'tp_param.csv':
        text = open(src, encoding='utf-8').read()
        if not text.endswith('\n'):
            text += '\n'
        for sp in species + [f for f in new_forms(manifest) if f['overworld']]:
            f = sp['follower']
            text += 'TSURE_POKE_%s,%d,%s,%s,%s,%d\n' % (sp['species'], f['unk0'], str(f['tooTall']).lower(),
                                                       str(f['unk2_0']).lower(), str(f['hover']).lower(), f['unk3'])
        open(dst, 'w', encoding='utf-8').write(text)
    elif name == 'pms_retail.dat':
        open(dst, 'wb').write(baby_species(open(src, 'rb').read(), species, new_forms(manifest)))
    else:
        sys.exit('expand_species_data.py: no rule for %s' % name)


if __name__ == '__main__':
    main()
