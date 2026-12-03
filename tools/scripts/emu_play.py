#!/usr/bin/env python3
"""Drive a ROM in DeSmuME without a screen, for testing (pip install py-desmume).

    SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy python3 tools/scripts/emu_play.py ROM STATE_IN|- STATE_OUT|- PREFIX "COMMANDS"

COMMANDS, separated by spaces:
  A3 B2 S1 E1      press A, B, Start, Select (the number is how many times)
  X1 Y1            press X (the field menu) or Y
  U4 D4 L4 R4      press a direction (a short press only turns the player in the field)
  HU3 HL1          walk: hold a direction for that many steps (16 frames each), then let go
  W60              wait 60 frames
  T215,168         touch the lower screen at x,y
  P                save a screenshot of both screens as PREFIX_NN.png

"@FILE" reads the commands from FILE instead, skipping lines that start with #. emu_new_game_route29.txt plays a new
game up to a battery save on Route 29. DeSmuME keeps the battery save in ~/.config/desmume/<ROM name>.dsv, and a
build with other settings loads it as long as the save layout is the same: copy it to the other ROM's name.

STATE_IN loads an emulator savestate first; STATE_OUT saves one at the end, so a long sequence can be continued
from where it stopped. Savestates only work with the same build of the ROM.
"""
import sys
from desmume.emulator import DeSmuME
from desmume.controls import Keys, keymask
emu = DeSmuME(); emu.open(sys.argv[1])
if sys.argv[2] != '-': emu.savestate.load_file(sys.argv[2])
K = {'A': Keys.KEY_A, 'B': Keys.KEY_B, 'S': Keys.KEY_START, 'E': Keys.KEY_SELECT, 'U': Keys.KEY_UP, 'D': Keys.KEY_DOWN, 'L': Keys.KEY_LEFT, 'R': Keys.KEY_RIGHT, 'X': Keys.KEY_X, 'Y': Keys.KEY_Y}
def run(n):
    for _ in range(n): emu.cycle(with_joystick=False)
shot = 0
commands = sys.argv[5]
if commands.startswith('@'):
    commands = ' '.join(l for l in open(commands[1:]).read().splitlines() if not l.lstrip().startswith('#'))
for c in commands.split():
    op, arg = c[0], c[1:]
    if op == 'H':
        key = keymask(K[arg[0]])
        emu.input.keypad_add_key(key); run(16 * int(arg[1:] or 1)); emu.input.keypad_rm_key(key); run(10)
    elif op in K:
        for _ in range(int(arg or 1)):
            emu.input.keypad_add_key(keymask(K[op])); run(6); emu.input.keypad_rm_key(keymask(K[op])); run(10)
    elif op == 'W': run(int(arg))
    elif op == 'T':
        x, y = map(int, arg.split(','))
        emu.input.touch_set_pos(x, y); run(6); emu.input.touch_release(); run(10)
    elif op == 'P':
        emu.screenshot().save('%s_%02d.png' % (sys.argv[4], shot)); shot += 1
if sys.argv[3] != '-': emu.savestate.save_file(sys.argv[3])
