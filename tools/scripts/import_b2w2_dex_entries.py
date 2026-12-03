#!/usr/bin/env python3
"""Use Black 2's English Pokédex entries, with their own line breaks, for the new species (EXPANDED_SPECIES).

    import_b2w2_dex_entries.py EN_COMMON.TXT [SPECIES_JSON]

EN_COMMON.TXT is corpus/Black2White2/en_common.txt from a poke-corpus checkout
(https://github.com/abcboy101/poke-corpus): every text archive of the game, each headed by "Text File : N" between
lines of tildes, one line per message. Text file 442 holds the Pokédex entries by National Dex number (0 first).
White 2's own file, 443, is blank in English. hg-engine's entries, which import_species.py writes, have the same
words but are wrapped for a wider window. This puts Black 2's version in each species' pokedexEntry in
files/species_expansion/species.json, in the form import_species.py writes it (lines split by an escaped "\\n").
"""
import json
import re
import sys

DEX_TEXT_FILE = 442
# Characters the corpus writes plainly that the game's character map (charmap.txt) has as typographic ones.
CHARACTERS = {"'": '’', '"': '”'}


def read_text_file(path, number):
    lines = open(path, encoding='utf-8').read().split('\n')
    start = lines.index('Text File : %d' % number) + 2
    end = start
    while end < len(lines) and not re.match(r'Text File : \d+$', lines[end]):
        end += 1
    return lines[start:end - 1]


def main():
    corpus = sys.argv[1]
    species_path = sys.argv[2] if len(sys.argv) > 2 else 'files/species_expansion/species.json'
    entries = read_text_file(corpus, DEX_TEXT_FILE)
    data = json.load(open(species_path, encoding='utf-8'))
    for sp in data['species']:
        text = entries[sp['dexNo']].strip()
        if not text:
            sys.exit('%s: no Pokédex entry in text file %d' % (sp['constant'], DEX_TEXT_FILE))
        for plain, typographic in CHARACTERS.items():
            text = text.replace(plain, typographic)
        sp['pokedexEntry'] = text.replace('\\n', '\\\\n')
    json.dump(data, open(species_path, 'w', encoding='utf-8'), indent=1, ensure_ascii=False)
    print('wrote %d Pokédex entries to %s' % (len(data['species']), species_path))


if __name__ == '__main__':
    main()
