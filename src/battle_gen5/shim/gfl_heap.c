// Black 2's heaps (gfl/heap/heap.h) on HeartGold's (heap.c): each of Black 2's heap IDs that the ported code uses
// stands for one of HeartGold's.
#include "types.h"
#include "gen5_shim.h"
#include "gfl/heap/heap.h"
#include "hg_bridge.h"
#include "nitro/mi.h"

#define NO_HEAP 0xFFFFFFFF

static const struct {
    HeapID bw2;
    u16 hg;
} sHeapMap[] = {
    { HEAPID_SYSTEM, HGB_HEAP_DEFAULT },
    { HEAPID_USER, HGB_HEAP_APP },
    { HEAPID_GAME_SYSTEM, HGB_HEAP_APP },
    { HEAPID_BATTLE, HGB_HEAP_BATTLE },
    { 0x13, HGB_HEAP_GEN5_BATTLE_VIEW }, // the view's (battle_main.c)
    { 0x14, HGB_HEAP_GEN5_BATTLE_SUB },
    { HEAPID_BATTLE_PROC, HGB_HEAP_GEN5_BATTLE_PROC },
};

u32 Gen5Shim_MapHeap(u32 heapId) {
    u32 i;

    heapId &= HEAPID_TAIL_BIT - 1;
    for (i = 0; i < NELEMS(sHeapMap); i++) {
        if (sHeapMap[i].bw2 == heapId) {
            return sHeapMap[i].hg;
        }
    }
    HGBridge_AssertFail();
    return NO_HEAP;
}

void GFL_HeapCreateChild(HeapID parentHeapId, HeapID heapId, u32 size) {
    HGBridge_HeapCreate(Gen5Shim_MapHeap(parentHeapId), Gen5Shim_MapHeap(heapId), size);
}

void GFL_HeapDelete(HeapID heapId) {
    HGBridge_HeapDestroy(Gen5Shim_MapHeap(heapId));
}

void *GFL_HeapAllocate(HeapID heapId, u32 size, BOOL clear, const char *file, u16 line) {
    u32 hg = Gen5Shim_MapHeap(heapId);
    void *ptr;

    if (hg == NO_HEAP) {
        return NULL;
    }
    ptr = HGBridge_HeapAlloc(hg, size, (heapId & HEAPID_TAIL_BIT) != 0);
    if (ptr != NULL && clear) {
        MI_CpuFill8(ptr, 0, size);
    }
    return ptr;
}

void GFL_HeapFree(void *ptr) {
    HGBridge_HeapFree(ptr);
}

u32 GFL_HeapGetFreeSize(HeapID heapId) {
    return HGBridge_HeapGetFreeSize(Gen5Shim_MapHeap(heapId));
}
