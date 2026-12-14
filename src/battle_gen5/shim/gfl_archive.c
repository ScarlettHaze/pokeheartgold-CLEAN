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
    [ARCID_SYSTEM_MESSAGE] = "b2/a/0/0/2",
    [ARCID_POKEICON] = "b2/a/0/0/7",
    [ARCID_PERSONAL] = "b2/a/0/1/6",
    [ARCID_GROWTBL] = "b2/a/0/1/7",
    [ARCID_LEARNSETS] = "b2/a/0/1/8",
    [ARCID_EVOLUTIONS] = "b2/a/0/1/9",
    [ARCID_MOVE_INFO] = "b2/a/0/2/1",
    [ARCID_FONT] = "b2/a/0/2/3",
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
