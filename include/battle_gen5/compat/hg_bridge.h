#ifndef POKEHEARTGOLD_BATTLE_GEN5_COMPAT_HG_BRIDGE_H
#define POKEHEARTGOLD_BATTLE_GEN5_COMPAT_HG_BRIDGE_H

// HeartGold's systems, for the shims that give the code ported from pokebw2 Black 2's API (src/battle_gen5/shim).
// Those files see only Black 2's headers, so they reach HeartGold through these functions, which take plain types;
// src/battle_gen5/hg implements them with HeartGold's headers, and checks the constants below against HeartGold's.

#include <nitro/types.h>

// HeartGold's heap IDs (constants/heap.h) that the battle uses
#define HGB_HEAP_DEFAULT 0
#define HGB_HEAP_APP 3 // HEAP_ID_3
#define HGB_HEAP_BATTLE 5 // HEAP_ID_BATTLE
#define HGB_HEAP_GEN5_BATTLE_VIEW 161
#define HGB_HEAP_GEN5_BATTLE_SUB 162
#define HGB_HEAP_GEN5_BATTLE_PROC 163

void *HGBridge_HeapAlloc(u32 heapId, u32 size, BOOL atEnd);
void HGBridge_HeapFree(void *ptr);
BOOL HGBridge_HeapCreate(u32 parentHeapId, u32 heapId, u32 size);
void HGBridge_HeapDestroy(u32 heapId);
u32 HGBridge_HeapGetFreeSize(u32 heapId);

// HeartGold's assertion failure: stops the game in builds that keep assertions
void HGBridge_AssertFail(void);

#endif // POKEHEARTGOLD_BATTLE_GEN5_COMPAT_HG_BRIDGE_H
