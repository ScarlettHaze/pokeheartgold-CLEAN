# Expansion settings

Optional changes to the game that lift its limits and add features from hg-engine
(https://github.com/BluRosie/hg-engine) and the DSPRE/G4Patcher patches, ported from the `pokeheartgold-c` project.
They are plain source changes behind switches in `include/expansion_config.h`. Every switch defaults to its retail
value, so the default build is still the retail game.

## What's included

| Setting | Retail | What it changes | Where |
|---|---|---|---|
| `REUSABLE_TMS` | 0 | TMs aren't used up | `TMHM_IsUsedUpWhenTaught`, `include/item.h` |
| `DELETABLE_HMS` | 0 | HM moves can be forgotten for new moves | `MoveIsUnforgettableHM`, `include/item.h` |
| `FAST_TEXT_CHARS_PER_FRAME` | 0 | Always fastest text, several characters per frame | `RunTextPrinter`, `src/text.c`; `Options_GetTextFrameDelay` |
| `NEW_GAME_TEXT_SPEED` | 1 | Text speed a new game starts with (0 slow, 1 mid, 2 fast) | `Options_Init`, `src/options.c` |
| `SHINY_ODDS` | 8 | Shiny chance out of 65536 (later games: 16); 8 or more | `src/pokemon.c` |
| `LOW_HP_WARNING_SOUND` | 1 | 0 stops the low-HP beeping in battle | `Task_UpdateCriticalHpMusic`, `src/battle/battle_main.c` |
| `SKIP_INTRO_INFO_MENU` | 0 | A new game skips the control/adventure info menu before Oak | `OakSpeech_DoMainTask`, `src/oaks_speech.c` |
| `STATIC_HP_BAR` | 0 | HP bars move one pixel per frame whatever the maximum HP | `src/battle/battle_hp_bar.c` |
| `NO_WEATHER_TURN_MESSAGE` | 0 | No end-of-turn weather message | `subscript_0104_WeatherContinue.s` |
| `CRITICAL_CAPTURE` | 0 | Critical captures, with one shake | `CriticalCapture_Roll`, `src/battle/battle_command.c` |
| `INFINITE_TMS` | 0 | TMs aren't used up, the Bag shows no quantity, marts sell each TM once. `INFINITE_TMS_HMS_AS_TMS` turns HMs into TM93–100 (forgettable), `INFINITE_TMS_CAN_BE_HELD` | `include/item.h`, `bag_app.c`, `shop_menu.c`, `src/item.c` |
| `REPEL_PROMPT` | 0 | "Use another Repel?" when one wears off (BW2) | std script 2022 in `scr_seq_0003.s` |
| `EXP_SHARE_KEY_ITEM` | 0 | The Exp. Share is a key item that switches team-wide Exp. on and off (X/Y) | `battle_command.c`, std script 2072, `field_use_item.c` |
| `CATCH_EXPERIENCE` | 0 | Catching gives Exp. as if the Pokémon had fainted | `CatchExp_Start`, `battle_command.c` |
| `SHINY_CHANCE_ODDS` | 8192 | 1 in N shiny chance for wild, roaming and gift Pokémon and Eggs, with the PID still made by the game's own RNG. Use this or `SHINY_ODDS`, not both | `src/field/encounter_check.c`, `src/pokemon.c` |
| `HM_HELPERS` | 0 | A wild helper does field moves with only the badge; Fly through the Pidgeot Call, from the Bag or registered to Y | `src/party.c`, `src/script_pokemon_util.c` |
| `MOVE_REMINDER_MENU` | 0 | "Remember" in the party menu opens the move relearner; `MOVE_REMINDER_NICKNAME` adds "Nickname" | `src/party_menu.c`, `src/start_menu.c` |
| `SLOT_MACHINES` | 0 | The Japanese Game Corner slot machines next to Voltorb Flip: 1 the odd-numbered machines, 2 all | `asm/slot_machine.s` (overlay OVY_77), `files/slot_machine/` |
| `EXPANDED_SPECIES` | 0 | 156 species after Arceus: Gen 5, Victini to Genesect | see below |
| `OAK_INTRO_VICTINI` | 0 | Professor Oak's intro shows Victini (sprite and cry) instead of Marill; needs `EXPANDED_SPECIES` | `src/oaks_speech.c`, `files/demo/intro/intro.mk`, `files/species_expansion/oak_intro/` (`tools/scripts/make_oak_intro_sprite.py`) |
| `GEN5_BATTLE_ITEMS` | 0 | Black 2/White 2's 28 held battle items (IDs 537–564), sold on Goldenrod Dept. Store 3F | see below |

`REUSABLE_TMS` and `INFINITE_TMS` overlap: turn on only one. The same goes for `SHINY_ODDS` and `SHINY_CHANCE_ODDS`.
Text the patches change is in `files/expansion_overrides.json`: those rows are replaced or added only when their
setting is on.

The move data, learnsets, egg moves, Pokéathlon stats, Johto Pokédex numbers and sprite heights are also built from
JSON now (`files/poketool/waza/waza_tbl.json`, `files/poketool/personal/wotbl.json` and so on), so they can be edited
directly; see `docs/ADDING_CONTENT.md`.

## Rules

1. **The default build must stay byte-identical to retail.** With every setting at its retail value:
   - HeartGold sha1 `4fcded0e2713dc03929845de631d0932ea2b5a37`
   - SoulSilver sha1 `f8dc38ea20c17541a43b58c5e6d18c1732c7e582`
2. **A changed setting means no compare.** `config.mk` runs the preprocessor on `include/expansion_config.h` and reads
   `EXPANSION_CHANGES_GAME`. When it's 1, the build skips the comparison and goes to `build/<rom>.expanded`, so the
   retail objects are kept.
3. **A new setting needs its own check** at the bottom of `include/expansion_config.h`. The CodeWarrior assembler's
   preprocessor fails on very long joined `#if` lines, so each setting gets one short `#if`.
4. Data archives a setting changes must list `include/expansion_config.h` in their make rule, so they rebuild.

## Building

See INSTALL.md for the compiler and Nitro SDK. Then:

```sh
make compare            # retail check, all switches at retail values
make                    # with switches on (no compare)
```

After a build with `EXPANDED_SPECIES` (or any setting that changes data in `files/`), the generated files it left in
`files/` must go before a retail build: some archives are packed from every file in a folder. Run
`touch /tmp/before-switch` before the changed build, and afterwards
`find files -type f -newer /tmp/before-switch | git check-ignore --stdin | xargs rm -f`.

## More species (`EXPANDED_SPECIES`)

156 species after Arceus (`files/species_expansion/selection.txt`): Gen 5, Victini to Genesect, #494–649. Each one's
species ID is its National Dex number. Their data comes from hg-engine (`tools/scripts/import_species.py` writes
`files/species_expansion/species.json`), with stand-ins for the moves, abilities, items and evolution methods this
game doesn't have (`standins.json`; each record's "notes" lists the ones it uses). To change the list, edit
`selection.txt` and run `import_species.py`, `import_species_graphics.py`, `gen_species_constants.py` and
`gen_easy_chat_species.py` in that order.

How it fits in:
- IDs: the eggs move to 650–651 and the form IDs to 652–663 (`include/constants/species_expanded.h`, written by
  `tools/scripts/gen_species_constants.py`). Tables that keep the retail layout (icon palettes, sprite animations,
  Pokéathlon stats) are looked up separately for the new species.
- Data files: with the setting on, each per-species file is built from a copy with the new species added
  (`tools/scripts/expand_species_data.py`, rules in `files/species_expansion/species_expansion.mk`): base stats,
  learnsets (cut to 20 moves), evolutions, egg and tutor moves, sprite heights, Johto Dex, Pokéathlon stats,
  Pokédex data and search lists, the text banks and the sprite animations.
- Graphics: battle sprites in `files/species_expansion/pokegra/`, icons in `icons/`, footprints in `footprints/`.
  The front sprites and palettes are Black 2/White 2's (`tools/scripts/import_bw_sprites.py`, run on that game's
  `pokegra_wb.narc` after `import_species_graphics.py`): their parts are put together in the pose that game shows
  first (frame 1) and in the pose of its animation most different from that one that fits around it in 80x80
  (frame 2), since this game draws one 80x80 picture in two frames; every species keeps hg-engine's back sprite (Black 2/White 2's are shown at twice their size), recoloured
  to those palettes. The 14 species whose pose is bigger than 80x80 (Swoobat, Conkeldurr, Scolipede, Sigilyph,
  Cofagrigus, Archeops, Garbodor, Reuniclus, Haxorus, Druddigon, Braviary, Reshiram, Zekrom, Kyurem) keep
  hg-engine's sprites, recoloured to the Black 2/White 2 palettes and background colour
  (`tools/scripts/recolor_bw_sprites.py`); the few colours with no close match keep hg-engine's. Footprints are
  Black/White's, from `tools/scripts/import_bw_footprints.py`; they follow Arceus's in
  `files/poketool/pokefoot/pokefoot.narc`.
- Forms: Black 2/White 2's 19 (`files/species_expansion/forms.txt`): Blue-Striped Basculin, Zen Mode Darmanitan,
  Deerling's and Sawsbuck's seasons, the Therian forms of Tornadus, Thundurus and Landorus, White and Black Kyurem,
  Resolute Keldeo, Pirouette Meloetta and Genesect's four Drives. They work like the retail forms (Deoxys, Rotom):
  the form is the Pokémon's form number (`MON_DATA_FORM`, which `SanitizeMonForm` resets to 0 for a form the
  species doesn't have), and each form has its own data entry after the retail forms, IDs 664–682 (`ResolveMonForm`,
  `src/data/species_forms.h`, `CASE_SPECIES_WITH_NEW_FORMS`): stats, types, abilities, moves and evolutions. Their
  battle sprites follow the retail ones in the `otherpoke` archive (`tools/scripts/otherpoke_forms.py`), sprite
  heights in `height_o`, and icons follow the new species' icons. Evolving keeps the form number (a Summer Deerling
  becomes a Summer Sawsbuck). Their data and sprites come from hg-engine, with the species.
  In battle (`Battler_ChangeForm`, `src/battle/battle_util.c`), Darmanitan with the new ability Zen Mode (124, its
  second ability, as the game has no hidden abilities) takes its Zen Mode form at half HP or less, and Meloetta
  switches forms after a Relic Song that hits. Relic Song is a new move in the placeholder record 468: Normal,
  special, 75 power, both foes, 10% sleep, sound-based; its animation is Hyper Voice's (`a/0/1/0` is built from
  `species_expansion/a010_retail.dat`), and Meloetta learns it at 50. These forms last while the Pokémon stays in;
  the party Pokémon keeps its form, and a level-up in battle keeps the form's stats. The Pokédex records each form
  seen, in battle or caught, and shows them like Burmy's or Rotom's.
  Six items change forms, in the first unused item IDs (113–118, `include/constants/items.h`; data rows and text
  through `files/expansion_overrides.json`, icons from hg-engine): Genesect takes the form of the Douse, Shock, Burn
  or Chill Drive it holds; the Reveal Glass switches Tornadus, Thundurus and Landorus between Incarnate and Therian
  Forme, and the DNA Splicers fuse Kyurem with the first Reshiram or Zekrom in the party (kept in a new save field
  until they are separated), both from the Bag or registered to Y, through the Gracidea's party menu scene. Deerling
  and Sawsbuck take the season of the month as UK seasons go (spring March–May, summer June–August, autumn
  September–November, winter December–February; Black and White change it every month instead): those in the party
  as minutes pass in the field (`Party_UpdateSeasonForms`), those in the PC when it opens.
- Following Pokémon: hg-engine's overworld frames and palettes are in `files/species_expansion/overworlds/`;
  `tools/scripts/make_follower_model.py` makes each model from the retail Bulbasaur (32×32) or Lugia (64×64) model.
  Their sprites follow the last retail sprite (1050 on, `asm/include/species_follow_sprites.inc`, included at the
  end of `gObjectEventGraphicsInfos` in `asm/overlay_01_sprite_data.s`).
- Cries: the Black/White cries, copied unchanged from that game's sound archive by `tools/scripts/import_bw_cries.py`
  (`files/species_expansion/cries/<id>.swar`) and packed by `tools/scripts/sdat_add_cries.py`, which also takes a
  WAV (`<id>.wav`, like hg-engine's) for a species with no `.swar`. Their sample rates vary, so a reversed cry of a
  new species plays at its own rate (`Sound_PlayReversedWaveArc`).
  The sound heap is 64 KB larger (`SND_HEAP_SIZE`).
- Pokédex entries: Black 2's English text with its own line breaks, from a poke-corpus checkout
  (`tools/scripts/import_b2w2_dex_entries.py corpus/Black2White2/en_common.txt`, run after `import_species.py`).
  `expand_species_data.py` wraps an entry again if a line is wider than the entry window (222 pixels in font 0) and
  stops if it needs more than 3 lines.
- Easy Chat: the new species' names are words after the retail ones (`gen_easy_chat_species.py`).
- Save: the save format changes (the egg and form IDs move), so a save from another build doesn't load. The Battle
  Frontier records and the Pokéathlon medals cover only the retail species.
- The ROM is 2 Gbit (`ROM_SIZE` in the Makefile).

Not done yet: the new species can't be found in the game (no wild encounters, trainers or gifts), the Pokédex has no
area data for them, and the Pokéwalker can't pick them.

## Gen 5 held items (`GEN5_BATTLE_ITEMS`)

Black 2/White 2's held items for battle, with the item IDs they have there (537–564), after the last retail item.
Their names, descriptions and battle messages are Black 2's English text (`files/expansion_overrides.json`), their
icons come from hg-engine (`files/species_expansion/item_icons/`), and their item data rows follow the retail ones
(and `EXPANDED_SPECIES`'s six, when that's on too). Goldenrod Dept. Store 3F sells them all (`src/scrcmd_mart.c`).

| Item | Effect | Where |
|---|---|---|
| Eviolite | Def and Sp. Def ×1.5 if the holder's species can evolve | `CalcMoveDamage` |
| Float Stone | Halves the holder's weight for Low Kick and Grass Knot | `BtlCmd_CalcWeightBasedPower` |
| Rocky Helmet | An attacker that makes contact loses 1/6 of its max HP; the helmet stays | `CheckItemEffectOnHit`, subscript 297 |
| Air Balloon | Ground moves, Spikes, Toxic Spikes and Arena Trap don't affect the holder until it's hit, which pops the balloon | type effectiveness, subscripts 99 and 298 |
| Red Card | An attacker that hits the holder is dragged out as by Roar (in a wild battle, the battle ends) | subscript 300 |
| Ring Target | No type makes the holder immune | `BattleSystem_IsTypeMatchupActive` |
| Binding Band | Bind, Wrap and the like do 1/8 of the target's HP a turn instead of 1/16 | `UMC_STATE_BINDING` |
| Absorb Bulb, Cell Battery | Sp. Atk or Attack +1 when hit by a Water or Electric move; used up | `CheckItemEffectOnHit` |
| Eject Button | The holder switches out when hit, for a party member its trainer picks; used up | subscript 301 |
| Gems (17) | The first hit of a move of the Gem's type ×1.5; used up after the move, with a message | `DamageCalcDefault`, `CheckGemUsed`, subscript 299 |
| Prism Scale | Feebas evolves into Milotic when traded holding it | `GetMonEvolution` |

Differences from Black 2/White 2: the Gem's message comes after the move's damage rather than before, and the Air
Balloon has no message when its holder comes into battle. Items above 536 can't go to a build without the setting,
and the Wi-Fi Club still turns away held items above the Enigma Stone.

## Testing a changed ROM headless

DeSmuME's Python binding runs the ROM without a screen:

```sh
python3 -m venv venv && venv/bin/pip install py-desmume
SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy venv/bin/python tools/scripts/boot_test.py \
    build/heartgold.us/pokeheartgold.us.nds out.png 900
```

`tools/scripts/emu_play.py` presses buttons, touches the lower screen, takes screenshots and saves emulator states.
`tools/scripts/emu_set_party.py` changes the species of party Pokémon in a savestate, so new species can be looked
at without finding them in the game.
