#!/usr/bin/env python3
"""Add the cries of the new species of EXPANDED_SPECIES to the sound archive.

    sdat_add_cries.py SDAT_IN SPECIES_JSON CRIES_DIR SDAT_OUT

CRIES_DIR has one file per new species (files/species_expansion/cries/): <species ID>.swar, a wave archive taken
as it is (the Black/White cries, tools/scripts/import_bw_cries.py), or else <species ID>.wav, which becomes a wave
archive holding one PCM8 wave, as the retail cries are. Each gets a bank using the retail cry bank file with that
wave archive. They come after the 778 retail banks and wave archives, in species order (GetCryArchiveNo in
src/sound_playback.c).

The retail archive is kept as it is; the bank and wave archive lists are rewritten at the end of the INFO block, the
new files go at the end of the FILE block, and the FAT gets their entries.
"""
import json
import os
import struct
import sys
import wave

LAST_RETAIL_SPECIES = 493
CRY_BANK_FILE_FROM = 1  # BANK_PV001: every retail cry bank is the same file
MAX_WAVE_BYTES = 23500  # about the largest retail cry, so a new cry fits where the retail ones are loaded
MAX_RATE = 13379  # the rate of the source cries, and the one reversed cries play at (Sound_PlayReversedWaveArc)
ARM7_CLOCK_HALF = 16756991


FIRST_NEW_CRY = 778  # CRY_ARCHIVE_FIRST_NEW_SPECIES in src/sound_playback.c: the retail bank and wave archive count


def cry_archive_no(species):
    return FIRST_NEW_CRY + species - (LAST_RETAIL_SPECIES + 1)


def read_wav(path):
    w = wave.open(path)
    if w.getsampwidth() != 2:
        sys.exit('sdat_add_cries.py: %s is not 16-bit' % path)
    frames = w.readframes(w.getnframes())
    channels = w.getnchannels()
    samples = struct.unpack('<%dh' % (len(frames) // 2), frames)
    if channels > 1:
        samples = [sum(samples[i:i + channels]) // channels for i in range(0, len(samples), channels)]
    return list(samples), w.getframerate()


def resample(samples, rate, new_rate):
    if new_rate == rate:
        return samples
    step = rate / new_rate
    out = []
    pos = 0.0
    width = max(1.0, step)
    n = len(samples)
    while pos < n - 1:
        # The average over one output period (a box filter against aliasing), then linear interpolation.
        lo = int(pos)
        hi = min(n, int(pos + width) + 1)
        if step > 1:
            out.append(sum(samples[lo:hi]) / (hi - lo))
        else:
            frac = pos - lo
            out.append(samples[lo] * (1 - frac) + samples[lo + 1] * frac)
        pos += step
    return out


def make_swar(samples, rate):
    duration = len(samples) / rate
    target = min(MAX_RATE, rate, int(MAX_WAVE_BYTES / duration) if duration else MAX_RATE)
    samples = resample(samples, rate, target)
    pcm = bytes((max(-128, min(127, int(round(s / 256)))) & 0xFF) for s in samples)
    pcm += b'\0' * (-len(pcm) % 4)
    swav = struct.pack('<BBHHHI', 0, 0, target, ARM7_CLOCK_HALF // target, 0, len(pcm) // 4) + pcm
    data = b'\0' * 32 + struct.pack('<II', 1, 0x40) + swav
    size = 0x10 + 8 + len(data)
    return b'SWAR' + struct.pack('<HHIHH', 0xFEFF, 0x0100, size, 0x10, 1) + b'DATA' + struct.pack('<I', 8 + len(data)) + data


def main():
    if len(sys.argv) != 5:
        sys.exit(__doc__)
    sdat = open(sys.argv[1], 'rb').read()
    species = json.load(open(sys.argv[2], encoding='utf-8'))['species']
    cries_dir = sys.argv[3]

    symb, symb_size, info, info_size, fat, fat_size, fil, fil_size = struct.unpack_from('<8I', sdat, 0x10)
    info_block = bytearray(sdat[info:info + info_size])
    list_offsets = list(struct.unpack_from('<8I', info_block, 8))

    def read_list(kind):
        off = list_offsets[kind]
        count = struct.unpack_from('<I', info_block, off)[0]
        return list(struct.unpack_from('<%dI' % count, info_block, off + 4))

    banks = read_list(2)
    wave_arcs = read_list(3)
    if len(banks) != FIRST_NEW_CRY or len(wave_arcs) != FIRST_NEW_CRY:
        sys.exit('sdat_add_cries.py: expected %d banks and wave archives' % FIRST_NEW_CRY)
    file_count = struct.unpack_from('<I', sdat, fat + 8)[0]
    fat_entries = [struct.unpack_from('<II', sdat, fat + 12 + 16 * i) for i in range(file_count)]
    cry_bank_file = struct.unpack_from('<H', info_block, banks[CRY_BANK_FILE_FROM])[0]

    new_files = []
    new_info = bytearray()
    entries_base = len(info_block)
    bank_entries = {}
    wave_arc_entries = {}
    for sp in species:
        no = cry_archive_no(sp['id'])
        file_id = file_count + len(new_files)
        swar = '%s/%04d.swar' % (cries_dir, sp['id'])
        if os.path.exists(swar):
            new_files.append(open(swar, 'rb').read())
        else:
            new_files.append(make_swar(*read_wav('%s/%04d.wav' % (cries_dir, sp['id']))))
        wave_arc_entries[no] = entries_base + len(new_info)
        new_info += struct.pack('<I', file_id)
        bank_entries[no] = entries_base + len(new_info)
        new_info += struct.pack('<HHHHHH', cry_bank_file, 0, no, 0xFFFF, 0xFFFF, 0xFFFF)

    def write_list(kind, old, entries):
        count = max(len(old), max(entries) + 1)
        items = [old[i] if i < len(old) else 0 for i in range(count)]
        for i, off in entries.items():
            items[i] = off
        list_offsets[kind] = len(info_block) + len(new_info)
        return struct.pack('<I%dI' % count, count, *items)

    new_info += write_list(2, banks, bank_entries)
    new_info += write_list(3, wave_arcs, wave_arc_entries)
    info_block += new_info
    info_block += b'\0' * (-len(info_block) % 4)
    struct.pack_into('<8I', info_block, 8, *list_offsets)
    struct.pack_into('<I', info_block, 4, len(info_block))

    # The FILE block keeps its header; the old files keep their places relative to it.
    new_info_start = info
    new_fat_start = new_info_start + len(info_block)
    new_count = file_count + len(new_files)
    new_fat_size = 12 + 16 * new_count
    # Move the FILE block by a multiple of 0x20, so the files keep their alignment.
    shift = new_fat_start + new_fat_size - fil
    shift += -shift % 0x20
    new_fil_start = fil + shift
    file_block = bytearray(sdat[fil:fil + fil_size])
    entries = [(off + shift, size) for off, size in fat_entries]
    for data in new_files:
        file_block += b'\0' * (-(new_fil_start + len(file_block)) % 0x20)
        entries.append((new_fil_start + len(file_block), len(data)))
        file_block += data
    file_block += b'\0' * (-len(file_block) % 4)
    struct.pack_into('<II', file_block, 4, len(file_block), new_count)
    fat_block = b'FAT ' + struct.pack('<II', new_fat_size, new_count) + b''.join(
        struct.pack('<IIII', off, size, 0, 0) for off, size in entries)

    out = bytearray(sdat[:info])
    out += info_block
    out += fat_block
    out += b'\0' * (new_fil_start - len(out))
    out += file_block
    struct.pack_into('<I', out, 8, len(out))
    struct.pack_into('<8I', out, 0x10, symb, symb_size, new_info_start, len(info_block), new_fat_start, new_fat_size,
                     new_fil_start, len(file_block))
    open(sys.argv[4], 'wb').write(out)


if __name__ == '__main__':
    main()
