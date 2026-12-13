// Black 2's archive IDs, for its archive tool (gfl/archive/archive_arc_tool.c, ported as it is): each points at the
// copy of Black 2's archive that gen5.mk puts in the ROM under b2/, at the path it has in Black 2's ROM.
#include "types.h"
#include "constants/arc.h"
#include "gen5_shim.h"
#include "gfl/archive/archive_arc_tool.h"
#include "gfl/archive/archive_arc_util.h"
#include "gfl/gfl_gf_standard.h"
#include "gfl/heap/heap.h"
#include "nitro/mi.h"


// The archives gen5.mk copies (B2_ARCHIVES); any other ID has no path, and opening it fails
static const char *const sArcPaths[] = {
    [ARCID_PERSONAL] = "b2/a/0/1/6",
    [ARCID_GROWTBL] = "b2/a/0/1/7",
    [ARCID_LEARNSETS] = "b2/a/0/1/8",
    [ARCID_EVOLUTIONS] = "b2/a/0/1/9",
    [ARCID_MOVE_INFO] = "b2/a/0/2/1",
    [ARCID_ITEMINFO] = "b2/a/0/2/4",
    [ARCID_TRAI_SCRIPT] = "b2/a/1/6/9",
};

void Gen5Shim_ArcInit(void) {
    GFL_ArcSystemInit((const char **)sArcPaths, NELEMS(sArcPaths));
}

const char *GFL_ArcSystemGetResourcePath(u32 arcId) {
    if (arcId >= NELEMS(sArcPaths) || sArcPaths[arcId] == NULL) {
        GFL_DebugAssertFail("gfl_archive.c", __LINE__, "archive not copied from Black 2");
        return NULL;
    }
    return sArcPaths[arcId];
}

// From pokebw2's gfl/archive/archive_arc_util.c, the rest of which is graphics (stage 3)
#define LZ_UNCOMPRESSED_SIZE(data) (*(u32 *)(data) >> 8)

void *GFL_ArcToolReadHeapNewLZGetLen(ArcTool *arc, u32 fileId, BOOL compressed, u32 heapId, u32 *size) {
    void *data;

    *size = GFL_ArcToolGetDataLength(arc, fileId);
    if (compressed) {
        data = GFL_HeapAllocate(HEAPID_TAIL((HeapID)heapId), *size, FALSE, "arc_util.c", 1709);
    } else {
        data = GFL_HeapAllocate(heapId, *size, FALSE, "arc_util.c", 1713);
    }
    if (data != NULL) {
        GFL_ArcToolRead(arc, fileId, data);
        if (compressed) {
            void *uncompressed;

            *size = LZ_UNCOMPRESSED_SIZE(data);
            uncompressed = GFL_HeapAllocate(heapId, *size, FALSE, "arc_util.c", 1725);
            if (uncompressed != NULL) {
                MI_UncompressLZ8(data, uncompressed);
                GFL_HeapFree(data);
            }
            data = uncompressed;
        }
    }
    return data;
}
