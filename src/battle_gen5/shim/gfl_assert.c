// Black 2's assertions (gfl/gfl_gf_standard.h) on HeartGold's.
#include "types.h"
#include "gfl/gfl_gf_standard.h"
#include "hg_bridge.h"

void GFL_DebugAssertFail(const char *file, u32 line, const char *expression) {
    HGBridge_AssertFail();
}

void GFL_DebugAssertFailEx(const char *file, u32 line, const char *format, ...) {
    HGBridge_AssertFail();
}
