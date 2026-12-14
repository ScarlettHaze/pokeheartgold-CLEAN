// Black 2's VBlank and HBlank tasks (game_gfl_use.c keeps them in a TCB manager that its VBlank handler runs). Here the manager
// is Black 2's own (gfl/task/task_tcb.c, ported as it is), so its tasks are added, read and removed by Black 2's code,
// and one of HeartGold's VBlank tasks runs it (hg_bridge.c).
#include "types.h"
#include "gen5_shim.h"
#include "hg_bridge.h"
#include "gfl/gfl_gf_standard.h"
#include "gfl/heap/heap.h"
#include "gfl/task/task_tcb.h"

// As many as Black 2's
#define VBLANK_TCB_COUNT 16
#define HBLANK_TCB_COUNT 4

static void *sVBlankTCBWork;
static TCBManager *sVBlankTCBManager;
// Black 2's HBlank tasks: run from HeartGold's HBlank handler, which is set once the first is added (so that the
// HBlank interrupt is on only when needed) and cleared by Gen5Shim_TCBExit
static void *sHBlankTCBWork;
static TCBManager *sHBlankTCBManager;
static BOOL sHBlankHookSet;

// Runs a manager's tasks: the VBlank's, and the HBlank's
static void RunTasks(void *data) {
    GFL_TCBManagerUpdate(data);
}

void Gen5Shim_TCBInit(u32 heapId) {
    GFL_ASSERT(sVBlankTCBManager == NULL);
    sVBlankTCBWork = GFL_HeapAllocate(heapId, GFL_TCBManagerCalculationAllocSize(VBLANK_TCB_COUNT), FALSE,
                                      "gfl_tcb.c", __LINE__);
    sVBlankTCBManager = GFL_TCBManagerCreate(VBLANK_TCB_COUNT, sVBlankTCBWork);
    HGBridge_SetVBlankHook(RunTasks, sVBlankTCBManager);
    sHBlankTCBWork = GFL_HeapAllocate(heapId, GFL_TCBManagerCalculationAllocSize(HBLANK_TCB_COUNT), FALSE,
                                      "gfl_tcb.c", __LINE__);
    sHBlankTCBManager = GFL_TCBManagerCreate(HBLANK_TCB_COUNT, sHBlankTCBWork);
    sHBlankHookSet = FALSE;
}

void Gen5Shim_TCBExit(void) {
    if (sVBlankTCBManager == NULL) {
        return;
    }
    HGBridge_SetVBlankHook(NULL, NULL);
    if (sHBlankHookSet) {
        HGBridge_SetHBlankHook(NULL, NULL);
        sHBlankHookSet = FALSE;
    }
    GFL_TCBManagerDelete(sHBlankTCBManager);
    GFL_HeapFree(sHBlankTCBWork);
    sHBlankTCBManager = NULL;
    sHBlankTCBWork = NULL;
    GFL_TCBManagerDelete(sVBlankTCBManager);
    GFL_HeapFree(sVBlankTCBWork);
    sVBlankTCBManager = NULL;
    sVBlankTCBWork = NULL;
}

TCB *GFL_VBlankTCBAdd(TCBFunction func, void *data, u32 priority) {
    GFL_ASSERT(sVBlankTCBManager != NULL);
    return GFL_TCBManagerAddTask(sVBlankTCBManager, func, data, priority);
}

TCB *GFL_HBlankTCBAdd(TCBFunction func, void *data, u32 priority) {
    GFL_ASSERT(sHBlankTCBManager != NULL);
    if (!sHBlankHookSet) {
        // HeartGold's HBlank handler is free during a battle; if it weren't, the tasks would never run
        sHBlankHookSet = HGBridge_SetHBlankHook(RunTasks, sHBlankTCBManager);
        GFL_ASSERT(sHBlankHookSet);
    }
    return GFL_TCBManagerAddTask(sHBlankTCBManager, func, data, priority);
}

TCBManager *GFL_VBlankGetTCBManager(void) {
    return sVBlankTCBManager;
}
