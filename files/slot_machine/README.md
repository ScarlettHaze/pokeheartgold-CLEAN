# Slot machine graphics

`a/1/2/7` in the ROM holds the Game Corner slot machine graphics. The build makes it from a file here:

- `gfx_us.dat`: the international releases' file, used when `SLOT_MACHINES` is 0. Its palettes, screens, cells and
  animations are intact, but all five tile sets (`RGCN`, members 1, 5, 9, 14 and 21) are blanked out.
- `gfx_jp.dat`: the Japanese releases' file, used when `SLOT_MACHINES` is 1 or 2, taken from a Japanese HeartGold
  ROM. It differs from `gfx_us.dat` only in those five tile sets. Without it, a build with the setting on stops with
  a message.
