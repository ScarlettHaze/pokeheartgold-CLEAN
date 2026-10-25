#!/usr/bin/env python3
"""Copy the battle sprites and party icons of the new species from an hg-engine checkout.

    import_species_graphics.py HG_ENGINE_DIR

For each species in files/species_expansion/species.json, copies hg-engine's data/graphics/sprites/<name>/:

    {male,female}/{front,back}.png(.key)  -> files/species_expansion/pokegra/<id>/{male,female}/...
    icon.png                              -> files/species_expansion/icons/<id>.png

The sprites are in the layout of files/poketool/pokegra/pokegra/ (an empty PNG for a missing sprite; back.png holds
the shiny palette), and the icons in that of files/poketool/icongra/poke_icon/, so they build the same way.
"""
import json
import os
import shutil
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
EXPANSION = os.path.join(ROOT, 'files', 'species_expansion')


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    hg = sys.argv[1]
    species = json.load(open(os.path.join(EXPANSION, 'species.json'), encoding='utf-8'))['species']
    for sp in species:
        src = os.path.join(hg, sp['graphics'])
        dst = os.path.join(EXPANSION, 'pokegra', '%04d' % sp['id'])
        for gender in ('male', 'female'):
            os.makedirs(os.path.join(dst, gender), exist_ok=True)
            for facing in ('front', 'back'):
                png = os.path.join(src, gender, facing + '.png')
                shutil.copyfile(png, os.path.join(dst, gender, facing + '.png'))
                if os.path.getsize(png) > 0:
                    shutil.copyfile(png + '.key', os.path.join(dst, gender, facing + '.png.key'))
        os.makedirs(os.path.join(EXPANSION, 'icons'), exist_ok=True)
        shutil.copyfile(os.path.join(src, 'icon.png'), os.path.join(EXPANSION, 'icons', '%04d.png' % sp['id']))
    print('%d species' % len(species))


if __name__ == '__main__':
    main()
