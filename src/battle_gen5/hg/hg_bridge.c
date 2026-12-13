#include "global.h"

#include "battle_gen5/compat/hg_bridge.h"

#include "error_handling.h"
#include "heap.h"

// HeartGold's side of include/battle_gen5/compat/hg_bridge.h.

#define HGB_CHECK(name, cond) typedef char name[(cond) ? 1 : -1]

HGB_CHECK(HGBHeapDefault, HGB_HEAP_DEFAULT == HEAP_ID_DEFAULT);
HGB_CHECK(HGBHeapApp, HGB_HEAP_APP == HEAP_ID_3);
HGB_CHECK(HGBHeapBattle, HGB_HEAP_BATTLE == HEAP_ID_BATTLE);
HGB_CHECK(HGBHeapView, HGB_HEAP_GEN5_BATTLE_VIEW == HEAP_ID_GEN5_BATTLE_VIEW);
HGB_CHECK(HGBHeapSub, HGB_HEAP_GEN5_BATTLE_SUB == HEAP_ID_GEN5_BATTLE_SUB);
HGB_CHECK(HGBHeapProc, HGB_HEAP_GEN5_BATTLE_PROC == HEAP_ID_GEN5_BATTLE_PROC);

void *HGBridge_HeapAlloc(u32 heapId, u32 size, BOOL atEnd) {
    if (atEnd) {
        return Heap_AllocAtEnd((enum HeapID)heapId, size);
    }
    return Heap_Alloc((enum HeapID)heapId, size);
}

void HGBridge_HeapFree(void *ptr) {
    Heap_Free(ptr);
}

BOOL HGBridge_HeapCreate(u32 parentHeapId, u32 heapId, u32 size) {
    return Heap_Create((enum HeapID)parentHeapId, (enum HeapID)heapId, size);
}

void HGBridge_HeapDestroy(u32 heapId) {
    Heap_Destroy((enum HeapID)heapId);
}

u32 HGBridge_HeapGetFreeSize(u32 heapId) {
    return HeapExp_FndGetTotalFreeSize((enum HeapID)heapId);
}

void HGBridge_AssertFail(void) {
    GF_AssertFail();
}
