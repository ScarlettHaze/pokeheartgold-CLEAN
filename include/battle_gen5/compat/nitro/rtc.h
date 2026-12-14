#ifndef POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NITRO_RTC_H
#define POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NITRO_RTC_H

// NitroSDK's RTC module for the code ported from pokebw2: HeartGold's header, plus the cached-clock reads that
// pokebw2's lib/nitro/include/nitro/rtc.h declares (Black 2 keeps them in gfl_rtc_cache.c). HeartGold's own cache,
// gf_rtc.c, answers them through hg_bridge.c.
#ifdef SDK_ARM9
#include <nitro/rtc/ARM9/api.h>
#include <nitro/rtc/ARM9/convert.h>
#endif //SDK_ARM9

void RTC_GetCachedTime(RTCTime *time);
void RTC_GetCachedDate(RTCDate *date);

#endif // POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NITRO_RTC_H
