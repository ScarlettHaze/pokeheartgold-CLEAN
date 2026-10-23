# Expansion plan: making this decomp do what hg-engine does

This is the roadmap for lifting the game's built-in limits (more species, moves, abilities, TMs, types) directly in
the source. It's written so that anyone can pick up where the last person stopped. hg-engine
(https://github.com/BluRosie/hg-engine) gets there by patching a retail ROM. Here the same results are ordinary
source changes.

## Ground rules

1. **The default build must stay byte-identical to retail.** Every change that alters the game sits behind a switch
   in `include/expansion_config.h`, and the switch defaults to 0. With every switch at 0:
   - HeartGold sha1 `4fcded0e2713dc03929845de631d0932ea2b5a37`
   - SoulSilver sha1 `f8dc38ea20c17541a43b58c5e6d18c1732c7e582`
2. **Switch on means no compare.** If any switch in `include/expansion_config.h` is set to a non-zero value,
   `config.mk` sets `COMPARE := 0` by itself, so `make` builds without checking against retail.
3. **Code that's the same under both settings goes through a macro or typedef.** For example, `LevelUpLearnsetEntry`
   is `u16` in retail and `u32` when expanded. With the switch at 0 this compiles to the same code. Only use
   `#if EXPANDED_X` where behaviour really differs.
4. **No leaked Nintendo/Game Freak source** (gs_project, NitroSDK source). Use public, clean-room information only.
   Names from public decomps (pokeplatinum, pokeemerald) are fine. hg-engine's README allows reuse of its code and
   data if the result stays free and credits it (see its `CREDITS.md`).
5. **After every step:** build both games, check the hashes, then commit.

## How to build and check

```sh
export LM_LICENSE_FILE=$PWD/tools/mwccarm/license.dat
./scripts/build.sh compare_heartgold    # retail check, all switches 0
./scripts/build.sh compare_soulsilver
./scripts/build.sh heartgold            # with switches on (COMPARE is forced to 0)
```

With a switch on, code is built in `build/<rom>.expanded`, so switching back doesn't recompile the retail objects.
Data archives are always built inside `files/`. They rebuild when a switch changes only if their make rule lists
`include/expansion_config.h`, so add it to the rule of every archive a new switch affects (as `wotbl.mk` does).

## Testing a changed ROM headless

DeSmuME's Python binding runs the ROM without a screen, so you can script inputs and take screenshots:

```sh
python3 -m venv venv && venv/bin/pip install py-desmume
SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy venv/bin/python tools/scripts/boot_test.py \
    build/heartgold.us/pokeheartgold.us.nds out.png 900
```

The retail build shows the intro sunset at about 900 frames.

Still to do here: a save file, or a debug start option, that drops straight into a battle or a party with given
species, so expansions can be tested without playing through. `emu.input` presses buttons, and `emu.memory` can
read and write RAM.

## Steps

### 1. Learnsets: any move ID, up to 40 moves (`EXPANDED_LEARNSETS`), done but not tested in game

Done:
- `include/expansion_config.h` holds the switch. When any switch is on, `config.mk` turns off compare and builds in
  `build/<rom>.expanded`, so the retail objects are kept. The partition tools (`tools/*/build.py`) accept that folder
  too; their pins in `profile.json` were updated.
- `include/pokemon.h` defines `LevelUpLearnsetEntry` and the `LEVEL_UP_LEARNSET_*` masks for both formats.
- `include/constants/pokemon.h`: `MAX_LEARNED_MOVES` is 22 in retail and 42 when expanded.
- `src/pokemon.c`, `src/move_relearner.c`, `src/field/scrcmd_move_tutor.c` and `src/scrcmd_move_relearner.c` now
  use the typedef, `MOVE_RELEARNER_LIST_END` and sized buffers.
- `files/poketool/personal/wotbl.json.txt` emits `LevelUpMove level, move`, whose layout depends on the switch.
  `wotbl.mk` rebuilds the archive when `expansion_config.h` changes.
- Checked:
  - with the switch at 0, both games match and the retail `wotbl.narc` is byte-identical;
  - with it at 1, the game builds, the archive holds 16-bit pairs (Bulbasaur: Tackle 1, Growl 3, Leech Seed 7,
    Vine Whip 9), and the ROM boots to the intro.

Left:
- Test in game, which needs a save (see "Testing" above):
  - starting moves of a new Pokémon;
  - learning a move on level up;
  - the move relearner;
  - egg moves (`src/get_egg.c`).
- Give a species more than 20 moves, or a move above 511, and check that both work.

### 2. Abilities above 255 (`EXPANDED_ABILITIES`)

Abilities are stored in one byte in several places:
- species data: `BASE_STATS.abilities[2]` in `include/pokemon_types_def.h`, built from `personal.json`;
- the Pokémon itself: `ability` at 0x0D of the box data and at 0x15 of the `PokemonDataBlockA` layout in the same
  header;
- battle: `include/battle/battle.h:230` and `battle_controller_packets.h:298`;
- other copies: `scrcmd_9.h`, `frontier/battle_castle.h`, `pokewalker_ir.h`, `pc_box_internal.h`,
  `pokemon_summary_internal.h`, `save_trainer_house.h`;
- function parameters: `GiveMon`, `ChangePersonalityToNatureGenderAndAbility`.

Plan:
1. Add `typedef u8/u16 AbilityId`.
2. Species data has room to grow, but box data has a fixed size, because it's encrypted and checksummed in
   `BoxPokemon` blocks. Ideas:
   - store the high byte in an unused field, so the save layout stays the same;
   - or widen the field and move the bytes after it.
   Check which Pokémon data fields are free first: `GetMonData`/`SetMonData` in `src/pokemon.c`.
3. Ability names live in msg `0720`/`0721`/`0722`, which hold any number of lines.
4. Ability checks are mostly in `src/battle/battle_util.c`, plus `battle_command.c`, `trainer_ai.c` and
   `battle_system.c`.

### 3. More TMs/HMs (`EXPANDED_TMHMS`)

- Compatibility is 128 bits (`tmhm_1`…`tmhm_4` in `BASE_STATS`), built from `personal.json`.
- The count is `NUM_TMS`/`NUM_HMS`/`NUM_TMHMS` in `include/constants/items.h`; `sTMHMMoves` is in `src/item.c`.
- Widening the bits changes `BASE_STATS`, so all readers of `tmhm_*` need updating (grep `tmhm_`). Also the bag's TM
  pocket size and the TM items in `item_data.csv`.

### 4. More species (`EXPANDED_SPECIES`)

The largest step. `docs/ADDING_CONTENT.md` lists every file per species. The hard parts:
- Form IDs sit right after the eggs: `SPECIES_DEOXYS_ATK` (496) and on in `include/constants/species.h`.
  `src/pokemon_icon_idx.c:661` still hardcodes `496 + form - 1`; replace it with `SPECIES_DEOXYS_ATK + form - 1`.
- Save data sized by the species count: `include/pokedex.h` (`NUM_DEX_FLAG_WORDS`, `caughtLanguages`) and
  `include/frontier_save_access.h:9` `u16 stats[3][495]`, which should use a species constant. The save has a fixed
  size, so check the room left in each save block (`src/save*.c`).
- Graphics archives indexed by species: pokegra, icons, footprints, sprite animations `a/1/8/0` (still binary;
  convert it first, as was done for the move animations).
- Cries are in the SDAT sound archive, which still needs a tool that can unpack and repack it.
- Remaining hardcoded species numbers: `src/wifi_club/wifi_club_app.c:3151` (`== 495`).

### 5. New types, e.g. Fairy (`EXPANDED_TYPES`)

- Type constants are in `include/constants/pokemon.h`. `TYPE_MYSTERY` (9) is the unused "???" slot; Fairy can go
  after `TYPE_DARK` (17).
- The type chart is `sTypeEffectiveness` in `src/battle/battle_util.c:2083`.
- Type names are in msg; type icons are in the summary, Pokédex and battle graphics archives.
- Hidden Power, Judgment/Plates (`src/battle`), Arceus forms and Natural Gift need the new type too.

## General cleanup that helps every step

From an earlier audit, roughly in order of value:

1. **Name the archives.** 164 archives are still loaded as `NARC_a_X_Y_Z`, in 1,556 places
   (`include/filesystem_files_def.h`, `filesystem.mk`). Rename them after their contents, like
   `NARC_poketool_personal_personal`.
2. **Constants for move animations.** `files/battledata/move_anim/*.s` has 2,292 `CallFunc <number>` lines. Add
   enums for `gBattleAnimFuncTable` (`src/battle/battle_anim_func_tables.c`), the emitter callbacks
   (`gBattleAnimEmitterCallbackTable`, `src/battle/battle_anim_data.c`) and the particle resources. Then teach
   `tools/scripts/battle_anim_disasm.py` to print the names.
3. **Raw pointer offsets.** 17 are left, e.g. `(u8 *)frontier + 0x954` in `src/frontier_save.c` and several in
   `src/wifi_plaza/wifi_plaza_instrument.c`. Replace them with struct fields.
4. **Local `extern`s.** 323 `.c` files declare externs locally. Moving them to headers can change the literal pool
   order, so check each moved file with the build compare.
5. **Remaining assembly.** 17 files under `asm/`, mostly `*_bss.s`; convert them to C.
6. **`unk` fields.** 117 names are left, mostly in `src/lobby/*.cpp` and `src/field/dowsing_mchn.c`.
7. **Binary archives.** 196 are tracked under `files/a/`. Convert the ones hacks touch most first: sprite
   animations `a/1/8/0`, then the SDAT for cries.

## Known issue

`gWifiSetupMbParentData` depends on where it ends up in memory (see `docs/ADDRESS_INDEPENDENCE.md`). Moving code
near it in an expanded build can break Wi-Fi setup.
