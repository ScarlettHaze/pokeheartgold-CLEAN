# Porting Black 2/White 2's battle engine to HeartGold: dependency map

Goal: battles in this HeartGold build run on Black 2 and White 2's battle engine, with both its rules (Gen V
mechanics) and its look (animated sprites, 3D stage and camera, move effects, touch menus).

This document maps what that engine needs from the rest of BW2, what HeartGold already has for each piece, and the
order to do it in. It's the first step: no game code has changed yet.

- **Source:** [pokebw2](https://github.com/fuddlesworth/pokebw2) at `0d9be105b563c48dbff260a1e8d2e127f91ae35b`
  (2026-11-30), Black 2 USA.
- **Method:** dsd's linker configs (`config/b2_us/arm9/**/{delinks,symbols,relocs}.txt`). Every relocation from
  the battle's code to anywhere else is one dependency. This is the real binary call graph, not a guess from
  `#include`s.
- **Reproduce:** `tools/bw2_port/depmap.py <pokebw2 checkout> depmap.json`, then
  `tools/bw2_port/render_depmap.py depmap.json docs/bw2_battle_port/appendix_dependencies.md <commit>`.
- **Full detail:** [appendix_dependencies.md](appendix_dependencies.md) lists every file and every function used.

## Summary

| | |
| --- | --- |
| BW2 battle engine | 69 C files in 12 overlays. **All 69 are decompiled and byte-matching.** |
| Its size | ~420 KiB of code, ~45 KiB of data and BSS. |
| What it calls outside itself | 727 distinct functions in 115 files, from 5,287 call sites. |
| ARM9 main files it can reach, transitively | 445 files, ~480 KiB of code. Most is NitroSDK, NitroSystem and the C library, which HeartGold already has. |
| BW2 data archives it loads directly | 20, plus the Pokémon, move, item, trainer, sprite and sound data it reads through PML. |
| Entry point on HeartGold's side | One: `gOverlayTemplate_Battle` (`src/launch_application.c`) with a `BattleSetup`. 9 call sites, 11 files build a `BattleSetup`. |

**Verdict.** The port can be done at source level, and it splits cleanly:

- The **rules** (server, handlers, AI, records: ~200 KiB of code) need very little from the rest of BW2. That's
  about 25 files: mostly PML (Pokémon, moves, items, trainers), plus heap, random numbers, the script VM, strings
  and sound calls.
- The **look** (view, move effects, touch menus: ~190 KiB) needs nearly all the rest: Game Freak's library (GFL)
  for graphics, 3D, particles, text and tasks, BW2's UI kit, and MCSS for the animated Pokémon sprites.

So the plan below does the rules first, then the look on top. The two can't be fully separated, though: the server
talks to the screen only through the client (`battle/client/`), and the client is written against BW2's view.

## The BW2 battle engine

Overlays a battle loads (Black 2 USA numbering):

| Overlay | Load address | Size | What |
| --- | --- | ---: | --- |
| ov167 | `0x021998c0` | 272 KiB | Main loop, server, flow, damage calculation, events, move and ability handlers, client, view core, upper screen |
| ov168 | `0x021dda60` | 90 KiB | View: input, camera, stage, field, gauges, cell actors, move-effect VM |
| ov169 | `0x06898020` | 26 KiB | Field, side and position handlers, lower screen, tables, records. **Loaded into VRAM (LCDC)** |
| ov170 | `0x0217f600` | 10 KiB | Trainer AI |
| ov166 | `0x0219ce80` | 2 KiB | Return to the field: nickname, Pokédex registration, evolution |
| ov285–ov289, ov213, ov171 | `0x021f4440`… | up to 29 KiB each | Touch-screen bag, party list, move and target choice, multi-battle list |

Everything a battle needs at once spans from `0x021998c0` to about `0x021fb880`, roughly 390 KiB in one
contiguous block. On top of that come ov170 (low memory) and ov169 (in VRAM).

Not ported: ov012's Battle Subway and facility tools (HeartGold has its own Frontier), and ov172/ov330 (Entree
Forest).

### The parts, by what they do for each goal

| Goal | BW2 files | Code |
| --- | --- | ---: |
| Rules | `battle/server/*`, `battle/handler/*`, `battle/ai/*`, `battle/record/*`, `battle_pokemon_param.c`, `battle_event.c`, `battle_field.c`, `battle_condition.c`, `battle_action.c`, `battle_tables.c` | ~204 KiB |
| Bridge | `battle/client/*` (client, adapter, link), `battle_main.c` | ~37 KiB, plus the main loop |
| Look | `battle/view/*`, `move_effect/*`, `battle/select/*`, `battle_string.c` | ~188 KiB |

## How HeartGold enters a battle today

Every battle goes through `gOverlayTemplate_Battle` → `Battle_Init`/`Battle_Main`/`Battle_Exit` in OVY_12 with a
`BattleSetup *` (`include/battle/battle_setup.h`):

- the field (`src/launch_application.c`, called from `encounter.c`);
- the Frontier: Hall, Factory, Arcade, Castle, Tower and the extra script commands (`src/frontier/*`);
- the VS Recorder (`src/vs_recorder_app.c`).

BW2's battle starts the same way: `BATTLE_PROC_FUNCTIONS` (`include/battle/battle_proc.h`) with a BW2
`BattleSetup` (`include/system/battle/battle_setup.h`). Both structs carry the same things: parties, trainers,
player profiles, bag, Pokédex, options, field environment, results and a random seed.

**Plan for the entry point.** Add one adapter, `BattleSetup` (HeartGold) → `BattleSetup` (BW2), with results copied
back, behind a new `gOverlayTemplate_BattleGen5`. Switch callers over one at a time: wild battles, then trainers,
then doubles, Safari Zone and Bug Contest, then the Frontier, and finally the recorder and links. Until a caller is
switched, it keeps using HeartGold's engine.

After a battle, BW2 runs ov166 (`battle_event_battle_return.c`): nicknaming (name input, ov280), Pokédex
registration (ov297) and evolution (ov284). HeartGold has its own naming screen and evolution, and its Pokédex
entry after a catch. The adapter calls HeartGold's versions instead of porting BW2's.

## What the battle engine needs, layer by layer

How to read the *Plan* column:

- **Have:** HeartGold already links the same library. At most, version differences need checking.
- **Bring:** port BW2's file as it is. It's self-contained, or HeartGold has nothing like it.
- **Shim:** write BW2's API (same function names) on top of HeartGold's own system, so the battle code stays as
  BW2 wrote it.
- **Stub:** a BW2-only feature. The functions return "none" or do nothing.

The counts are distinct functions the battle calls directly; the appendix has the full lists.

### SDK and C library

| BW2 | Used | HeartGold | Plan |
| --- | --- | --- | --- |
| NitroSDK (`fx`, `mi`, `gx`, `os`): vectors, matrices, fixed point, memory, master brightness, blending, LCDC banks | 35 fns, 16 files | `lib/NitroSDK` | Have. BW2 is built on TwlSDK, so check the few TWL-only calls (`OS_GetConsoleType`). |
| NitroSystem (`g3d` util, `snd` player, `gfd` VRAM transfer) | 6 fns | `lib/NitroSystem` | Have. Versions differ, so check `NNS_G3dWorldPosToScrPos` and the sound track calls. |
| MSL soft float (`_dadd`, `_dmul`…) | 20 fns, 424 calls | `lib/MSL_C` | Have. |

### Game Freak's library (GFL), BW2's own engine layer

HeartGold has older equivalents of all of it, under other names.

| BW2 | Used | HeartGold | Plan |
| --- | --- | --- | --- |
| `gfl/heap` | 4 fns, 288 calls | `heap.c` (`Heap_Alloc`, `Heap_Free`, `Heap_Create`) | Shim. Give the battle its own heap IDs. |
| `gfl/task`: TCBs, extended TCBs, procs, overlays | 21 fns | `sys_task.c`, `overlay_manager.c`, `HandleLoadOverlay` | Shim. Bring `task_tcb_list.c` if HeartGold has no equivalent of the extended TCBs. |
| `gfl/archive` | 21 fns | `filesystem.c` (NARC), `gf_gfx_loader.c` | Shim. The archive IDs point at BW2's data (see [Data](#data)). |
| `gfl/text`: `StringBuf`, message data | 14 fns, 368 calls | `pm_string.h` (`String_New`…), `msgdata.c` | Shim for `StringBuf`. Message data: see the text row below. |
| `gfl/input`: keys, touch | 8 fns | `system.c` (`gSystem.newKeys`…), `touchscreen.c` | Shim. |
| `gfl/graphics`: BG system, GX layers, BMP windows, bitmaps, fades | 56 fns, ~530 calls | `bg_window.c`, `screen_fade.c` | Shim. The APIs line up closely (BG configs, windows, tilemaps). |
| `gfl/graphics/graphics_cell_actor.c`: 2D sprites | 44 fns, 567 calls | `sprite_system.c`, `sprite.c` (both on NNS G2d) | Bring. It's on NNS G2d too, and a shim of 44 functions is more work than the file. |
| `gfl/g3d`: 3D system, actors, animations, camera | 30 fns | `gf_3d_render.c`, `gf_3d_loader.c`, `camera.c` | Bring. The stage and camera are the look. |
| `gfl/g3d/g3d_particle.c`: particles (on SPL) | 37 fns | `particle_system.c` (SPL, `include/library/spl_*.h`) | Bring, along with BW2's SPL (`lib/spl`) if HeartGold's SPL version can't read BW2's particle files. **To check first.** |
| `gfl/net`: link | 12 fns | `link_*`, `battle_link_comm.c` | Stub until link battles (the last stage). |

### BW2's game systems

| BW2 | Used | HeartGold | Plan |
| --- | --- | --- | --- |
| `system/game/game_vm.c`: script VM | 12 fns, 532 calls | none like it | Bring. It runs the move-effect scripts and the AI. |
| `system/ui`: print system, fonts, word sets, palette fades, window frames, app menu icons, cursor, wipes, HP gauge colors, text speed | 123 fns, 791 calls | `render_text.c`, `font.c`, `message_format.c`, `palette.c`, `render_window.c`, `screen_wipe_effects.c` | Bring the print system and word sets, **or** convert BW2's text. BW2's battle text uses BW2's control codes and font. Shim the rest. |
| `system/sound`: BGM, SE, cries (`pml_pokemon_voice.c`), Chatot | 36 fns | `sound.c`, `sound_chatot.c`, `pokepic`'s cries | Shim, with a table from BW2's BGM and SE IDs to HeartGold's. BW2's own battle music would mean importing its sequences: a later choice. |
| `system/save_data`: bag, Pokédex, box, money, trainer data | 23 fns | `bag.c`, `pokedex.c`, `pc_storage`, `player_data.c` | Shim onto HeartGold's save. |
| `system/game`: game data, config, event flags, records, RTC; `system/zone`; `system/player` | 58 fns | `field_system`, `options.c`, `event_flags`, `game_stats.c`, `gf_rtc.c`, `map_section` | Shim. |
| Pass Powers, Join Avenue, Entralink beacons, shooter items, Pokéstar | ~15 fns | none | Stub. |

### PML: the Pokémon library (the hard part of the rules)

| BW2 | Used | HeartGold | Plan |
| --- | --- | --- | --- |
| `pml_pokemon_tool.c`, `pml_pokemon_party.c`: Pokémon get/set, party, stats, forms, Hidden Power, encryption | 31 fns, ~300 calls | `pokemon.c` (`GetMonData`, `SetMonData`), `party.c` | Shim. BW2's parameter IDs map to HeartGold's `MON_DATA_*`. Gen V fields HeartGold's struct doesn't have (the Hidden Ability flag, Dream World) come from a spare bit, or default. |
| `pml_move_tool.c`: move data | 17 fns, 143 calls | `move.h` (`GetMoveAttr`, `NUM_MOVES` = 467) | **Decision.** BW2's handlers expect Gen V's move table: 559 moves, more flags, its own effect and category fields. Shimming onto HeartGold's 467 moves would make BW2's handlers act on Gen IV data. See [Decisions](#decisions). |
| `pml_item.c`: items | 12 fns | `item.c` | Shim, plus Gen V's battle items if wanted. |
| personal data (`PML_PersonalGetParamSingle`), evolution check, friendship, Pokérus, met data, regulation, HM check | ~12 fns | `pokemon.c`'s base stats and evolution, `friendship`, Pokérus | Shim. Gen V abilities need HeartGold's base stats to carry BW2's ability slots (Hidden Abilities). |
| `pml_trainer_tool.c`: trainer class, messages, BGM | 5 fns | `trainer_data.c` | Shim. |
| `pml_multi_cell_sprite.c` (+ `_tool.c`): **MCSS, BW2's animated Pokémon sprites** | 65 fns | `pokepic.c` (static frames) | Bring. Its data is BW2's sprite archives (see [Data](#data)). |
| `pml_pokemon_icon.c`, `pml_pokemon_graphic.c` | 8 fns | `pokemon_icon`, `pokepic` | Shim, or bring with BW2's icon archive. |

### Other overlays it calls

| BW2 | What | HeartGold equivalent |
| --- | --- | --- |
| ov280 name input, ov297 Pokédex registration, ov284 evolution | after a battle (ov166) | HeartGold's naming screen, Pokédex entry and evolution. The adapter runs these. |
| ov207 Pokémon status | the summary from the battle's party menu | HeartGold's summary screen, or BW2's (a large app) |
| ov164, ov011, ov338 network sync, DWC, infrared check | link battles | stub until the link stage |

## Data

The engine loads these BW2 archives directly (`ARCID_*` in the battle code): `BTLV` (the view's graphics),
`BTLV_EFFVM_*` (move-effect scripts, move scripts, backgrounds, palette animations, particles), `BATTLE_BG_DATA`,
`B_PLIST`, `B_BAG`, `B_BAG_ITEM`, `B_CHOICE` (touch menus), `APP_MENU_COMMON`, `POKEICON`, `FONT`,
`SYSTEM_MESSAGE`, `PKWD`, `POKEMON_VOICE_DATA`, `TRAI_SCRIPT` (AI scripts) and the Pokéstar ones (not needed).
Through PML it also reads: personal data, moves, items, trainer classes, the MCSS sprites of every Pokémon and
trainer, and the battle text.

That's Nintendo's data from BW2, so it doesn't go in this repository. Like Platinum Reforged's Anvil, the build
should extract it from the user's own BW2 ROM: a `baserom_b2.nds` beside the HeartGold base ROM, unpacked into
HeartGold's file system with the ID remapping the shims use. Gen IV Pokémon, moves and items have to be right in
the Gen V tables too (BW2 has all of them).

## Memory and hardware

- **Code:** about 390 KiB of BW2 overlays resident at once, plus whatever GFL and UI files get brought. HeartGold's
  own battle overlays (OVY_6, 7, 8, 10, 12) are unloaded while BW2's run. First job of phase 1: measure HeartGold's
  free overlay space and heap during a battle (the battle's `HeapID`s in `heap.c`).
- **VRAM code:** BW2 loads ov169 into VRAM bank H, mapped to LCDC (`0x06898020`; bank H is 32 KiB, ov169 26 KiB),
  and runs it from there.
  HeartGold's battle setup has to leave that bank free, or link ov169 into main RAM if there's room.
- **Heaps:** BW2's main BSS is 728 KiB. Its view (MCSS, 3D stage, particles) sizes its heaps for BW2's memory
  layout, so expect to tune heap sizes against HeartGold's (`heap.c`'s templates).
- **Compiler:** BW2 was built with MWCC `dsi/1.1p1`, HeartGold with MWCC `2.0/sp2p2`. Ported C isn't held to matching, so
  any version that compiles it is fine. The ported files are built non-matching; HeartGold's own files stay matching.
- **Build:** this container has no `mwccarm` or Wine, so builds need the toolchain set up first (`INSTALL.md`).

## Decisions

These need an answer before the stages they gate:

1. **Gen V moves, abilities and items outside battle** (before stage 2). BW2's handlers can only be correct with
   Gen V's move, ability and item data. That means HeartGold's own tables grow to Gen V's (559 moves, 164 abilities),
   and so do everything that reads them: learnsets, TMs, the summary, Pokédex, move tutors. Without that, only Gen IV
   moves exist, and their numbers have to match Gen V's (they do: Gen V kept Gen IV's IDs and added on top).
   **Recommendation:** Gen V's tables, with HeartGold's learnsets kept at first. Gen V moves come later.
2. **Save compatibility** (before stage 2). Hidden Abilities need a flag in the Pokémon's data, so HeartGold's
   Pokémon struct needs a spare bit for it (to find). Existing saves won't have it set.
3. **Licence** (before any BW2 code is committed). pokebw2 is **GPL-3.0**. Its code in this repository makes the
   combined work GPL-3.0 when distributed. This repository has no licence file of its own; that's the owner's call.
4. **Music** (stage 3). BW2's battle music or HeartGold's. HeartGold's needs only an ID table; BW2's needs its
   sequences imported.

## Stages

0. **Groundwork.** Get this repository building (toolchain), add the BW2 ROM as a second base ROM, add a
   `GEN5_BATTLE` build option that compiles the ported code non-matching, and a place for it (`src/battle_gen5/`,
   `include/battle_gen5/`). Measure memory during a battle.
1. **Shims for the rules.** GFL heap, task, archive, `StringBuf`, input, random numbers. Bring the VM. PML on top
   of HeartGold's Pokémon, party, moves, items, trainers and base stats. Gen V tables extracted from BW2.
2. **The rules, headless.** Port the server, handlers, AI and records (~200 KiB). Drive them from a test harness
   that runs a battle with scripted choices and no graphics, and compare results with BW2 in an emulator. HeartGold
   keeps its own battle screen in the game for now.
3. **The look.** Bring cell actors, G3D, particles, MCSS, the print system and the UI kit. Port the view, move
   effects and touch menus, then the client between server and view. Sound through the ID table. Data from BW2.
4. **Switch HeartGold over.** The `BattleSetup` adapter and `gOverlayTemplate_BattleGen5`. Wild, trainer, double,
   Safari Zone and Bug Contest battles, the catching tutorial, then the Frontier. HeartGold's battle backgrounds and
   terrains map to BW2's `BattleFieldEnv`.
5. **Recorder and link battles.** BW2's recorder, and its link layer onto HeartGold's. Links only with the same
   build.

Each stage ends with a build that still runs HeartGold's own battles everywhere not yet switched.
