// Black 2's assertions (gfl/gfl_gf_standard.h) on HeartGold's, which go on (outside a link) as Black 2's retail ones
// do. Each is also logged for the headless test: the line, and the end of the file's name.
#include "types.h"
#include "gen5_headless.h"
#include "gfl/gfl_gf_standard.h"
#include "hg_bridge.h"

static void LogAssert(const char *file, u32 line) {
    u32 words[4] = { 0, 0, 0, 0 };
    u32 length = 0;
    u32 start;
    u32 i;

    if (file != NULL) {
        while (file[length] != '\0') {
            length++;
        }
    }
    start = length > sizeof(words) ? length - sizeof(words) : 0;
    for (i = start; i < length; i++) {
        words[(i - start) / 4] |= (u32)(u8)file[i] << ((i - start) % 4 * 8);
    }
    Gen5Headless_Log(GEN5_LOG_ASSERT, line, 4, words);
}

void GFL_DebugAssertFail(const char *file, u32 line, const char *expression) {
    LogAssert(file, line);
    HGBridge_AssertFail();
}

void GFL_DebugAssertFailEx(const char *file, u32 line, const char *format, ...) {
    LogAssert(file, line);
    HGBridge_AssertFail();
}
