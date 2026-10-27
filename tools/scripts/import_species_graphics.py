#!/usr/bin/env python3
"""Copy the battle sprites, party icons, overworld sprites and cries of the new species, and the sprites, icons and
overworld sprites of the new forms, from an hg-engine checkout.

    import_species_graphics.py HG_ENGINE_DIR

For each species in files/species_expansion/species.json, copies hg-engine's data/graphics/sprites/<name>/:

    {male,female}/{front,back}.png(.key)  -> files/species_expansion/pokegra/<id>/{male,female}/...
    icon.png                              -> files/species_expansion/icons/<id>.png
    overworld.png                         -> files/species_expansion/overworlds/<id>.png (the 8 frames of the
                                             following Pokemon, top to bottom; tools/scripts/make_follower_model.py)
    overworld-tsure_poke{0,1}.pal         -> files/species_expansion/overworlds/<id>_{normal,shiny}.pal

and sound/cries/<hg-engine species ID>.wav to files/species_expansion/cries/<id>.wav, unless the species already has
the Black/White cry (<id>.swar, tools/scripts/import_bw_cries.py). tools/scripts/sdat_add_cries.py adds them to the
sound archive.

The sprites are in the layout of files/poketool/pokegra/pokegra/ (an empty PNG for a missing sprite; back.png holds
the shiny palette), and the icons in that of files/poketool/icongra/poke_icon/, so they build the same way.
"""
import json
import os
import shutil
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
EXPANSION = os.path.join(ROOT, 'files', 'species_expansion')
HG_ID_OFFSET = 50  # hg-engine's species ID is the National Dex number + 50 from Victini on


def copy_overworld(src, dst, number):
    os.makedirs(dst, exist_ok=True)
    shutil.copyfile(os.path.join(src, 'overworld.png'), os.path.join(dst, '%04d.png' % number))
    for pal, kind in (('tsure_poke0', 'normal'), ('tsure_poke1', 'shiny')):
        shutil.copyfile(os.path.join(src, 'overworld-%s.pal' % pal), os.path.join(dst, '%04d_%s.pal' % (number, kind)))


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
        copy_overworld(src, os.path.join(EXPANSION, 'overworlds'), sp['id'])
        os.makedirs(os.path.join(EXPANSION, 'cries'), exist_ok=True)
        if not os.path.exists(os.path.join(EXPANSION, 'cries', '%04d.swar' % sp['id'])):
            shutil.copyfile(os.path.join(hg, 'sound', 'cries', '%03d.wav' % (sp['dexNo'] + HG_ID_OFFSET)),
                            os.path.join(EXPANSION, 'cries', '%04d.wav' % sp['id']))
    # The forms (forms.txt), in the layout of files/poketool/pokegra/otherpoke/: the back and front sprite of each
    # (the male one, as the retail form sprites have no female ones), its icon, and its following Pokemon sprite if
    # it has its own (to form_overworlds/<id>, as the species' are in overworlds/).
    forms = json.load(open(os.path.join(EXPANSION, 'species.json'), encoding='utf-8'))['forms']
    for form in forms:
        src = os.path.join(hg, form['graphics'])
        dst = os.path.join(EXPANSION, 'otherpoke', form['species'].lower())
        os.makedirs(dst, exist_ok=True)
        for facing in ('front', 'back'):
            png = os.path.join(src, 'male', facing + '.png')
            if os.path.getsize(png) == 0:
                png = os.path.join(src, 'female', facing + '.png')
            shutil.copyfile(png, os.path.join(dst, facing + '.png'))
            shutil.copyfile(png + '.key', os.path.join(dst, facing + '.png.key'))
        os.makedirs(os.path.join(EXPANSION, 'form_icons'), exist_ok=True)
        shutil.copyfile(os.path.join(src, 'icon.png'), os.path.join(EXPANSION, 'form_icons', '%04d.png' % form['id']))
        if form['overworld']:
            copy_overworld(src, os.path.join(EXPANSION, 'form_overworlds'), form['id'])
    print('%d species, %d forms' % (len(species), len(forms)))


if __name__ == '__main__':
    main()
