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

`tools/scripts/emu_play.py` presses buttons, touches the lower screen, takes screenshots and saves emulator states, so
you can play through a sequence step by step. Emulation runs at about 250 frames per second, roughly 4× real time.
With A presses and touching the "Touch" button at (215,168), it gets as far as the controls tutorial of the new-game
intro.

Still to do here: finish scripting the intro up to the overworld and an in-game save. A battery save, unlike an
emulator savestate, stays valid across builds as long as the save layout doesn't change. Then write test sequences
on top of that save: a wild battle, levelling up, the move relearner. A save with a prepared party would cover the
most ground.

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

## Rule settings ported from hg-engine

These are also in `include/expansion_config.h`, and each defaults to its retail value. hg-engine applies most of them
as byte patches at retail addresses; here each is a named constant or a few lines of C.

| Setting | Retail | What it changes | Where |
|---|---|---|---|
| `FRIENDSHIP_EVOLUTION_THRESHOLD` | 220 | Friendship needed for friendship evolutions | `GetMonEvolution`, `src/pokemon.c` |
| `VITAMIN_EV_CAP` | 100 | Highest EV vitamins can reach (later games: 252) | `MAX_EV_VITAMINS`, `src/use_item_on_mon.c` |
| `OVERWORLD_POISON_DAMAGE` | 1 | 0 stops poison damage outside battle | `FieldSystem_UpdatePoison`, `src/field/field_control.c` |
| `REUSABLE_TMS` | 0 | TMs aren't used up | `TMHM_IsUsedUpWhenTaught`, `include/item.h` |
| `DELETABLE_HMS` | 0 | HM moves can be forgotten for new moves | `MoveIsUnforgettableHM`, `include/item.h` |
| `LEVEL_CAP_VAR` | 0 | Level cap read from a script variable | `GetLevelCap`/`LevelCap_LimitExp`, `src/pokemon.c` |
| `LEVEL_CAP_LIMITS_RARE_CANDY` | 1 | Whether Rare Candy obeys the cap | `GetRareCandyLevelCap`, `include/pokemon.h` |
| `EXPERIENCE_FORMULA_GEN` | 4 | 5: Black/White formula, scaled by the level difference | `ScaleExpByLevels`, `src/battle/battle_command.c` |
| `ENCORE_TURNS` / `DISABLE_TURNS` | 0 | Fixed lengths, in turns (later games: 3 and 4); 0 keeps the random ones | `src/battle/battle_command.c` |
| `FAST_TEXT_CHARS_PER_FRAME` | 0 | Always fastest text, several characters per frame | `RunTextPrinter`, `src/text.c`; `Options_GetTextFrameDelay` |
| `NO_ITEMS_IN_TRAINER_BATTLES` | 0 | The Bag can't be used in trainer battles | `src/battle/battle_controller_player.c` |
| `SHINY_ODDS` | 8 | Shiny chance out of 65536 (later games: 16); 8 or more | `SHINY_CHECK`, `src/pokemon.c` |
| `LOW_HP_WARNING_SOUND` | 1 | 0 stops the low-HP beeping in battle | `Task_UpdateCriticalHpMusic`, `src/battle/battle_main.c` |
| `SKIP_INTRO_INFO_MENU` | 0 | A new game skips the control/adventure info menu before Oak | `OakSpeech_DoMainTask`, `src/oaks_speech.c` |

### Differences from hg-engine (bugs it has that these avoid)

- **`DELETABLE_HMS`:** hg-engine makes `MoveIsHM` return FALSE for every HM. That also:
  - switches the bag's "booted up an HM" message to the TM one;
  - makes the party menu use HMs up, because it decides consumption from `MoveIsHM`. That's why hg-engine requires
    `REUSABLE_TMS` with it.

  Here only the "can't forget" checks change (summary screen and battle party menu), so the two settings are
  independent.
- **`REUSABLE_TMS`:** hg-engine also caps each TM at 1 in the bag. Then a second copy can't be added: buying one or
  getting one from a script fails as if the bag were full. Here TMs simply aren't used up.
- **Level cap:** hg-engine's `Pokemon_TryLevelUp` clamps experience to the cap level's amount even when the Pokémon is
  already above the cap (traded in, or the cap was lowered). That leaves its experience below its level. Here gains
  are limited (`LevelCap_LimitExp`) and existing experience is never reduced.

- **Encore and Disable:** hg-engine writes 3 and 4 into the turn counters. The counter runs down at the end of every
  turn, the turn of use included, and the effect ends one turn after it reaches 0. So a counter of N lasts N + 1
  turns; this matches Gen 4's documented 4–8 turns for `rand % 5 + 3`. hg-engine's Encore therefore lasts 4 turns and
  its Disable 5, one more than in later games. Here the settings are in turns and the counter gets turns − 1.
- **Experience formula:** hg-engine computes `(2L + 10)^2.5` with floating-point `sqrt` (software floating point on
  the DS) and patches overflow with an approximation. Here it's done with integers: a 64-bit integer square root and
  16.16 fixed point. That stays within 1 point of the floating-point formula for every pair of levels from 1 to 100
  and base experience up to 255.

  The cap applies to battle experience, the Day Care (both the amount gained and the level the Day Care man
  reports), the Pokéwalker, and Rare Candy (optional). Like level 100 Pokémon in this game, capped Pokémon skip the
  experience step in battle, so they also get no EVs from battles.

- **Shiny odds:** hg-engine's `SHINY_CHECK` is `<= SHINY_ODDS`, so its default of 8 gives 9 in 65536, not the 1 in
  8192 its comment says. Here it's `<`, as in retail.
- **Skipping the info menu:** hg-engine patches the first entry of `OakSpeech_DoMainTask`'s jump table to run the
  "No info needed" state, which skips the title music change and the lower screen's graphics loading. Here the
  first state still does both.
- **No items in trainer battles:** hg-engine's version also stops the AI from using items; here opponents still do.

### hg-engine's options, one by one

From hg-engine's `include/config.h` (October 2026). "Source" means the decomp already has it as editable source data,
so no setting is needed.

| hg-engine option | Here |
|---|---|
| `EXPERIENCE_FORMULA_GEN` | Gen 4 and 5 (`EXPERIENCE_FORMULA_GEN`); Gen 6+ to do |
| `FRIENDSHIP_EVOLUTION_THRESHOLD`, `UPDATE_VITAMIN_EV_CAPS`, `UPDATE_OVERWORLD_POISON`, `REUSABLE_TMS`, `DELETABLE_HMS`, `DISABLE_ITEMS_IN_TRAINER_BATTLE`, `SHINY_ODDS`, `DISABLE_CRITICAL_HP_WARNING`, `SKIP_TUTORIAL_INFO` | Done (see the table above) |
| `IMPLEMENT_LEVEL_CAP`, `LEVEL_CAP_VARIABLE`, `UNCAP_CANDIES_FROM_LEVEL_CAP` | Done (`LEVEL_CAP_VAR`, `LEVEL_CAP_LIMITS_RARE_CANDY`) |
| `ALLOW_LEVEL_CAP_EVOLVE` | To do: evolving by level while at the cap |
| `MART_EXPANSION`, `POKEATHLON_SHOP_EXPANSION`, `EXPAND_TRAINER_PRIZE_MONEY`, `EXPAND_TRAINER_GENDER_TABLE`, `EXPAND_MUSIC_TABLES`, `EXPAND_ROAMERS`, `BUILD_DUMPED_EVENTDATA`, `BUILD_DUMPED_SCR_SEQ` | Source |
| `STATIC_HP_BAR`, `RESTORE_ITEMS_AT_BATTLE_END`, `IMPLEMENT_REUSABLE_REPELS`, `DISABLE_END_OF_TURN_WEATHER_MESSAGE`, `ENTIRE_PARTY_AFFECTS_ROCK_SMASH`, `PLAY_MON_VICTORY_POSE` | To do, small |
| Ball generations (`NEST_`, `NET_`, `REPEAT_`, `TIMER_`, `DUSK_`, `QUICK_`, `MOON_`, `FRIEND_BALL_GENERATION`), `NATURAL_GIFT_POWER_GEN` | To do, small: later multipliers in the catch formula, and power tables |
| `IMPLEMENT_CRITICAL_CAPTURE`, `IMPLEMENT_CAPTURE_EXPERIENCE` | To do (see below) |
| `IMPLEMENT_NEW_EV_IV_VIEWER`, `IMPLEMENT_TRANSPARENT_TEXTBOXES`, `IMPLEMENT_WILD_DOUBLE_BATTLES`, `FRIENDSHIP_EFFECTS`, `AI_CAN_GRAB_ITEMS` | To do, medium |
| `TYPE_EFFECTIVENESS_GEN`, `FAIRY_TYPE_IMPLEMENTED` | Step 5 |
| `HIDDEN_ABILITIES` | Step 2, then "New ideas" |
| `EXPAND_PC_BOXES`, `ITEM_POCKET_EXPANSION`, `MEGA_EVOLUTIONS`, `PRIMAL_REVERSION` | Larger formats (save changes) |
| `PROTEAN_`, `BATTLE_BOND_`, `SNOW_WARNING_`, `UNSEEN_FIST_GENERATION`, `CORROSIVE_GAS_IMPLIED_BEHAVIOUR`, `VANILLA_PARADOX_BOOSTER_ENERGY_BEHAVIOUR`, `VANILLA_MYTHICALS`, `PREVENT_SELECTING_BERRY_PREREQUISITE_MOVES_GENERATION`, `BLOCK_LEARNING_UNIMPLEMENTED_MOVES`, `CHAMPIONS_*`, `IMPLEMENT_SEASONS`, `IMPLEMENT_DYNAMIC_WILD_SPECIES_FORMS`, `IMPLEMENT_DEXIT_FORMS_MECHANICS`, `THUNDER_STORM_WEATHER_ELECTRIC_TERRAIN`, `FOG_WEATHER_MISTY_TERRAIN`, flags for Mega/Z/Dynamax/Tera | Only matter once later moves, abilities, species or terrains exist |
| `APPLY_ANTIPIRACY`, `IMPLEMENT_BDHCAM_ROUTINE`, `UPDATE_MACHINE_MOVE_LABELS`, `CRY_PSEUDOBANK_START`, `ALLOW_SAVE_CHANGES` | Part of how hg-engine patches the ROM, or of its expanded TMs and cries |

### Still to port

- **Experience formulas of Gen 6 and later:** these no longer split experience among participants (the Exp. Share
  gives everyone a share). Only Gen 4 and Gen 5 are done.
- **Critical captures:** `BattleSystem_CalculateBallShakes` in `src/battle/battle_command.c`. It also needs the
  one-shake animation.
- **Capture experience:** hg-engine runs the experience task inside the catch task, with global variables that save
  and restore its state. Here the battle scripts are source, so a cleaner port is to run the
  `BATTLE_SUBSCRIPT_GRANT_EXP` commands (`CalcExpGain`, `StartGetExpTask`, `WaitGetExpTask`) from
  `subscript_0011_ThrowBall.s` after a successful catch, with `battlerIdFainted` set to the caught Pokémon.

  One catch: `StartCatchMonTask` also handles the Pokédex entry and the nickname prompt. So experience would come
  after the nickname rather than before it, as it does in later games, unless the catch task is split. Test this in
  a real battle.
- **Text, display and convenience options:** 60 fps in battle, always having the National Dex, wild double battles,
  a transparent text box, the EV/IV summary view, reusable Repels, a static HP bar, restoring items after battle.
- **Battle mechanics updates:**
  - Fury Cutter: hg-engine stops the boost after 3 uses (2 doublings), which goes with its Gen 6 base power of 40.
    Retail stops after 5 uses, 4 doublings from 10, so both top out at 160. Only change this together with the move's power in
    `waza_tbl.json`.
  - All of hg-engine's new move and ability effects, which are large.
- **Larger formats:** Fairy type, hidden abilities, Mega Evolution, 30 PC boxes. These change the save; see the
  steps above.

### Bugs looked at in the retail code

- `BtlCmd_CalcExpGain` divides by the number of standing participants, which can be 0, for example when the last
  participant fainted together with the foe while a party member holds an Exp. Share. On this runtime `_s32_div`
  doesn't trap on 0, and the result only goes to standing participants (none), so this is harmless. It's noted in
  the code for anyone who changes the formula.
- `ApplyPoisonStep` was declared `BOOL` but returns three values. It now returns the `FIELD_POISON_*` constants as
  `int`; the code is the same.

### Notes for adding settings

- **Assembly files include the settings too,** through `constants/pokemon.h`. The CodeWarrior assembler's
  preprocessor fails on very long joined `#if` lines, so `EXPANSION_CHANGES_GAME` is set by one short `#if` per
  setting.
- **Every C file sees the settings,** since `include/config.h` (through `global.h`) includes `expansion_config.h`.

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
