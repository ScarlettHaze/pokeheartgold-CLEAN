// Black 2's VBlank tasks (game_gfl_use.c keeps them in a TCB manager that its VBlank handler runs). Here the manager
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

static void *sVBlankTCBWork;
static TCBManager *sVBlankTCBManager;

static void RunVBlankTasks(void *data) {
    GFL_TCBManagerUpdate(data);
}

void Gen5Shim_TCBInit(u32 heapId) {
    GFL_ASSERT(sVBlankTCBManager == NULL);
    sVBlankTCBWork = GFL_HeapAllocate(heapId, GFL_TCBManagerCalculationAllocSize(VBLANK_TCB_COUNT), FALSE,
                                      "gfl_tcb.c", __LINE__);
    sVBlankTCBManager = GFL_TCBManagerCreate(VBLANK_TCB_COUNT, sVBlankTCBWork);
    HGBridge_SetVBlankHook(RunVBlankTasks, sVBlankTCBManager);
}

void Gen5Shim_TCBExit(void) {
    if (sVBlankTCBManager == NULL) {
        return;
    }
    HGBridge_SetVBlankHook(NULL, NULL);
    GFL_TCBManagerDelete(sVBlankTCBManager);
    GFL_HeapFree(sVBlankTCBWork);
    sVBlankTCBManager = NULL;
    sVBlankTCBWork = NULL;
}

TCB *GFL_VBlankTCBAdd(TCBFunction func, void *data, u32 priority) {
    GFL_ASSERT(sVBlankTCBManager != NULL);
    return GFL_TCBManagerAddTask(sVBlankTCBManager, func, data, priority);
}

TCBManager *GFL_VBlankGetTCBManager(void) {
    return sVBlankTCBManager;
}
