#ifndef POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NITRO_OS_H
#define POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NITRO_OS_H

// NitroSDK's OS module for the code ported from pokebw2: HeartGold's header, plus the TWL check of the newer SDK.
// HeartGold is a NITRO game, which runs in NITRO mode on a DSi too
#include <nitro/os/context.h>
#include <nitro/os/system.h>
#include <nitro/os/systemWork.h>
#include <nitro/os/thread.h>
#include <nitro/os/mutex.h>
#include <nitro/os/interrupt.h>
#include <nitro/os/systemCall.h>
#include <nitro/os/spinLock.h>
#include <nitro/os/printf.h>
#include <nitro/os/init.h>
#include <nitro/os/exception.h>
#include <nitro/os/valarm.h>
#include <nitro/os/emulator.h>
#include <nitro/os/tick.h>
#include <nitro/os/alarm.h>
#include <nitro/os/ownerInfo.h>
#include <nitro/os/context.h>
#include <nitro/os/system.h>
#include <nitro/os/systemWork.h>
#include <nitro/os/thread.h>
#include <nitro/os/mutex.h>
#include <nitro/os/interrupt.h>
#include <nitro/os/systemCall.h>
#include <nitro/os/spinLock.h>
#include <nitro/os/printf.h>
#include <nitro/os/init.h>
#include <nitro/os/exception.h>
#include <nitro/os/valarm.h>
#include <nitro/os/emulator.h>
#include <nitro/os/tick.h>
#include <nitro/os/alarm.h>
#include <nitro/os/common/entropy.h>
#include <nitro/os/irqHandler.h>

#ifdef SDK_ARM9
#include <nitro/os/cache.h>
#include <nitro/os/protectionRegion.h>
#include <nitro/os/protectionUnit.h>
#include <nitro/os/tcm.h>
#include <nitro/os/ARM9/vramExclusive.h>
#endif //SDK_ARM9

static inline BOOL OS_IsRunOnTwl(void) {
    return FALSE;
}

// NitroSDK's tick conversions (pokebw2's lib/nitro/include/nitro/os.h): the system timer ticks every 64 cycles
#define OS_TicksToSeconds(tick) (((tick) * 64) / OS_SYSTEM_CLOCK)
#define OS_TicksToMilliSeconds(tick) (((tick) * 64) / (OS_SYSTEM_CLOCK / 1000))

#endif // POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NITRO_OS_H
