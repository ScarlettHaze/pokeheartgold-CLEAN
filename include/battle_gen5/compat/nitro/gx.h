#ifndef POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NITRO_GX_H
#define POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NITRO_GX_H

// HeartGold's nitro/gx.h, plus what its headers leave out of the graphics module
#include <nitro/gx/gxcommon.h>
#include <nitro/gx/gx.h>
#include <nitro/gx/gx_bgcnt.h>
#include <nitro/gx/g2.h>
#include <nitro/gx/g3.h>
#include <nitro/gx/g3b.h>
#include <nitro/gx/g3x.h>
#include <nitro/gx/g3_util.h>
#include <nitro/gx/g3imm.h>
#include <nitro/gx/gx_load.h>
#include <nitro/gx/g2_oam.h>
#include <nitro/gx/gx_vramcnt.h>

void GXx_SetMasterBrightness_(vu16 *dst, s32 brightness);

static inline void GX_SetMasterBrightness(int brightness) {
    GXx_SetMasterBrightness_(&reg_GX_MASTER_BRIGHT, brightness);
}

static inline void GXS_SetMasterBrightness(int brightness) {
    GXx_SetMasterBrightness_(&reg_GXS_DB_MASTER_BRIGHT, brightness);
}

#endif // POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NITRO_GX_H
