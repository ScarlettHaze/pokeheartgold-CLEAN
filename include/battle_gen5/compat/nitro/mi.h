#ifndef POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NITRO_MI_H
#define POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NITRO_MI_H

// NitroSDK's MI module for the code ported from pokebw2: HeartGold's header. Its MIi_CpuClear16 takes a u16 * where
// pokebw2's (and NitroSDK's own) takes a void *, so the call casts.
#include <nitro/mi/dma.h>
#include <nitro/mi/dma_card.h>
#include <nitro/mi/exMemory.h>
#include <nitro/mi/memory.h>
#include <nitro/mi/swap.h>
#include <nitro/mi/uncompress.h>

void MI_Init(void);

#define MIi_CpuClear16(value, dest, size) MIi_CpuClear16((value), (u16 *)(dest), (size))

#endif // POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NITRO_MI_H
