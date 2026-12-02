# Adding species, moves, abilities and items

What you have to edit to add new content, as of this branch. Paths are relative to the repository root.

Three kinds of things need editing:

- **Source data** (JSON, CSV, `.gmm` text, PNG): edit it and the build regenerates the archive.
- **Binary archives**: committed `.narc` files with no source in the repository. You need an external
  NARC/data editor for these, or a converter that turns them into source first.
- **C code**: tables and checks indexed by species, move or ability.

Data that is a binary archive is marked **(binary)** below.

## Limits to know first

| Limit | Where | Effect |
|---|---|---|
| Abilities are a `u8` | `BASE_STATS.abilities[2]` (`include/pokemon_types_def.h`), Pokémon data | At most 255 abilities |
| Level-up learnset entries pack the move into 9 bits and the level into 7 | `LEVEL_UP_LEARNSET_*` in `include/pokemon.h` | Moves above 511 can't be learned by level without changing the format |
| TM/HM compatibility is 128 bits | `tmhm_1`…`tmhm_4` in `BASE_STATS` | At most 128 TMs/HMs |
| Up to 7 evolutions per species | `MAX_EVOS_PER_POKE` | |
| Egg move lists mark each species as `20000 + species` | `LoadEggMoves`, `src/get_egg.c` | Move IDs must stay below 20000 |
| Alternate forms have species-like IDs right after the eggs | `SPECIES_DEOXYS_ATK` (496) … `SPECIES_ROTOM_MOW` (507) in `include/constants/species.h` | New species push these IDs up (see below) |
| The save layout depends on the species count | see "Save data" below | Changing it breaks old saves, and the save has a fixed size |

## Adding a species

`EXPANDED_SPECIES` adds species from `files/species_expansion/` without editing the files below: see "More species" in
`docs/EXPANSION_PLAN.md`. To add one more there, put its National Dex number in `selection.txt` and run
`tools/scripts/import_species.py`, `import_species_graphics.py` and `gen_species_constants.py` on an hg-engine checkout.
The rest of this section is what changing the retail data by hand takes.

### Constants

- `include/constants/species.h`: add `SPECIES_*`, and raise `NATIONAL_DEX_COUNT` / `MAX_SPECIES` (both are
  `SPECIES_ARCEUS` now). `SPECIES_EGG`, `SPECIES_BAD_EGG`/`SPECIES_MANAPHY_EGG` and the form IDs
  (`SPECIES_DEOXYS_ATK` … `SPECIES_ROTOM_MOW`, `NUM_SPECIES`) come after the last species and must move up with it.
  `ResolveMonForm` (`src/pokemon.c`) maps a species and form to these IDs.

### Source data (rebuilt by `make`)

- Base stats, types, abilities, items, egg groups, TM/HM bits: `files/poketool/personal/personal.json`
- Evolutions: `files/poketool/personal/evo.json`
- Experience curve is per growth rate, not per species: `files/poketool/personal/growtbl.csv`
- Battle sprites: `files/poketool/pokegra/pokegra/<number>/{male,female}/{front,back}.png` and palettes
  (`pokegra.mk`); alternate forms in `files/poketool/pokegra/otherpoke/` (`otherpoke.txt`)
- Party/box icons: `files/poketool/icongra/poke_icon/`, plus the palette number per species and form,
  `sPokemonPalNoBySpeciesAndForm` in `src/pokemon_icon_idx.c`
- Footprints: `files/poketool/pokefoot/pokefoot/pokefoot_*.png`
- Following Pokémon: `files/fielddata/tsurepoke/tp_param.csv` (+ `include/constants/follow_mon_idx.h`) and the
  overworld models in `files/data/mmodel/mmodel/`
- Pokédex data and sort orders: `files/application/zukanlist/zkn_data/zukan_data.json`; height/weight
  comparison: `zukan_hw_data`; habitat areas: `zukan_enc.json`
- Level-up learnsets: `files/poketool/personal/wotbl.json` (one list per species and alternate form)
- Egg moves: `files/fielddata/sodateya/kowaza_list.json`
- Sprite heights (how far the sprite sits above the picture's bottom): `files/poketool/pokegra/height.json`, and for
  the alternate forms `height_o.json` (in the order `GetMonPicHeightBySpeciesGenderForm` reads them)
- Johto Pokédex numbers: `files/poketool/johtozukan.json`
- Pokéathlon stats: `files/poketool/personal/performance.json` (one record per species and form; a new record also
  needs `sPokeathlonPerformanceArcIdxs` in `src/pokemon.c` updated)
- Move tutor compatibility: `files/fielddata/wazaoshie/waza_oshie.json`
- Wild encounters: `files/fielddata/encountdata/` (and `files/arc/headbutt.*`, `safari_enc.narc` **(binary)**)
- Trainer parties: `files/poketool/trainer/trainers.json`
- Text (`files/msgdata/msg/*.gmm`; the generated `msg_XXXX.h` shows each line):
  - `msg_0237` name, `msg_0238` name with article
  - `msg_0816`/`msg_0823` category ("Seed Pokémon"), `msg_0817`–`msg_0828` names and categories in the other
    languages
  - `msg_0803`–`msg_0810` Pokédex entries (per language), `msg_0812`–`msg_0815` weight and height text

### Binary archives

- Battle sprite animations: `files/a/1/8/0` **(binary)**, read by `NARC_ReadPokepicAnimScript`
- Pokéwalker icons and pictures: `files/a/2/4/8`, `files/a/2/5/6` **(binary)**
- Cries: inside `files/data/sound/gs_sound_data.sdat` **(binary; needs an SDAT editor)**
- Pal Park / Pokémon Battle Revolution data in `files/pbr/` **(binary)**, only if you care about those features

### Tables in C, one entry per species

- `src/follow_mon.c`: `sModelIndexLUT`, `sFormMaxLUT`, `sFemaleFlagLUT` (following Pokémon models, forms, female models)
- `src/pokemon.c`: `sPokeathlonPerformanceArcIdxs` (index into `performance.narc`)
- `src/pokeathlon/pokeathlon_course_event_sets_and_files.c`: `gPokeathlonPerformanceFileIds`
- `src/application/footprint_stamp_nature_effects_and_inks.c`: `gFootprintStampSpeciesFootprints`
- `src/application/pokewalker/pokewalker_packed_data.c`: `gPokewalkerPictureFiles`
- `src/pokemon_icon_idx.c`: `sPokemonPalNoBySpeciesAndForm`
- `src/easy_chat_menu.c`: `sECMenu_Pokemon_AtoL` / `_MtoZ` (alphabetical Easy Chat lists) and `sECMenuInitialList*`; with `EXPANDED_SPECIES`, run `tools/scripts/gen_easy_chat_species.py` again after changing them
- `src/frontier/battle_hall_sets.c`: `gBattleHallSetSpecies` (Battle Hall)
- `src/application/main_menu/main_menu_util_templates_and_agb_tables.c`: `gAgbSpeciesMap`,
  `gAgbKeepFirstAbilitySpecies` (Pal Park migration from GBA games)

### Save data

- The Pokédex (`include/pokedex.h`): seen/caught flag words and `caughtLanguages` are sized from
  `NATIONAL_DEX_COUNT`.
- Battle Frontier records: `struct FrontierSpeciesRecords` (`include/frontier_save_access.h`) is `stats[3][495]`,
  written as a number.
- Pokéathlon: `PokeathlonSavePrefix` (`include/pokeathlon/pokeathlon_save.h`) has a 0x1F0-byte block, which looks
  like one byte per species (the medals).

These change the save's size. Each save block has to fit its sector (`include/constants/save_arrays.h`,
`src/save_arrays.c`), and existing saves stop loading.

### Checks against the species count

These use `NATIONAL_DEX_COUNT` / `MAX_SPECIES`, so they follow the constant, but they are where new species can
be rejected:

- Pokéwalker (`src/application/pokewalker/pokewalker_link.c`, `pokewalker_app_modes.c`, `pokewalker_event_log.c`)
- GTS (`src/gts/gts_wanted.c`)
- Wi-Fi Club (`src/wifi_club/wifi_club_app.c`)
- Pokéathlon medal counts (`src/pokeathlon/pokeathlon_trophies.c`, `pokeathlon_util_scores.c`)

## Adding a move

- `include/constants/moves.h`: add `MOVE_*`, raise `NUM_MOVES`.
- Move data (power, type, accuracy, PP, effect, category, target, priority, flags):
  `files/poketool/waza/waza_tbl.json`. The values are the constants in `include/constants/moves.h`
  (`CATEGORY_*`, `RANGE_*`, `MOVE_FLAG_*`, `CONTEST_TYPE_*`), `include/constants/move_effects.h` (`MOVE_EFFECT_*`)
  and the `TYPE_*` constants; the layout is `MoveTbl` in `include/move.h`. A new effect needs a new effect script
  (below).
- Text: `msg_0750` name, `msg_0751` name in capitals, `msg_0749` description.
- Battle script run for the move: `files/battledata/script/` (`move_seq.mk` builds `a/0/0/0`, one script per
  move). The move's effect indexes the effect scripts (`effect_seq.mk`, `a/0/3/0`); shared pieces are subscripts
  (`subscript.mk`).
- Animation: `files/a/0/1/0` **(binary)**, one per move.
- Moves handled specially in C: `src/battle/battle_util.c`, `battle_controller_player.c`,
  `battle_controller_opponent.c`, `battle_command.c`, `trainer_ai.c` (search for the `MOVE_*` constant of a
  similar move).
- Who can learn it: level-up `wotbl.json` (9-bit move field, see Limits), egg moves `kowaza_list.json`, TMs/HMs `sTMHMMoves` in `src/item.c` plus the species' TM/HM bits in
  `personal.json`, tutors `sTutorMoves` in `src/field/scrcmd_move_tutor.c` plus `waza_oshie.json`.
- Easy Chat: `sECMenu_Move_AtoL` / `_MtoZ` in `src/easy_chat_menu.c`.

## Adding an ability

- `include/constants/abilities.h`: add `ABILITY_*`, raise `NUM_ABILITIES` (at most 255, see Limits).
- Text: `msg_0720` name, `msg_0721` name in capitals, `msg_0722` description.
- Give it to species in `personal.json`.
- What it does is C code: mostly `src/battle/battle_util.c`, also `battle_command.c`,
  `battle_controller_player.c`, `trainer_ai.c`, `battle_system.c`; out of battle `src/pokemon.c` and
  `src/field/encounter_check.c` (for example Static and Magnet Pull on wild encounters).
- Easy Chat: `sECMenu_TypesAndAbilities` in `src/easy_chat_menu.c`.

## Adding an item

- `include/constants/items.h`: add `ITEM_*`, raise `ITEMS_COUNT` (`ITEM_MAX` follows).
- Item data: `files/itemtool/itemdata/item_data.csv`; icons: `files/itemtool/itemdata/item_icon/`.
- `sItemNarcIds` in `src/item.c` (sized `[ITEMS_COUNT]`): data file, icon, icon palette and GBA item ID per item.
- Text: `msg_0222` name, `msg_0223` with article, `msg_0224` plural, `msg_0221` description.
- TMs: `sTMHMMoves` in `src/item.c`.

## What would make this easier

The remaining binary archives (sprite animations, move animations, cries) have no source form yet. Converting each to JSON or CSV with a build rule, like `waza_tbl.json`
and `wotbl.json`, would make them editable as text.
