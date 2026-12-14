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

Measured from the US HeartGold build (`main.elf.xMAP`, the overlay table, `src/system.c`) and pokebw2's sources.
One number still needs a running game: the heap free at battle start (see "Heap" below).

**Overlay space.** Main's static code, data and BSS end at `0x021E5900`, and every overlay loads above that. The highest
overlay end is OVY_12's at `0x0226EC40`, so outside a Wi-Fi battle the window `0x021E5900`–`0x0226EC40` (549 KiB)
holds HeartGold's whole battle (OVY_6 to OVY_12, `0x0221BA00`–`0x0226EC40`, 333 KiB). The field's OVY_1 is unloaded
during a battle. BW2's battle overlays make one block of about 390 KiB when all are loaded at once
(`0x021998C0`–`~0x021FB880` in BW2). That leaves about 159 KiB of the window for the GFL, UI, MCSS, G3D and particle
code that has to come too. The window can grow: the heap arena starts where the highest overlay ends, and about
140 KiB of arena goes unused (next point). Anything past that comes out of the heaps.

During a Wi-Fi battle, OVY_0 (DWC, 211 KiB + 4 KiB BSS) stays at the bottom of the window, and HeartGold's battle
overlays load after it. That leaves 333 KiB, less than BW2's block, so link battles (stage 5) need BW2's overlays
split or loaded in turns.

**Heap.** The arena runs from `0x0226EC40` to the end of main RAM at `0x023E0000` (1,477 KiB).
`sDefaultHeapSpec` in `src/system.c` takes 1,334 KiB of it:

| Heap | Size |
| --- | --- |
| `HEAP_ID_DEFAULT` | `0xD200` |
| `HEAP_ID_1` | `0x23600` |
| `HEAP_ID_2` | `0x10` |
| `HEAP_ID_3`, the app heap | `0x11D000` (1,140 KiB) |

During a battle, `HEAP_ID_3` holds:

- The field's `HEAP_ID_FIELD2` (`0x1C000`) and `HEAP_ID_FIELD3` (`0x4000`), together 128 KiB.
  `FieldSystem_LaunchApplication` frees the map but not these.
- HeartGold's battle heap: `Heap_Create(HEAP_ID_3, HEAP_ID_BATTLE, 0xB0000)`, 704 KiB, in `Battle_Run`.

BW2 makes three battle heaps in `battle_main.c`: `0x20000` + `0x8000` + `0xAC500` = `0xD4500`, 849 KiB. That is
145 KiB more than HeartGold's. On paper, `HEAP_ID_3` then holds 977 KiB of 1,140, which leaves 163 KiB for anything
else allocated there.

`GEN5_BATTLE=1` builds a probe to check this in a running game. Just before `Battle_Run` makes its heap,
`BattleGen5_ProbeHeap` stores `HEAP_ID_3`'s free bytes in `gBattleGen5HeapProbe` (in OVY_12's BSS; the address is in
`build/heartgold.us.gen5/main.elf.xMAP`, currently `0x0226EC60`). To read it:

1. Start any battle.
2. In an emulator's memory viewer, read 12 bytes at that address. They hold:
   - `magic`: `48 45 50 35` (`HEP5`) once written.
   - `freeBytes`.
   - `spareBytes`, which is `freeBytes - 0xD4500`. If it's below 0, BW2's heaps don't fit as they are.

Try it after a fresh boot and after a long session, to catch fragmentation.

**VRAM.** Each battle engine sets its own banks when it starts, and the field sets its own again afterwards, so
they don't have to agree:

| Use | HeartGold (`sBattleGraphicsBanks`, `battle_main.c`) | BW2 (`view_core.c`) |
| --- | --- | --- |
| Main BG | A | D (128 KiB) |
| Sub BG | H (32 KiB) | C (128 KiB) |
| Main OBJ | E | E (64 KiB) |
| Sub OBJ | I | I (16 KiB) |
| Textures | B, C | A, B |
| Texture palettes | F, G | F, G |

BW2's own layout leaves bank H out, which is where ov169 runs from: it loads into H mapped as LCDC
(`0x06898020`; ov169 is 26 KiB of the 32 KiB bank). So the BW2 engine can keep its bank setup unchanged on
HeartGold. If the code window runs short, ov169 can also move into main RAM.

**Compiler.** BW2 was built with MWCC `dsi/1.1p1`, HeartGold with MWCC `2.0/sp2p2`. Ported C isn't held to matching,
so any version that compiles it is fine. The ported files are built non-matching, and HeartGold's own files stay
matching.

## Decisions

These need an answer before the stages they gate:

1. **Gen V moves, abilities and items outside battle** (before stage 2). BW2's handlers can only be correct with
   Gen V's move, ability and item data. That means HeartGold's own tables grow to Gen V's (559 moves, 164 abilities),
   and so do everything that reads them: learnsets, TMs, the summary, Pokédex, move tutors. Without that, only Gen IV
   moves exist, and their numbers have to match Gen V's (they do: Gen V kept Gen IV's IDs and added on top).
   **Decided:** Gen V's tables, with HeartGold's learnsets kept at first. Gen V moves come later.
2. **Save compatibility** (before stage 2). Hidden Abilities need a flag in the Pokémon's data, so HeartGold's
   Pokémon struct needs a spare bit for it (to find). Existing saves won't have it set.
3. **Licence. Decided: GPL-3.0.** pokebw2 is GPL-3.0, so this repository now is too (`LICENSE`, `NOTICE.md`).
4. **Music** (stage 3). BW2's battle music or HeartGold's. HeartGold's needs only an ID table; BW2's needs its
   sequences imported.

## Stages

0. **Groundwork. Done.**
   - The build matches retail with NitroSDK 4.2 and WineHQ (`INSTALL.md`).
   - `make GEN5_BATTLE=1 heartgold` (or `soulsilver`) builds the port into `build/<game>.us.gen5/`, with no
     comparison against retail. The C sources under `src/battle_gen5/` are compiled only there, with `-DGEN5_BATTLE=1`.
   - The build generates its `main.lsf` from the retail one, adding a new overlay `OVY_GEN5_BATTLE` placed after
     main. It holds the port's code; nothing launches it yet (`gOverlayTemplate_BattleGen5` is a placeholder).
   - It also adds the heap probe to OVY_12 (above).
   - The memory figures are above.
   - `GEN5_DEFINES` stays off the C++ and NitroDWC objects. The build scripts under `tools/msl-*-partition/` and
     `tools/dwc-iterator-advance/` check those objects' exact command line. They now also accept the `.gen5` build
     directory.
1. **Shims for the rules. Done, except GFL tasks** (only the client needs them; they come with stage 3).
   - The repository is GPL-3.0 (`LICENSE`, `NOTICE.md`). Code from pokebw2 (commit `0d9be105`) lives under
     `src/battle_gen5/bw2/` and `include/battle_gen5/bw2/`, copied by `tools/bw2_port/vendor.py` from the list in
     `tools/bw2_port/vendor_files.txt`. Changes made for the port are marked `GEN5 PORT`, and the script never
     overwrites a file that has the mark.
   - Gen V data: the GEN5 build extracts personal data, growth tables, evolutions, moves and items from
     `baserom_b2_us.nds` (checked by SHA-1) into `files/b2/`. That folder is ignored by git, and its contents go into
     the ROM's file system under `b2/`. No Black 2 data is committed.
   - Two worlds of C code:
     - BW2 code (`bw2/`, `shim/`) is compiled with BW2's headers and `-DBLACK2`.
     - HeartGold-facing code (`hg/`) is compiled with HeartGold's headers.
     - They meet only through `include/battle_gen5/compat/hg_bridge.h`: plain types and `HGB_*` constants. Static
       asserts in `hg/hg_bridge.c` check each constant against HeartGold's.
   - Every global symbol in the overlay is listed as `FORCE_ACTIVE` in the GEN5 LCF, so a missing function fails the
     link instead of the linker quietly stripping the overlay. Object file names must not repeat HeartGold's (the
     linker places sections by file name).
   - Brought unchanged or nearly: the archive tool (its one asm function rewritten in C), the script VM, the move,
     item and personal data readers.
   - Shimmed in `src/battle_gen5/shim/`:
     - GFL heap: BW2's heaps map onto HeartGold's, plus three new heap IDs under `GEN5_BATTLE`.
     - Archive paths, LZ reading, asserts, `StringBuf`, `GFL_STD_MemCmp`, the Mersenne Twister, keys and touch.
     - `PokemonParty_*` on HeartGold's `Pokemon`/`Party`: fields map to `MON_DATA_*`, except the nature (taken
       from the PID) and the Hidden Ability flag (always off for now).
     - Evolutions, trainer data, the boss class (for music), whether a Pokémon is the player's own, day period.
     - BW2-only systems are no-ops: Pass Powers, Join Avenue, beacons, Entralink, shooter items.
   - All 100 functions the rules call outside the battle overlays now link in the GEN5 build.
   - Left for later stages:
     - Messages are BW2's since stage 3b; BGM IDs are stubs until stage 3d.
     - Prize money (trainer `MONEY`) and the Hidden Ability flag come with stage 4 and decision 2.
     - `StringBuf` holds BW2's Unicode text (stage 3b), so the adapter in stage 4 converts the player's and
       trainers' names from HeartGold's characters with `HGBridge_CharsToUnicode`.
     - Rules code that compares against BW2's trainer classes (e.g. the champion) is adapted in stage 2.
2. **The rules, headless. Runs: all nine test battles pass. Not yet compared with BW2.**
   - Vendored: the server, handlers, AI, records, `BattleMain`, battle record, action/field/event/condition code,
     the position and Pokémon selectors, and the client with its adapter. They link with no undefined symbol.
     `OVY_GEN5_BATTLE` is about 268 KiB of code and data, plus 39 KiB of BSS.
   - BW2 objects are Thumb (`-thumb -requireprotos`) and skip HeartGold's `-W` flags (`MWC_WARNFLAGS`).
   - `vendor.py` prefixes `bw2_` to any file whose name repeats a HeartGold object's (`bw2_battle_main.c`,
     `bw2_battle_record.c`), and generates the `text/<archive>/<bank>.h` message ID headers from pokebw2's
     `res/text`.
   - `include/battle_gen5/compat` adds `stdarg.h` and fills gaps in `nitro/hw.h`, `nitro/gx.h`, `nitro/fx.h` and
     `nnsys/g2d.h`.
   - The rest of what the rules and the client call is shimmed in `src/battle_gen5/shim/`:
     - Link battles assert (stage 5).
     - Sound, records, Pass Power prize money, Chatot and Easy Chat are no-ops.
     - The bag and Pokédex go to HeartGold's, through the bridge.
     - Party creation, level-up moves and friendship go through the bridge too.
     - BW2's learnsets and trainer AI scripts come from `baserom_b2_us.nds` like the other tables.
   - **Null view** (`src/battle_gen5/headless/null_view.c`): every view call finishes at once. Messages, damage,
     faints, switches and stat changes are logged to `gGen5Headless.log`. The player's commands, moves, switches,
     yes/no answers and move-forget choices come from the scenario's script. Stage 3 replaces it with BW2's view.
   - **Harness**:
     - `make GEN5_BATTLE=1 GEN5_HEADLESS_TEST=1 heartgold` builds a ROM that boots into
       `gOverlayTemplate_Gen5HeadlessTest` (`src/battle_gen5/hg/headless_hg.c`) instead of the title screen.
       `src/main.o` is remade whenever the setting changes.
     - The ROM waits for a scenario (`include/battle_gen5/compat/gen5_headless.h`): parties, style, weather,
       trainer class and AI flags, seed, scripted choices. It builds BW2's `BattleSetup`, runs `BattleMain`'s proc
       to the end, then logs the result.
     - `tools/bw2_port/headless_test.py` drives it in DeSmuME (py-desmume, with SDL's dummy drivers), one process
       per scenario: it writes the scenario, runs it and checks the log. The scenarios, all passing:
       - `wild_single`: Flamethrower knocks Bulbasaur out, then EXP and victory.
       - `trainer_single_ai`: a trainer battle with the AI (flags 0x7). The AI's Venusaur uses Sleep Powder,
         Razor Leaf, Growth and Leech Seed, and beats both of the player's Pokémon.
       - `trainer_double`: a double battle with a chosen target. Surf hits both foes and the player's own
         Charizard, with Gen V's type matchups.
       - `switch_out` (switching on the first turn) and `switch_after_faint` (choosing which Pokémon replaces a
         fainted one).
       - `held_oran_berry`: a held berry heals its holder, so it takes four fixed-damage hits instead of three.
       - `bag_x_attack`: an item from the bag.
       - `catch_master_ball` and `catch_poke_ball`: captures; the Poké Ball catches on the sixth throw.
     - Choices: fight (move slot and target), switch, run, yes/no, forget a move, and an item from the bag with
       the party slot it is used on.
     - While the test runs, A counts as pressed every frame, for the battle's own waits for a button (leaving the
       battle, the level-up windows).
     - Asserts in BW2 code are logged with their file and line before HeartGold's assert runs.
   - Left to do:
     - Compare logs with the same battles in BW2.
     - More scenarios: level-up and move learning, weather, abilities, triples and rotations.
     - Prize money is 0: HeartGold's table is in its own battle overlay (stage 4).
     - The player's side is scripted only; an AI-controlled player isn't supported.
     - Scenarios give BW2 trainer classes; mapping HeartGold's comes with stage 4.
     - The null view's `BattleViewEffect_GetAbility` returns 0.
     - HeartGold's NitroSystem predates BW2's: its OAM manager lacks `spriteZoffsetStep` (stage 3).
3. **The look. In progress (3a–3c done).** Bring cell actors, G3D, particles, MCSS, the print system and the UI kit. Port the
   view, move effects and touch menus, then the client between server and view. Sound through the ID table. Data
   from BW2.
   - **Size.** From pokebw2's delinks (Black 2's own sizes), what stage 3 brings:

     | Part | Files | Code | Data |
     | --- | --- | --- | --- |
     | View (`src/battle/view`) | 14 | 86 KiB | 7 KiB |
     | Move effects (`src/move_effect`) | 2 | 31 KiB | 1 KiB |
     | Touch menus (`src/battle/select`, the rest) | 17 | 56 KiB | 7 KiB |
     | GFL graphics (BG system, BMP windows, cell actors, fades, VRAM manager) | 9 | 30 KiB | 1 KiB |
     | GFL G3D and particles | 8 | 15 KiB | 1 KiB |
     | GFL text | 5 | 3 KiB | 3 KiB |
     | UI kit (`src/system/ui`: print system, fonts, word sets, windows, gauges) | 32 | 47 KiB | 2 KiB |
     | MCSS, icons, Pokémon graphics | 4 | 14 KiB | 2 KiB |

     About 281 KiB of code and 23 KiB of data, an overestimate (`src/battle/select` also holds other apps'
     menus). Sound is shimmed onto HeartGold's instead (BW2's is 19 KiB, plus its 630 KiB sound heap).
   - **Memory.** After 3c, `OVY_GEN5_BATTLE` spans `0x021E5900`–`0x02280060` (632 KiB with BSS; 3b ended at
     `0x0224B4A0`). That is 69 KiB past OVY_12's end (`0x0226EC80`). The heap arena starts after the highest
     overlay (`SDK_MAIN_ARENA_LO` is now `0x02280060`), so it shrinks by as much: 1,408 KiB for HeartGold's
     1,334 KiB of fixed heaps, 74 KiB to spare. If it runs short: split the touch menus into an overlay of their
     own, as BW2 does (ov285–ov289).
   - **Particles: no new library.** Black 2's battle particle files (`a/0/0/6`, 739 files) and HeartGold's are both
     SPL version `12_1`, and the structs have the same sizes in both libraries (emitter `0x9C`, manager `0x4C`,
     particle `0x44`, compiled with each game's headers). pokebw2 renamed Nintendo's functions (`SPLManager_New`
     for `SPL_Init`, `SPLBehavior_ApplyGravity` for `spl_calc_gravity`...): a shim maps the 18 names onto
     HeartGold's SPL.
   - **NitroSystem and NitroSDK.** The view's code calls 540 SDK and NitroSystem names. 19 are functions
     HeartGold's NitroSystem doesn't have (multi-cell animation control, G3D render objects, the geometry
     buffer, `NNS_G3dGlbFlush(W)VP`, `NNS_G3dWorldPosToScrPos`, two track modulation setters). They come from
     pokebw2's decompiled NitroSystem (`lib/nnsys`). The other 70 are SDK inlines and constants that HeartGold's
     trimmed headers leave out: compat headers add them, as in stage 2.
   - **Text.** BW2's battle text uses BW2's font, control codes and UTF-16 characters, so the print system, font
     and word sets come from BW2 with BW2's messages. Names from HeartGold (nicknames, the player's and trainers'
     names) are converted from HeartGold's character table at the bridge.
   - **Order:**
     - 3a. GFL graphics and G3D: compile and link. **Done.** The 16 files of `gfl/g3d` and `gfl/graphics`, with
       `gfl/heap/heap_area_manager.c`, `gfl/gfl_calculation_tool.c` and `gfl/archive/archive_arc_util.c`, link in
       `OVY_GEN5_BATTLE` (about 60 KiB with bss). The NitroSystem and SDK functions they need and HeartGold lacks
       are in `src/battle_gen5/nnsys`, written against HeartGold's own decompiled NitroSystem
       (`include/battle_gen5/nnsys_extra.h` lists them): the multi-cell and cell animation setters, the fast
       transfer OAM manager, `NNS_G2dBeginRenderingEx` and `NNS_G2dDrawCell`, `NNS_G3dGlbFlush(W)VP`, the render
       object allocator and the geometry buffer, `FX_MulFunc`, `G3_MultTransMtx33` and `MTX_FrustumW`. HeartGold
       has no DTCM heap, so the geometry command buffer BW2 keeps in DTCM comes from the view's heap in main RAM.
     - 3b. Particles (the SPL shim), the rest of the missing NitroSystem functions, MCSS, the UI kit and print
       system. **Done.**
       - Text: BW2's `StringBuf`, message data, print system, font, word sets, string tool and text speed, with
         BW2's system messages (`a/0/0/2`) and fonts (`a/0/2/3`) in the ROM. Names from HeartGold are converted at
         the bridge: `tools/bw2_port/gen_hg_charset.py` makes the table from `charmap.txt`, and HeartGold's
         characters that BW2's font lacks (about 80, such as the zodiac signs and Hangul) become `?`. The text
         speed is HeartGold's option.
       - Graphics: `gfl/g3d/g3d_particle.c` on HeartGold's SPL (`include/battle_gen5/compat/spl/spl.h` maps
         pokebw2's names), MCSS and its tool, Pokémon graphics and icons, the HP gauge, info window, palette
         animation, app menu helpers and sine table. HeartGold's frame VRAM managers take their saved state as
         `u32 *` where BW2's take structs; the compat header unwraps them. `MTX_Copy43To44_`, `MTX_Concat44` and
         the SPL functions are HeartGold's own; `NNS_G2dRestartMCAnimation`, `NNS_G2dTraverseMCNodes`,
         `G3_MultMtx44` and `MTX_Copy33To44_` were added to `src/battle_gen5/nnsys`.
       - BW2's VBlank tasks run in a TCB manager of BW2's own (`shim/gfl_tcb.c`, 16 tasks like BW2), driven by
         one task on HeartGold's VBlank queue. `Gen5Shim_TCBExit` must run before the overlay is unloaded.
       - Boxed Pokémon: a `BoxPkm` is HeartGold's `BoxPokemon`, so MCSS and the icons read species, form, sex and
         shininess through it.
       - BW2's Pokémon icons (`a/0/0/7`) are in the ROM: the icon lookup reads it to see whether a female icon
         exists. An archive the build didn't copy now asserts with its ID instead of opening a null path.
       - HeartGold's `particle_system.c` has two functions with the names of BW2's
         (`ParticleEmitter_GetAxis`, `ParticleEmitter_SetSpinAxis`); BW2's copies are renamed in the overlay.
       - The clock reads (`RTC_GetCachedTime`/`Date`) use HeartGold's cache in `gf_rtc.c`.
       - Stubs: the C-Gear and wireless parts of the info window, the battery (always full), and trainer sprites
         (every class shows BW2's first sprite until 3d maps HeartGold's classes).
       - The ROM no longer fits a 1 Gbit card with BW2's messages, so the GEN5 build uses a 2 Gbit card
         (`ROM_SIZE := 2G` in `gen5.mk`; retail builds stay 1 Gbit).
       - The headless test checks the text (the lead's species name and nickname, and a round trip) and the
         graphics reads (the lead's species, sex and shininess through its boxed part, its icon file, and that a
         VBlank task ran). `wild_single`'s Charizard is shiny so both cases of shininess are covered.
     - 3c. The view, move effects and touch menus, replacing the null view. **Done** (it compiles and links; it
       runs once 3d puts its archives in the ROM).
       - The 14 files of `battle/view`, the 2 of `move_effect`, 15 touch menus of `battle/select`,
         `battle_string.c`, `battle_pokestar_cutin.c` and the UI files they need (window frames, cursor moves,
         wipes, the HM check).
       - Two links: `GEN5_BATTLE=1` links the real view; `GEN5_HEADLESS_TEST=1` still links the null view
         (`src/battle_gen5/headless/null_view.c`), because the view reads BW2's battle graphics, which come in 3d.
         `battle_string.c` is in both.
       - NitroSystem and SDK: `NNS_G3dWorldPosToScrPos`, the two sound track modulation setters
         (`src/battle_gen5/nnsys/nnsys_snd.c`, through `SNDi_SetTrackParam`), `MTX_Scale22_`, `MTX_RotAxis43` and
         `FX_AcosIdx`. HeartGold's `MtxFx43` has no `rt` member, so the move effect VM sets `_30`–`_32`.
       - Input: held and repeating keys, the touch screen (held, point, pressed and held rects) and whether the
         player last used touch come from HeartGold's input. BW2's HBlank tasks run in a manager of BW2's own
         (4 tasks), hooked to HeartGold's HBlank callback while one is added.
       - Trainers' battle text comes from HeartGold's trainer messages, converted to BW2's text at the bridge
         (`HGBridge_TextToUnicode`: newlines, scroll and clear become BW2's codes; other commands are dropped).
         BW2's lose message maps to HeartGold's message 1 and the win message to 20; BW2's start message has no
         counterpart. The trainer's sex is HeartGold's class's.
       - The bag is HeartGold's: BW2's Items pocket shows HeartGold's Items, Balls and Battle Items pockets in
         turn, and Medicine, TMs and HMs, Berries and Key Items map one to one (`BagSave_GetItemIndexHandle` in
         `shim/game.c`; HeartGold's `ItemSlot` has BW2's `BagItem` layout, checked in `hg_bridge.c`). The battle
         bag's cursor memory and the key cursor flag last until the game resets.
       - Stubs until later stages: sound is silent (BGM IDs, sequence players, cries) until 3d; the field light
         is white until stage 4; the Wonder Launcher is never enabled; the wireless icon does nothing.
     - 3d. BW2's archives in the ROM, the sound ID table, and screenshots of a real battle from the headless
       scenarios.
4. **Switch HeartGold over.** The `BattleSetup` adapter and `gOverlayTemplate_BattleGen5`. Wild, trainer, double,
   Safari Zone and Bug Contest battles, the catching tutorial, then the Frontier. HeartGold's battle backgrounds and
   terrains map to BW2's `BattleFieldEnv`.
5. **Recorder and link battles.** BW2's recorder, and its link layer onto HeartGold's. Links only with the same
   build.

Each stage ends with a build that still runs HeartGold's own battles everywhere not yet switched.
