#!/usr/bin/env python3
"""Run a built ROM headless for some frames and save a screenshot of both screens.

    pip install py-desmume
    SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy python3 tools/scripts/boot_test.py ROM OUT.png [FRAMES]

The retail build shows the intro at about 900 frames.
"""
import sys

from desmume.emulator import DeSmuME


def main():
    rom, out = sys.argv[1], sys.argv[2]
    frames = int(sys.argv[3]) if len(sys.argv) > 3 else 900
    emu = DeSmuME()
    emu.open(rom)
    for _ in range(frames):
        emu.cycle(with_joystick=False)
    emu.screenshot().save(out)


if __name__ == '__main__':
    main()
