#!/usr/bin/env python3
"""Print the gfx commands for the pictures of EXPANDED_SPECIES' new forms in the otherpoke archive.

    otherpoke_forms.py SPECIES_JSON BUILD_DIR

Each form of species.json (forms.txt), in form ID order, gets four members after the retail ones (OTHERPOKE_FIRST_NEW
in src/pokemon.c): its back and front sprites, then its normal and shiny palettes, from
files/species_expansion/otherpoke/<form>/ (the shiny palette is in back.png, as in the new species' sprites). The
lines have the format of files/poketool/pokegra/otherpoke.txt.
"""
import json
import sys

FIRST = 261  # after the retail members, Substitute and the shadow


def main():
    forms = json.load(open(sys.argv[1], encoding='utf-8')).get('forms', [])
    out = sys.argv[2]
    for i, form in enumerate(forms):
        src = 'files/species_expansion/otherpoke/%s' % form['species'].lower()
        n = FIRST + i * 4
        print('%s/back.png %s/%03d.NCGR -scanfronttoback -handleempty' % (src, out, n))
        print('%s/front.png %s/%03d.NCGR -scanfronttoback -handleempty' % (src, out, n + 1))
        print('%s/front.png %s/%03d.NCLR -bitdepth 8 -nopad -comp 10' % (src, out, n + 2))
        print('%s/back.png %s/%03d.NCLR -bitdepth 8 -nopad -comp 10' % (src, out, n + 3))


if __name__ == '__main__':
    main()
