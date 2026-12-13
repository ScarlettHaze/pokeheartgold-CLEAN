#include "global.h"

#include "battle_gen5/battle_gen5.h"

#include "heap.h"

// Linked into OVY_12 next to Battle_Run (see the GEN5_BATTLE rule in common.mk), so it runs at
// the point where Black 2's engine would make its heaps: the field has cleared its map, and
// only HGSS's battle overlays, which the new engine replaces, are loaded.

BattleGen5HeapProbe gBattleGen5HeapProbe;

void BattleGen5_ProbeHeap(void) {
    u32 freeBytes = HeapExp_FndGetTotalFreeSize(HEAP_ID_3);

    gBattleGen5HeapProbe.magic = BATTLE_GEN5_PROBE_MAGIC;
    gBattleGen5HeapProbe.freeBytes = freeBytes;
    gBattleGen5HeapProbe.spareBytes = (s32)freeBytes - BATTLE_GEN5_HEAP_SIZE;
}
