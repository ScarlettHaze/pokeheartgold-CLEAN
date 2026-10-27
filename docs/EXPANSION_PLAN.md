# Expansion plan: making this decomp do what hg-engine does

This is the roadmap for lifting the game's built-in limits (more species, moves, abilities, TMs, types) directly in
the source. It's written so that anyone can pick up where the last person stopped. hg-engine
(https://github.com/BluRosie/hg-engine) gets there by patching a retail ROM. Here the same results are ordinary
source changes.

## Current status (start here)

Everything below is committed on branch `claude/sleepy-ritchie-ipnguq` (which includes `claude/modest-franklin-kow8g2`).
With every setting at its retail value, both games still match retail (checked with clean builds on this branch).

| Area | State |
|---|---|
| Settings file `include/expansion_config.h`, plus retail detection in `config.mk` | Done |
| Learnsets (`EXPANDED_LEARNSETS`) | Done. Played in game: learning a move on level up works (Chikorita learns Razor Leaf at 6). Starting moves, the move relearner and egg moves not yet played |
| Rule settings from hg-engine (12 so far, see "Rule settings") | Done. All compiled together, checked in the disassembly, and the ROM boots. Played in game: fast text, and the Gen 5 experience formula (see "Tested in game"). The rest haven't been played in game |
| Headless emulator testing (`tools/scripts/boot_test.py`, `emu_play.py`) | Done: `emu_new_game_route29.txt` plays a new game up to a battery save on Route 29, which builds with other settings load |
| Abilities above 255 (step 2) | Researched: a save-compatible layout is proposed below, waiting for a decision |
| More species (step 4, `EXPANDED_SPECIES`) | Data, text, battle sprites, icons, sprite animations, cries and following Pokémon for 174 species are in: Gen 5 and the later evolutions of Gen 1–5 Pokémon. Wild encounters and regional forms are not. Played in game with the earlier 390-species list: a new game to Route 29, Snivy in the party, summary, a wild battle, cries, Snivy and Reshiram following |
| Forms (Gen 5 forms and regional forms of Gen 1–5 Pokémon) | Not started; next (see "Forms" under step 4) |
| Fairy type (`FAIRY_TYPE`) | Done |
| More TMs, new types beyond Fairy (steps 3 and 5) | Not started |
| Options from the G4Patcher patches (see "Options ported from the G4Patcher patches") | Done, SlotMachines included. Compiled together; play-testing in progress |
| Critical captures, the remaining hg-engine options | Not started (see "Still to port") |
| New ideas beyond hg-engine | Listed, not started (see "New ideas") |

Suggested next steps, in order:
1. Play-test the rest from the Route 29 save: a level cap, Encore and Disable lengths (these need an opponent or a
   party Pokémon that knows the moves), a TM without it being used up, the move relearner with wide learnsets, and
   the Bag being blocked in a trainer battle.
2. Step 2 (abilities above 255): approve or change the proposed layout, then implement it.
3. The smaller hg-engine options from "Still to port" and the small settings from "New ideas".

Building needs the Metrowerks compiler and the Nitro SDK tools (see INSTALL.md), which aren't in the repository. A
cloud session can build once they're uploaded: put them where INSTALL.md says, install `wine`, `wine32:i386`,
`binutils-arm-none-eabi`, `libpng-dev`, `libpugixml-dev` and `pkg-config`, and run `wineboot -i` with
`WINEPREFIX=$PWD/.local-tools/wineprefix` once. A clean build of one game takes about 15 minutes there.

### Tested in game

On the HeartGold build with every setting except the level cap changed, starting from the Route 29 save made by the
retail build:

| Test | Retail | Changed build | Expected |
|---|---|---|---|
| The retail save loads | | yes | yes |
| Experience from a wild Lv2 Hoothoot, Chikorita Lv5 | 16 | 15 | Gen 4: 58 × 2 / 7 = 16; Gen 5: ⌊58 × 2 / 5⌋ × (14/17)^2.5 + 1 = 15 |
| Experience from a wild Lv3 Hoothoot, Chikorita Lv5 | | 26 | Gen 5: ⌊58 × 3 / 5⌋ × (16/18)^2.5 + 1 = 26 (Gen 4 would give 24) |
| Level-up move at 6 | | learned Razor Leaf | Razor Leaf |
| Text speed | 1 character per frame | whole words at once | 4 characters per frame |

On the HeartGold build with every setting on (EXPERIENCE_FORMULA_GEN 7), from the same save:

| Test | Result | Expected |
|---|---|---|
| Party menu of Chikorita (knows all its level-up moves) | NICKNAME, no REMEMBER | the same |
| NICKNAME | naming screen; the new name shows, back on the same Pokémon | the same |
| Experience from a wild Lv4 Rattata, Chikorita Lv5 | 40 | ⌊57 × 4 / 5⌋ × (18/19)^2.5 + 1 = 40 |
| Battle end (RESTORE_HELD_ITEMS_AFTER_BATTLE, STATIC_HP_BAR on) | back in the field, no problem | the same |
| VICTORY_POSE: a wild Sentret faints | Chikorita plays its animation after the Sentret sinks, before "fainted!" | the same |
| TRANSPARENT_TEXTBOX: talking to the following Chikorita | the hedge and path show through the box; the field is normal after it closes | the same |
| EV_IV_SUMMARY: L, R, SELECT on the stats page | title EVs with all 0, IVs (HP 19, Atk 30, Def 8, ...), SKILLS with HP 20/20 | the same; Atk IV 30 gives 11, 9 with its nature |
| WILD_DOUBLE_BATTLES (chance set to 100 for the test, a second Pokémon added to the party): walking in Route 29 grass | "A wild SENTRET and PIDGEY appeared!", "Go! CHIKORITA and CHIKORITA!", both sides act; a Poké Ball is refused ("impossible to aim") until Pidgey faints, then it goes to the Sentret, which is caught with its battle HP and both Chikorita get Exp | the same |
| WILD_DOUBLE_BATTLES_SOLO (chance 100, only Chikorita in the party) | "Go! CHIKORITA!", the trainer's colours right, the target screen shows the empty place, both wild Pokémon attack Chikorita; a ball goes to the one left; when Chikorita faints, "blacked out!" and home | the same |
| FRIENDSHIP_EFFECTS (test build: friendship read as 255, survive and cure chances 100%): Chikorita poisoned, then 1 HP, in a battle with a Hoothoot | "CHIKORITA cured its poison status so you wouldn't worry!" at the end of the turn, PSN gone; "CHIKORITA toughed it out so you wouldn't feel sad!" at 1/20 HP after a hit that would knock it out | the same; the accuracy, critical-hit and Exp parts are chance and arithmetic changes, not checked on screen |
| FAIRY_TYPE: the party's Chikorita made a Clefairy with Charm (RAM edit) | summary: Type FAIRY with a pink icon, Charm with a FAIRY icon; in battle the Charm button is pink with the FAIRY icon | the same |

## Ground rules

1. **The default build must stay byte-identical to retail.** Every change that alters the game sits behind a setting
   in `include/expansion_config.h`, and the setting defaults to its retail value (marked `// retail:`). With every
   setting at its retail value:
   - HeartGold sha1 `4fcded0e2713dc03929845de631d0932ea2b5a37`
   - SoulSilver sha1 `f8dc38ea20c17541a43b58c5e6d18c1732c7e582`
2. **A changed setting means no compare.** `config.mk` runs the preprocessor on `include/expansion_config.h` and reads
   `EXPANSION_CHANGES_GAME`. When it's 1, `config.mk` sets `COMPARE := 0` and builds in `build/<rom>.expanded`. A
   new setting needs its own check at the bottom of the file (see "Notes for adding settings").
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

`config.mk` reads the settings with `arm-none-eabi-cpp`, or the host `cpp` when that isn't installed (the
`binutils-arm-none-eabi` package alone doesn't have it). If neither can read them, the build stops. Before this
fallback, a missing `arm-none-eabi-cpp` made every setting look retail, and a changed build went into `build/<rom>`.

To test a set of settings and then go back to retail:
1. Copy `include/expansion_config.h` with `cp -p` before editing it.
2. Build and test.
3. Copy it back with `cp -p`.

After a build with `EXPANDED_SPECIES` (or any setting that changes data in `files/`), the generated files it left in
`files/` must go before a retail build. Some archives are packed from every file in a folder, such as the party
icons in `files/poketool/icongra/poke_icon/`, so leftovers from the changed build end up in the retail archives. The
same goes for a changed build after the species list shrinks. To clean up:
1. Run `touch /tmp/before-switch` before the changed build.
2. Afterwards, delete the git-ignored files it wrote:
   `find files -type f -newer /tmp/before-switch | git check-ignore --stdin | xargs rm -f`.

`make clean-fs` also works, but then everything in `files/` is rebuilt. If that deletes `.naix` files, build their
`.narc` files first (`./scripts/build.sh COMPARE=0 files/.../x.narc`): a `.naix` is only written along with its
`.narc`, and the objects that include one ask for it by absolute path, which no rule makes.

`cp -p` keeps the old timestamp, so the retail objects aren't recompiled; changing `expansion_config.h` otherwise
recompiles nearly everything (about 30 minutes). `files/poketool/personal/wotbl.narc` must then be rebuilt by
deleting it. If a compare then fails only on `files/a/0/3/3`, run it again: the numbered copy is refreshed from
`wotbl.narc` on the next run.

## Testing a changed ROM headless

DeSmuME's Python binding runs the ROM without a screen, so you can script inputs and take screenshots:

```sh
python3 -m venv venv && venv/bin/pip install py-desmume
SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy venv/bin/python tools/scripts/boot_test.py \
    build/heartgold.us/pokeheartgold.us.nds out.png 900
```

The retail build shows the intro sunset at about 900 frames.

`tools/scripts/emu_set_party.py` changes the species (and form) of party Pokémon in a savestate. It decrypts and
re-encrypts them the way `src/pokemon.c` does, so new species and forms can be looked at without finding them in
the game. `tools/scripts/emu_play.py` presses buttons (J and K are the L and R shoulder buttons), touches the lower screen, takes screenshots and saves emulator states, so
you can play through a sequence step by step. Emulation runs at about 250 frames per second, roughly 4× real time.
With A presses and touching the "Touch" button at (215,168), it gets as far as the controls tutorial of the new-game
intro.

`tools/scripts/emu_new_game_route29.txt` plays a whole new game from power-on to a battery save on Route 29
(Chikorita, the Pokégear, Elm's number), in about 10 minutes:

```sh
SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy venv/bin/python tools/scripts/emu_play.py \
    hg.nds - route29.st shot @tools/scripts/emu_new_game_route29.txt
```

DeSmuME writes the battery save to `~/.config/desmume/<ROM file name>.dsv`. Unlike an emulator savestate, it stays
valid across builds as long as the save layout doesn't change: copy it to the name of another build's ROM, pick
CONTINUE, and that build starts on Route 29. The tall grass is a few steps west and south (`B1 W20 L1 HL6 D1 HD2 L1
HL6 D1 HD2`, then pace with `HU1 HD1`).

Things learned while writing it:
- The field menu is on X, and it only opens once Mom has unlocked it. A short direction press only turns the player;
  use `H` to walk, and turn first with a short press, or the first step of a hold after a turn is lost.
- Mashing A at the end of a conversation starts it again; finish with B, which also advances text.
- The second and later saves ask "There is already a saved file. Is it OK to overwrite it?", which takes one more A.
- The player's tile is three `s32`s (x, y, z) at the start of the first map object. In one emulator session it was
  at `0x022A2014`, but the heap differs between runs; find it by searching RAM for known coordinates, such as a warp
  tile from `files/fielddata/eventdata/zone_event/*.json` right after a warp.

## Steps

### 1. Learnsets: any move ID, up to 40 moves (`EXPANDED_LEARNSETS`), done, partly tested in game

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
- Test in game from the Route 29 save (learning a move on level up already works: Razor Leaf at 6):
  - starting moves of a new Pokémon;
  - the move relearner;
  - egg moves (`src/get_egg.c`).
- Give a species more than 20 moves, or a move above 511, and check that both work.

### 2. Abilities above 255 (`EXPANDED_ABILITIES`)

Abilities are stored in one byte in several places:
- species data: `BASE_STATS.abilities[2]` in `include/pokemon_types_def.h`, built from `personal.json`;
- the Pokémon itself: `ability` at 0x0D of the box data and at 0x15 of the `PokemonDataBlockA` layout in the same
  header;
- battle: `include/battle/battle.h:230`, the per-battler `abilities[BATTLER_MAX]` at `battle.h:129`, and
  `battle_controller_packets.h:298`;
- other copies: `scrcmd_9.h`, `frontier/battle_castle.h`, `pokewalker_ir.h`, `pc_box_internal.h`,
  `pokemon_summary_internal.h`, `save_trainer_house.h`;
- locals: `src/field/encounter_check.c` (the `ability` field at line 59 and the parameter of
  `EncounterSlot_AbilityInfluenceOnSlotChoiceCheck`) and `src/get_egg.c:657`;
- function parameters: `GiveMon`, `ChangePersonalityToNatureGenderAndAbility`.

Free space found:
- **Box data:** three fields are never used. Their `MON_DATA_UNUSED_*` ids are handled in `GetBoxMonData` and
  `SetBoxMonData` but called from nowhere else:
  - block B 0x19, `unused1`, 2 bits (`MON_DATA_UNUSED_113`);
  - block B 0x1A, `unused2`, 16 bits (`MON_DATA_UNUSED_114`);
  - block C 0x16, `unused`, 8 bits (`MON_DATA_UNUSED_121`).
- **Species data:** `BASE_STATS.padding_1A[2]` at 0x1A, right after `abilities[2]`, is never read. It holds exactly
  one high byte per ability, so the 0x2C-byte record keeps its size.

Proposed layout (save-compatible both ways):
1. Add `typedef u8/u16 AbilityId`, as `LevelUpLearnsetEntry` does.
2. Keep the low byte at block A 0x0D and put the high byte in block C 0x16. `MON_DATA_ABILITY` gets and sets both.
   Retail and old saves have 0 there, so their Pokémon keep their abilities. A save made by an expanded build still
   loads in retail; only abilities above 255 show wrong there.
3. With the switch on, read the species' high bytes from `padding_1A` in `GetMonBaseStat(BASE_ABILITY_1/2)`, and have
   the `personal.json` build write them there.
4. That leaves block B's 18 free bits for other features, for example a hidden-ability flag (see "New ideas").

Still to do before coding: check that the Pokéwalker and GTS paths copy box data whole rather than field by field,
and that `save_trainer_house.h` and the Frontier structs, which are in the save, can widen their own `ability`
fields. If one of them can't, it stores the high byte in its own padding or clamps to the low byte.

Then:
1. Ability names live in msg `0720`/`0721`/`0722`, which hold any number of lines.
2. Ability checks are mostly in `src/battle/battle_util.c`, plus `battle_command.c`, `trainer_ai.c` and
   `battle_system.c`.

### 3. More TMs/HMs (`EXPANDED_TMHMS`)

- Compatibility is 128 bits (`tmhm_1`…`tmhm_4` in `BASE_STATS`), built from `personal.json`.
- The count is `NUM_TMS`/`NUM_HMS`/`NUM_TMHMS` in `include/constants/items.h`; `sTMHMMoves` is in `src/item.c`.
- Widening the bits changes `BASE_STATS`, so all readers of `tmhm_*` need updating (grep `tmhm_`). Also the bag's TM
  pocket size and the TM items in `item_data.csv`.

### 4. More species (`EXPANDED_SPECIES`)

174 species after Arceus (`files/species_expansion/selection.txt`): Gen 5 (Victini to Genesect, #494–649), and
the 18 later evolutions of Gen 1–5 Pokémon. Those are Sylveon, Obstagoon, Perrserker, Cursola, Sirfetch'd, Mr. Rime,
Runerigus, Wyrdeer, Kleavor, Ursaluna, Basculegion, Sneasler, Overqwil, Annihilape, Clodsire, Farigiraf, Dudunsparce
and Kingambit. (The list had 390 species, Gens 5–7 and some of Gens 8–9, until it was cut down to fit a Kanto remake.
To change it, edit `selection.txt` and run `import_species.py`, `import_species_graphics.py`,
`gen_species_constants.py` and `gen_easy_chat_species.py` in that order; a new species may need a body shape in
`body_shapes.json` and stand-ins in `standins.json`.) Their data comes from hg-engine (`tools/scripts/import_species.py`, which
writes `files/species_expansion/species.json`), with stand-ins for the moves, abilities, items and evolution
methods this game doesn't have (`standins.json`; each record's "notes" lists the ones it uses).

How it fits in:
- IDs: the new species are 494–667 in National Dex order (the ID is the Dex number up to #649 Genesect; Sylveon is
  650 and so on, and `src/data/species_national_dex_numbers.h` has their numbers). The eggs move to 668–669 and the
  form IDs to 670–681
  (`include/constants/species_expanded.h`, written by `tools/scripts/gen_species_constants.py`). Tables that keep the
  retail layout (icon palettes, sprite animations, Pokéathlon stats) are looked up separately for the new species.
- Data files: with the setting on, each per-species file is built from a copy with the new species added
  (`tools/scripts/expand_species_data.py`, rules in `files/species_expansion/species_expansion.mk`): base stats,
  learnsets, evolutions, egg and tutor moves, sprite heights, Johto Dex, Pokéathlon stats, Pokédex data and search
  lists, the text banks (names, categories, Pokédex entries, heights, weights) and the sprite animations
  (`a/1/8/0`, moved to `files/species_expansion/a180_retail.dat`).
- Graphics: battle sprites in `files/species_expansion/pokegra/`, icons in `icons/`
  (`tools/scripts/import_species_graphics.py`). The new species have no footprints (a blank one is added).
- Following Pokémon: hg-engine's overworld frames and palettes are in `files/species_expansion/overworlds/`;
  `tools/scripts/make_follower_model.py` makes each model from the retail Bulbasaur (32×32) or Lugia (64×64) model,
  which it reproduces exactly from hg-engine's frames of those two. The models follow the retail ones (overworld model
  566 on, so mmodel 863 on and `tp_param` rows from hg-engine's follower properties), and their sprites follow the
  last retail sprite (1050 on, `src/data/species_follow_sprites.h`). The follow interactions' per-species attributes
  (a/2/3/1) come from a retail species with the same body shape (`src/data/species_follow_standins.h`).
- The Pokédex body shapes come from PokéAPI (`body_shapes.json`): hg-engine has placeholders.
- Save: the Pokédex flags grow (it still fits its save block); the Battle Frontier records and the Pokéathlon medals
  stay at their retail size and cover only the retail species.
- The ROM is 2 Gbit (`ROM_SIZE` in the Makefile): the new sprites don't fit in 1 Gbit.
- Pokéwalker: the new species can't be picked (it has no pictures of them).
- Cries: hg-engine's WAV files, in `files/species_expansion/cries/`. `tools/scripts/sdat_add_cries.py` makes each a
  PCM8 wave archive, as the retail cries are (a long cry gets a lower sample rate, so none is bigger than the largest
  retail one), with a bank sharing the retail cry bank file, after the 778 retail banks and wave archives
  (`GetCryArchiveNo` in `src/sound_playback.c`). The retail archive is
  `files/species_expansion/gs_sound_data_retail.sdat`. Shaymin's Sky Forme cry, bank 494, is marked with
  `SPECIES_EGG` instead of 494, which is now Victini. The sound heap is 64 KB larger (`SND_HEAP_SIZE`), taken from
  the main arena's unused ~120 KB: some screens leave under 20 KB of it free, about one retail cry.

- Pokédex: the National Dex list is in species order, which from Sylveon (#700) on skips numbers. The tile list
  shows a number from #1000 on with its first digit over the caught mark (the digits are dark when caught); no kept
  species has one now. With
  `FAIRY_TYPE` the type search has a Fairy button after Dark (`DEX_SEARCH_TYPE_FAIRY`), and the search-by-type lists
  are made again from the Fairy types (`tools/scripts/zukan_type_lists.py`).
- Learnsets: with `EXPANDED_LEARNSETS` (40 moves) every species keeps all its level-up moves; without it, the three
  with more than 20 lose their extra level 1 moves.
- Easy Chat: the new species' names are words after the retail ones (`EC_GROUP_NEW_POKEMON` in
  `include/constants/easy_chat.h`), in the Pokémon lists in alphabetical order
  (`tools/scripts/gen_easy_chat_species.py` writes `src/data/easy_chat_species_*.h`). A seen check and a word in a
  saved message use them like the retail ones.

Tested in game with the earlier 390-species list (HeartGold, every setting on, a save with the National Dex and some
new species seen or caught by RAM edit). Gholdengo, Miraidon and Rockruff are no longer in the list, and Wyrdeer is
now ID 657:

| Test | Result |
|---|---|
| Pokédex list scrolled to the end | #958 ... #999, then #1000 (Gholdengo, caught), #1007, #1008 (Miraidon) |
| Gholdengo's entry: info, area, size and forms pages | name, category, types, height and weight, entry text; "Area Unknown"; the size comparison with the player; both sprites |
| Type search, Fairy | the Fairy button after Dark, TYPE shows Fairy, 1 result: Sylveon #700 |
| Snivy Lv16 wins a battle | grows to 17, evolves into Servine; the following Pokémon becomes Servine |
| Rockruff Lv24 in the morning (`EVO_LEVEL_DAY` 25) | evolves into Lycanroc |
| Stantler Lv30 (level 31) | evolves into Wyrdeer (#899, ID 847) |
| A Snivy egg with 0 cycles left, walking | "Oh?", "SNIVY hatched from the Egg!", the naming screen with its icon |

Not played: the reversed cry (cry pattern 4: the same archive lookup as the other cries, which play), Easy Chat and
the Pokéathlon with the new species.

Tested in game with the 174-species list (HeartGold with `EXPANDED_SPECIES`, `FAIRY_TYPE` and `EXPANDED_LEARNSETS`):
- A new game plays through to the save on Route 29 (`emu_new_game_route29.txt`).
- The starter turned into new species with `tools/scripts/emu_set_party.py`, then its summary opened. Each shows its
  name, battle sprite, icon and types:
  - Sylveon (650): Fairy;
  - Kingambit (667, the last ID): Dark/Steel;
  - Victini (494, the first): Psychic/Fire;
  - Clodsire (664): Poison/Ground.

  Dex No. shows ??? because the Pokédex hasn't registered them.

Evolutions that need a regional form: the Galarian evolutions (Obstagoon, Perrserker, Cursola, Sirfetch'd,
Mr. Rime) are attached to the normal forms for now. So a Kanto Meowth traded holding a Metal Coat becomes Perrserker,
and a normal Corsola becomes Cursola at 38, which isn't how the later games work. Runerigus, Basculegion and Clodsire
have no pre-evolution yet (Galarian Yamask, white-striped Basculin, Paldean Wooper). The forms step below fixes both.

#### Forms (next)

Asked for: every form of the Gen 1–5 Pokémon.
- **Gen 5's own forms:** Basculin blue/white-striped, Darmanitan Zen Mode, Deerling and Sawsbuck seasons, the
  Therian forms of Tornadus, Thundurus and Landorus, Black and White Kyurem, Keldeo Resolute, Meloetta Pirouette,
  and Genesect's drives.
- **Regional forms of Gen 1–5 Pokémon:** Alolan, Galarian, Hisuian and Paldean.

Then the Galarian/Hisuian/Paldean evolutions above move onto their forms. hg-engine has the data
(`data/PokeFormDataTbl.c`, `FormToSpeciesMapping.c`, the `*_ALOLAN`/`*_GALARIAN`/… species). Here the form IDs come
after the eggs (`include/constants/species_expanded.h`), and `ResolveMonForm` in `src/pokemon.c` maps a species and
form to them.

Still missing:
- The Pokédex area data (they show as found nowhere), and female follower sprites (hg-engine has one sprite per new species).
- Wild encounters, trainers and gifts: the new species can't be found in the game yet.

### 5. New types, e.g. Fairy (`EXPANDED_TYPES`)

Fairy is done as `FAIRY_TYPE`, in the "???" slot (see the settings table). A type beyond the 18 still needs the steps
below.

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
| `EXPERIENCE_FORMULA_GEN` | 4 | 5: Black/White formula, scaled by the level difference; 6: X/Y, not split; 7: scaled and not split | `ScaleExpByLevels`, `src/battle/battle_command.c` |
| `ENCORE_TURNS` / `DISABLE_TURNS` | 0 | Fixed lengths, in turns (later games: 3 and 4); 0 keeps the random ones | `src/battle/battle_command.c` |
| `FAST_TEXT_CHARS_PER_FRAME` | 0 | Always fastest text, several characters per frame | `RunTextPrinter`, `src/text.c`; `Options_GetTextFrameDelay` |
| `NO_ITEMS_IN_TRAINER_BATTLES` | 0 | The Bag can't be used in trainer battles | `src/battle/battle_controller_player.c` |
| `SHINY_ODDS` | 8 | Shiny chance out of 65536 (later games: 16); 8 or more | `SHINY_CHECK`, `src/pokemon.c` |
| `LOW_HP_WARNING_SOUND` | 1 | 0 stops the low-HP beeping in battle | `Task_UpdateCriticalHpMusic`, `src/battle/battle_main.c` |
| `SKIP_INTRO_INFO_MENU` | 0 | A new game skips the control/adventure info menu before Oak | `OakSpeech_DoMainTask`, `src/oaks_speech.c` |
| `NEW_GAME_TEXT_SPEED` | 1 | Text speed a new game starts with (0 slow, 1 mid, 2 fast); from the FastTextDefault patch | `Options_Init`, `src/options.c` |
| `RARE_CANDY_EVOLVES_AT_CAP` | 0 | A Rare Candy at the cap evolves a Pokémon that can evolve by level, without a level up | `RareCandy_EvolvesAtCap`, `include/pokemon.h`; `use_item_on_mon.c`, `PartyMenu_ItemUseFunc_LevelUp` |
| `STATIC_HP_BAR` | 0 | HP bars move one pixel per frame whatever the maximum HP | `USE_SUBPIXELS_TEST`, `src/battle/battle_hp_bar.c` (the decomp's `FAST_HP_BARS`) |
| `NO_WEATHER_TURN_MESSAGE` | 0 | No end-of-turn weather message | `subscript_0104_WeatherContinue.s` |
| `ROCK_SMASH_WHOLE_PARTY` | 0 | Every party Pokémon's ability counts for Rock Smash items | `CheckRockSmashItemDrop`, `src/field/rock_smash_item.c` |
| `NATURAL_GIFT_POWER_GEN6` | 0 | Natural Gift +20 power | `GetNaturalGiftPower`, `src/battle/battle_util.c` |
| `RESTORE_HELD_ITEMS_AFTER_BATTLE` | 0 | Items used or lost in battle come back, Berries excepted (Gen 9) | `BattleSystem_RestoreHeldItems`, `src/battle/battle_main.c` |
| `CRITICAL_CAPTURE` | 0 | Critical captures, with one shake | `CriticalCapture_Roll`, `BattleSystem_CalculateBallShakes`, `src/battle/battle_command.c` |
| `MODERN_BALL_MULTIPLIERS` | 0 | Later Net, Repeat, Dusk, Quick, Nest, Timer and Moon Ball values | `BattleSystem_CalculateBallShakes` |
| `FRIEND_BALL_FRIENDSHIP` | 200 | Friendship of a Pokémon caught in a Friend Ball (Gen 8 onwards: 150) | `BattleSystem_CalculateBallShakes` |
| `VICTORY_POSE` | 0 | When a Pokémon faints, the other side's standing Pokémon animate and cry (not in link battles) | `Task_PlayFaintAnimation`, `src/battle/battle_controller_opponent.c` |
| `EV_IV_SUMMARY` | 0 | On the summary's stats page L shows EVs, R IVs, SELECT the stats; the title says which | `PokemonSummary_HandleInput`, `PokemonSummary_ShowStatsMode` (`src/pokemon_summary*.c`) |
| `TRANSPARENT_TEXTBOX` | 0 | Field message boxes are alpha-blended over the map (`TRANSPARENT_TEXTBOX_OPACITY`, 12/16) | `DialogBox_LoadFrame` (`src/dialog_box.c`); restored in `ClearFrameAndWindow2` and `RemoveWindow` |
| `WILD_DOUBLE_BATTLES` | 0 | `WILD_DOUBLE_BATTLE_CHANCE` (10) percent of grass and surfing encounters are two wild Pokémon, when two party Pokémon can battle; balls only once one is left | `FieldSystem_PerformLandOrSurfEncounterCheck`; `BattleController_EmitSelectItem`, `Task_GetPokemon`, `Task_PokemonEncounter`, `subscript_0000_StartEncounter.s` |
| `WILD_DOUBLE_BATTLES_SOLO` | 0 | Wild double battles also when only one party Pokémon can battle; the second place on the player's side starts empty, as after a faint with nothing to send in | `battle_main.c` (doubles setup), `BattleControllerPlayer_GetBattleMon`, `BtlCmd_PokemonSlideIn`, `BtlCmd_HealthbarSlideInDelay`, `BattleControllerOpponent_GetFirstSendOutMessage` |
| `FRIENDSHIP_EFFECTS` | 0 | Sword and Shield's friendship bonuses for the player's Pokémon (Serebii's datamined table): 180+ survive a knock-out hit with 1 HP 10%; 220+ 15%, cure its status at the end of the turn 20%, Exp ×1.2; 255 20%, attacks on it 10 less accurate, critical hits twice as likely. Not in link, Safari, Frontier or Pal Park battles | `BattleSystem_GetFriendshipForEffects` (`src/battle/battle_util.c`), `BattleSystem_CheckMoveHit`, `TryCriticalHit`, `BattleContext_TryEndOfTurnAbility`, `Task_GetExp`; subscripts 21 and 190; `msg_0197` rows 1276-1277 |
| `TYPE_EFFECTIVENESS_GEN` | 4 | 6 or more: Steel no longer resists Ghost and Dark (Gen 6's change without the Fairy type); the AI uses the same chart | `sTypeEffectiveness` (`src/battle/battle_util.c`) |
| `FAIRY_TYPE` | 0 | The Fairy type in the "???" slot (type 9), as hg-engine does: Gen 6 matchups, name, type icons (hg-engine's graphics), Pokédex icon, move button colours, a Fairy button in the Pokédex type search; Charm, Sweet Kiss and Moonlight become Fairy, Curse Ghost, and the Gen 6 Fairy Pokémon get the type | `sTypeEffectiveness`, `FAIRY_RETYPE` in `personal.json`/`waza_tbl.json`, `files/fairy_type/` (`a/0/0/8` members 74 and 236, `a/0/6/8` member 123), `include/overlay_06.h`, `pokedex_text_util.c`, msg_0735 |

## Options ported from the G4Patcher patches

The DSPRE/G4Patcher patches (CatchExp, ExpShare, HMHelpers, InfiniteTMs, MoveReminder, RepelPrompt, ShinyChance,
SlotMachines, FastTextDefault) as settings. Their text and script changes are in the source: text through
`files/expansion_overrides.json` (rows replaced or added only when the setting is on), scripts behind `#if`.

| Setting | Retail | What it changes | Where |
|---|---|---|---|
| `INFINITE_TMS` | 0 | TMs aren't used up, the Bag shows no quantity, marts sell each TM once. `INFINITE_TMS_HMS_AS_TMS` turns HMs into TM93–100 (forgettable), `INFINITE_TMS_CAN_BE_HELD` | `include/item.h`, `bag_app.c`, `shop_menu.c`, `src/item.c` |
| `REPEL_PROMPT` | 0 | "Use another Repel?" when one wears off (BW2) | std script 2022 in `scr_seq_0003.s`, `PlayerStepEvent_RepelCounterDecrement` |
| `EXP_SHARE_KEY_ITEM` | 0 | The Exp. Share is a key item that switches team-wide Exp. on and off (X/Y) | `battle_command.c`, std script 2072, `field_use_item.c`, item data |
| `CATCH_EXPERIENCE` | 0 | Catching gives Exp. as if the Pokémon had fainted, shared by the Exp. Share as usual | `CatchExp_Start`, `battle_command.c` |
| `SHINY_CHANCE_ODDS` | 8192 | 1 in N chance of a shiny for wild, roaming, gift Pokémon and eggs, with the PID still made by the game's own RNG | `src/field/encounter_check.c`, `src/pokemon.c` |
| `HM_HELPERS` | 0 | A wild helper does field moves with only the badge; Fly through the Pidgeot Call (item 431), from the Bag or registered to Y | `src/party.c`, `src/script_pokemon_util.c`, `scr_seq_0146.s`, `scr_seq_0875_T24.s` |
| `MOVE_REMINDER_MENU` | 0 | "Remember" in the party menu opens the move relearner; `MOVE_REMINDER_NICKNAME` adds "Nickname" | `src/party_menu.c`, `src/start_menu.c` |
| `SLOT_MACHINES` | 0 | The Japanese Game Corner slot machines next to Voltorb Flip: 1 the odd-numbered machines, 2 all; `CasinoGame n, 2/3` in a script also picks one | `asm/slot_machine.s` (overlay OVY_77), `ScrCmd_CasinoGame`, `files/slot_machine/` |

Changes from the patches:
- CatchExp with the Exp. Share: the patch could print "gained 0 Exp." for a small share. Here catch Exp. is split
  exactly as for a fainted Pokémon (half to the team with the key item on, at least 1 each).
- HMHelpers, played in game: the Pidgeot Call registers to Y; Y opens the Fly map from the field, picking New Bark
  Town flies there, and Close goes back to the field.
- HMHelpers: "A wild <helper> helped out by using <move>!" is a new row in bank 211 shown only when the helper does
  the move; your own Pokémon still say "<name> used <move>!". Chuck's wife also says "take this" instead of "take this
  HM" when she gives the Pidgeot Call.
- MoveReminder: no "Forget a move" entry: with `INFINITE_TMS` HMs can be forgotten like any move, so the relearner
  replacing a move covers it.
- SlotMachines: the patch's overlay code is `asm/slot_machine.s`, converted from armips to mwasmarm syntax (every
  code label is at its original Japanese offset). It is linked into OVY_77, which retail leaves empty, only when the
  setting is on (`EXPANSION_LSF_OBJECTS` in `common.mk`). The English `a/1/2/7` has its five tile sets blanked; the
  Japanese one (`files/slot_machine/gfx_jp.dat`) differs only in those, and is used with the setting on.
  Played in game (a test script on the Route 29 sign): the machine opens with its graphics, takes 3 Coins for a
  spin, and quitting returns to the field. Bank 436 row 4 is "INSERT": the patch's "INSERT COINS" didn't fit the
  bottom bar.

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
| `EXPERIENCE_FORMULA_GEN` | Done: 4, 5, 6 and 7 (`EXPERIENCE_FORMULA_GEN`) |
| `FRIENDSHIP_EVOLUTION_THRESHOLD`, `UPDATE_VITAMIN_EV_CAPS`, `UPDATE_OVERWORLD_POISON`, `REUSABLE_TMS`, `DELETABLE_HMS`, `DISABLE_ITEMS_IN_TRAINER_BATTLE`, `SHINY_ODDS`, `DISABLE_CRITICAL_HP_WARNING`, `SKIP_TUTORIAL_INFO` | Done (see the table above) |
| `IMPLEMENT_LEVEL_CAP`, `LEVEL_CAP_VARIABLE`, `UNCAP_CANDIES_FROM_LEVEL_CAP` | Done (`LEVEL_CAP_VAR`, `LEVEL_CAP_LIMITS_RARE_CANDY`) |
| `ALLOW_LEVEL_CAP_EVOLVE` | Done (`RARE_CANDY_EVOLVES_AT_CAP`) |
| `MART_EXPANSION`, `POKEATHLON_SHOP_EXPANSION`, `EXPAND_TRAINER_PRIZE_MONEY`, `EXPAND_TRAINER_GENDER_TABLE`, `EXPAND_MUSIC_TABLES`, `EXPAND_ROAMERS`, `BUILD_DUMPED_EVENTDATA`, `BUILD_DUMPED_SCR_SEQ` | Source |
| `STATIC_HP_BAR`, `RESTORE_ITEMS_AT_BATTLE_END`, `DISABLE_END_OF_TURN_WEATHER_MESSAGE`, `ENTIRE_PARTY_AFFECTS_ROCK_SMASH` | Done (`STATIC_HP_BAR`, `RESTORE_HELD_ITEMS_AFTER_BATTLE`, `NO_WEATHER_TURN_MESSAGE`, `ROCK_SMASH_WHOLE_PARTY`) |
| `IMPLEMENT_REUSABLE_REPELS` | Done (`REPEL_PROMPT`, from the RepelPrompt patch) |
| `PLAY_MON_VICTORY_POSE` | Done (`VICTORY_POSE`) |
| Ball generations (`NEST_`, `NET_`, `REPEAT_`, `TIMER_`, `DUSK_`, `QUICK_BALL_GENERATION`), `NATURAL_GIFT_POWER_GEN` | Done (`MODERN_BALL_MULTIPLIERS`, `NATURAL_GIFT_POWER_GEN6`) |
| `MOON_BALL_GENERATION`, `FRIEND_BALL_GENERATION` | Done (part of `MODERN_BALL_MULTIPLIERS`; `FRIEND_BALL_FRIENDSHIP`) |
| `IMPLEMENT_CRITICAL_CAPTURE`, `IMPLEMENT_CAPTURE_EXPERIENCE` | Done (`CRITICAL_CAPTURE`, `CATCH_EXPERIENCE`) |
| `IMPLEMENT_NEW_EV_IV_VIEWER` | Done (`EV_IV_SUMMARY`) |
| `IMPLEMENT_TRANSPARENT_TEXTBOXES` | Done differently (`TRANSPARENT_TEXTBOX`): blending only, no replaced graphics, blend state saved and restored |
| `IMPLEMENT_WILD_DOUBLE_BATTLES` | Done (`WILD_DOUBLE_BATTLES`). Also fixed here: the ball's catch rate uses the Pokémon left (not the last move target), the Friend Ball sets the friendship of the one caught, the intro says "Go! {0} and {1}!", and two shiny wild Pokémon sparkling at once no longer free the shared animation data twice (a crash) |
| `FRIENDSHIP_EFFECTS` | Done (`FRIENDSHIP_EFFECTS`), with the whole Gen 8 set: hg-engine's has only the accuracy drop at 255 |
| `AI_CAN_GRAB_ITEMS` | To do, medium |
| `TYPE_EFFECTIVENESS_GEN` | Done for what exists here (`TYPE_EFFECTIVENESS_GEN` 6+: Steel's Ghost and Dark resistances); the Fairy matchups wait for the type |
| `FAIRY_TYPE_IMPLEMENTED` | Done (`FAIRY_TYPE`), in the "???" slot like hg-engine. Not done: a Pixie Plate and Arceus's Fairy form, Roseli Berry for Natural Gift, Fairy in the Battle Hall |
| `HIDDEN_ABILITIES` | Step 2, then "New ideas" |
| `EXPAND_PC_BOXES`, `ITEM_POCKET_EXPANSION`, `MEGA_EVOLUTIONS`, `PRIMAL_REVERSION` | Larger formats (save changes) |
| `PROTEAN_`, `BATTLE_BOND_`, `SNOW_WARNING_`, `UNSEEN_FIST_GENERATION`, `CORROSIVE_GAS_IMPLIED_BEHAVIOUR`, `VANILLA_PARADOX_BOOSTER_ENERGY_BEHAVIOUR`, `VANILLA_MYTHICALS`, `PREVENT_SELECTING_BERRY_PREREQUISITE_MOVES_GENERATION`, `BLOCK_LEARNING_UNIMPLEMENTED_MOVES`, `CHAMPIONS_*`, `IMPLEMENT_SEASONS`, `IMPLEMENT_DYNAMIC_WILD_SPECIES_FORMS`, `IMPLEMENT_DEXIT_FORMS_MECHANICS`, `THUNDER_STORM_WEATHER_ELECTRIC_TERRAIN`, `FOG_WEATHER_MISTY_TERRAIN`, flags for Mega/Z/Dynamax/Tera | Only matter once later moves, abilities, species or terrains exist |
| `APPLY_ANTIPIRACY`, `IMPLEMENT_BDHCAM_ROUTINE`, `UPDATE_MACHINE_MOVE_LABELS`, `CRY_PSEUDOBANK_START`, `ALLOW_SAVE_CHANGES` | Part of how hg-engine patches the ROM, or of its expanded TMs and cries |

### Still to port

- **Text, display and convenience options:** 60 fps in battle, always having the National Dex.
- **Battle mechanics updates:**
  - Fury Cutter: hg-engine stops the boost after 3 uses (2 doublings), which goes with its Gen 6 base power of 40.
    Retail stops after 5 uses, 4 doublings from 10, so both top out at 160. Only change this together with the move's power in
    `waza_tbl.json`.
  - All of hg-engine's new move and ability effects, which are large.
- **Larger formats:** Fairy type, hidden abilities, Mega Evolution, 30 PC boxes. These change the save; see the
  steps above.

### Bugs looked at in the retail code

- `MODERN_BALL_MULTIPLIERS`' Nest Ball used (41 − level)/10 only below level 30, so a level 30 Pokémon got ×1.0
  instead of ×1.1. It now applies up to level 30.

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

## New ideas

Not in hg-engine's list above, or done differently. Each one would be a setting in `include/expansion_config.h` that
defaults to retail, like the rest. The first one helps test everything else.

### Testing aid

- **Quick-start test save (`DEBUG_QUICK_START`).** On New Game, skip the intro and the naming screens, then set a
  name, the Pokédex, badges and a prepared party, and start in a chosen map. The hook would be the new-game task,
  `CallFieldTask_NewGame` in `src/field_warp_tasks.c`. The new-game script now covers the basic case, but a
  prepared party with badges and HMs would reach tests the Route 29 save can't (trainers, TMs, evolution).
  It must never be on in a released hack, so it can live in its own section of the settings file.

### Small rule settings (a constant or a few lines each)

| Idea | Retail | Later games | Where |
|---|---|---|---|
| `EVERSTONE_ALWAYS_PASSES_NATURE` | about 50% | always | `Daycare_EverstoneCheck`, `src/get_egg.c` |
| `DESTINY_KNOT_IVS` | 3 inherited IVs, item does nothing in breeding | 5 with a Destiny Knot | `InheritIVs`, `src/get_egg.c` |
| `CRITICAL_HIT_MULTIPLIER` | 2× | 1.5× (Gen 6) | `TryCriticalHit` (`src/battle/battle_util.c`) and the `criticalMultiplier` uses in `battle_command.c` |
| `PARALYSIS_SPEED_DIVISOR` | 4 | 2 (Gen 7) | the `speed /= 4` lines in `battle_util.c` (turn order, around line 1059) |
| `GEN6_STEEL_TYPE` | Steel resists Ghost and Dark | it doesn't | `sTypeEffectiveness`, `src/battle/battle_util.c` |
| `ABILITY_WEATHER_TURNS` | 0, endless | 5 (Gen 6) | where Drizzle, Drought, Sand Stream and Snow Warning set the weather |
| `SLEEP_TURNS_GEN5` | asleep 1–4 turns | 1–3 (Gen 5) | where sleep is applied in `battle_command.c` |
| `EGG_STEP_DIVISOR` | 1 | 2 or more, for faster hatching | the egg cycle countdown around `src/get_egg.c:823` |

Check each one against the disassembly before trusting the line numbers here; they're starting points.

### Larger ideas

- **Hidden abilities**, using the free bits in block B (see step 2). A third ability per species would go in the
  species data. Hidden Grottoes don't exist in HGSS, so they'd be given by scripts (static encounters, events).
- **Type effectiveness in the battle move menu** (as in later games), from `sTypeEffectiveness` and the target's
  types. Abilities such as Levitate would need handling of their own.
- **Nature mints and IV training (Bottle Caps)**: items that set the stat nature, or one IV to 31. They need new item
  IDs, which `item_data.csv` and the bag pockets can take.
- **A CI job that builds with every setting on**, once a runner with the compiler is available. It would catch a
  setting that breaks compiling under another setting's change, which the retail compare can't.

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
