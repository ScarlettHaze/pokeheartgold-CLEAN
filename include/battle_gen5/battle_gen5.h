#ifndef POKEHEARTGOLD_BATTLE_GEN5_BATTLE_GEN5_H
#define POKEHEARTGOLD_BATTLE_GEN5_BATTLE_GEN5_H

// Entry point of the port of Black 2's battle engine (docs/bw2_battle_port/DEPENDENCY_MAP.md).
// Built only with GEN5_BATTLE=1; the retail build compiles none of src/battle_gen5.

#include "overlay_manager.h"

#if GEN5_BATTLE

// Black 2's battle heaps (battle_main.c in pokebw2): 0x20000 + 0x8000 + 0xAC500.
#define BATTLE_GEN5_HEAP_SIZE 0xD4500

// HGSS's battle heap, for comparison (Battle_Run, src/battle/battle_022378C0.c).
#define BATTLE_GEN4_HEAP_SIZE 0xB0000

// What Battle_Run finds in HEAP_ID_3 just before it makes the battle heap: read it in a
// debugger or a memory viewer at the symbol's address in build/heartgold.us.gen5/main.elf.xMAP.
// It lives in OVY_12's BSS, so it is valid during a battle and cleared when the next one loads.
typedef struct BattleGen5HeapProbe {
    u32 magic; // BATTLE_GEN5_PROBE_MAGIC once written
    u32 freeBytes; // HEAP_ID_3's free bytes at this battle's start
    s32 spareBytes; // freeBytes - BATTLE_GEN5_HEAP_SIZE: below 0, Black 2's heaps would not fit
} BattleGen5HeapProbe;

#define BATTLE_GEN5_PROBE_MAGIC 0x35504548 // "HEP5"

extern BattleGen5HeapProbe gBattleGen5HeapProbe;

void BattleGen5_ProbeHeap(void);

// Stage 0 placeholder: finishes at once. Nothing launches it yet.
extern const OverlayManagerTemplate gOverlayTemplate_BattleGen5;

// The headless battle test (include/battle_gen5/compat/gen5_headless.h), which main.c starts at boot instead of the
// game in the GEN5_HEADLESS_TEST build
extern const OverlayManagerTemplate gOverlayTemplate_Gen5HeadlessTest;

#endif // GEN5_BATTLE

#endif // POKEHEARTGOLD_BATTLE_GEN5_BATTLE_GEN5_H
