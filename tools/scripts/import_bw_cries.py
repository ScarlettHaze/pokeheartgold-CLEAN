#!/usr/bin/env python3
"""Copy the Gen 5 cries out of a Pokémon Black/White sound archive, for EXPANDED_SPECIES.

    import_bw_cries.py BW_SDAT SPECIES_JSON CRIES_DIR

BW_SDAT is the Black/White sound archive (data/sound/sound_data.sdat in the ROM, swan_sound_data.sdat in its
source). Its wave archive N is the cry of National Dex number N (WAVE_ARC_PMWB_* after Arceus), one PCM8 wave played
by a bank with the same settings as HeartGold's cry bank. Each new species in SPECIES_JSON gets that wave archive
unchanged as CRIES_DIR/<species ID>.swar, which tools/scripts/sdat_add_cries.py adds to the archive as it is.
"""
import json
import struct
import sys

MAX_WAVE_BYTES = 23500  # as in sdat_add_cries.py


def main():
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    sdat = open(sys.argv[1], 'rb').read()
    species = json.load(open(sys.argv[2], encoding='utf-8'))['species']
    out = sys.argv[3]
    symb, _, info, _, fat, _, _, _ = struct.unpack_from('<8I', sdat, 0x10)
    names_off = symb + struct.unpack_from('<I', sdat, symb + 8 + 4 * 3)[0]
    lists = struct.unpack_from('<8I', sdat, info + 8)
    wave_list = info + lists[3]
    count = struct.unpack_from('<I', sdat, wave_list)[0]
    for sp in species:
        no = sp['dexNo'] if 'dexNo' in sp else sp['id']
        if no >= count:
            sys.exit('import_bw_cries.py: no wave archive %d' % no)
        name_at = struct.unpack_from('<I', sdat, names_off + 4 + 4 * no)[0]
        name = sdat[symb + name_at:sdat.index(b'\0', symb + name_at)].decode() if name_at else '?'
        if not name.startswith('WAVE_ARC_PMWB_'):
            sys.exit('import_bw_cries.py: wave archive %d is %s, not a Gen 5 cry' % (no, name))
        file_id = struct.unpack_from('<I', sdat, info + struct.unpack_from('<I', sdat, wave_list + 4 + 4 * no)[0])[0]
        off, size = struct.unpack_from('<II', sdat, fat + 12 + 16 * (file_id & 0xFFFFFF))
        swar = sdat[off:off + size]
        waves, wave_at = struct.unpack_from('<II', swar, 0x38)
        kind, _loop, _rate, _timer, loop_start, length = struct.unpack_from('<BBHHHI', swar, wave_at)
        if waves != 1 or kind != 0 or 4 * (loop_start + length) > MAX_WAVE_BYTES:
            sys.exit('import_bw_cries.py: %s is not one PCM8 wave that fits' % name)
        open('%s/%04d.swar' % (out, sp['id']), 'wb').write(swar)


if __name__ == '__main__':
    main()
