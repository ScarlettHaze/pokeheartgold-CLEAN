# Notice

This repository is licensed under the GNU General Public License, version 3 (`LICENSE`).

The `GEN5_BATTLE` build ports the battle engine of Pokémon Black 2 and White 2 to HeartGold
(`docs/bw2_battle_port/`). Files under `src/battle_gen5/bw2/` and `include/battle_gen5/bw2/` come from
[pokebw2](https://github.com/fuddlesworth/pokebw2), which is GPL-3.0, at commit
`0d9be105b563c48dbff260a1e8d2e127f91ae35b`. Each such file keeps its path in pokebw2 under that directory, and any
change made for the port is marked in the file.

No Black 2 data is committed. A `GEN5_BATTLE=1` build extracts what it needs from a Black 2 ROM you dump yourself
(`baserom_b2_us.nds`, see `INSTALL.md`).
