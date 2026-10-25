#!/usr/bin/env python3
"""Rebuild the Pokedex's search-by-type lists for FAIRY_TYPE (include/expansion_config.h).

    zukan_type_lists.py PERSONAL_JSON ZUKAN_DATA_IN ZUKAN_DATA_OUT

The lists in zukan_data.json (sorting, type "types") hold each species that has the type, in National Dex order.
With the Fairy type, the species FAIRY_RETYPE changes move between lists, and there is a list for Fairy after Dark
(DEX_SEARCH_TYPE_FAIRY). The lists are made again from the types in PERSONAL_JSON (personal.json, or its copy with
EXPANDED_SPECIES' new species), taking FAIRY_RETYPE's first argument.
"""
import json
import re
import sys

DEX_TYPES = ['normal', 'fighting', 'flying', 'poison', 'ground', 'rock', 'bug', 'ghost', 'steel', 'fire', 'water',
             'grass', 'electric', 'psychic', 'ice', 'dragon', 'dark', 'fairy']


def effective_type(value, gen6=True):
    m = re.match(r'FAIRY_RETYPE\((\w+),\s*(\w+)\)', value)
    if m:
        return m.group(1) if gen6 else m.group(2)
    return value


def type_lists(personal, national, gen6=True):
    index = {name: i + 1 for i, name in enumerate(national)}
    lists = {t: [] for t in DEX_TYPES}
    for mon in national:
        types = {effective_type(t, gen6) for t in personal[index[mon]]['types']}
        for t in DEX_TYPES:
            if 'TYPE_' + t.upper() in types:
                lists[t].append(mon)
    return lists


def main():
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    personal = json.load(open(sys.argv[1], encoding='utf-8'))['baseStats']
    data = json.load(open(sys.argv[2], encoding='utf-8'))
    national = next(o['mons'] for s in data['sorting'] if s['type'] == 'dex_order' for o in s['options']
                    if o['id'] == 'national')
    lists = type_lists(personal, national)
    group = next(s for s in data['sorting'] if s['type'] == 'types')
    group['options'] = [{'id': t, 'mons': lists[t]} for t in DEX_TYPES]
    with open(sys.argv[3], 'w', encoding='utf-8') as f:
        json.dump(data, f, indent=4, ensure_ascii=False)
        f.write('\n')


if __name__ == '__main__':
    main()
