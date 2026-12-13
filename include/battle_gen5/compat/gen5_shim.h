#ifndef POKEHEARTGOLD_BATTLE_GEN5_COMPAT_GEN5_SHIM_H
#define POKEHEARTGOLD_BATTLE_GEN5_COMPAT_GEN5_SHIM_H

// What the shims (src/battle_gen5/shim) add to Black 2's API, for the code that starts the ported engine.

#include <nitro/types.h>

// Points Black 2's archive IDs at the archives the build copies from Black 2's ROM (gen5.mk)
void Gen5Shim_ArcInit(void);

#endif // POKEHEARTGOLD_BATTLE_GEN5_COMPAT_GEN5_SHIM_H
