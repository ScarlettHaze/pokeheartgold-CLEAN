#ifndef POKEHEARTGOLD_BATTLE_GEN5_COMPAT_GEN5_SHIM_H
#define POKEHEARTGOLD_BATTLE_GEN5_COMPAT_GEN5_SHIM_H

// What the shims (src/battle_gen5/shim) add to Black 2's API, for the code that starts the ported engine.

#include <nitro/types.h>

// Points Black 2's archive IDs at the archives the build copies from Black 2's ROM (gen5.mk)
void Gen5Shim_ArcInit(void);

// HeartGold's heap for one of Black 2's heap IDs (the tail bit ignored)
u32 Gen5Shim_MapHeap(u32 heapId);

// The work of one of Black 2's procs (GameProc is opaque in pokebw2's headers): HeartGold's overlay manager runs the
// battle's proc functions in stage 4, and the headless test runs them itself
struct GameProc {
    void *work;
};

// Black 2's VBlank tasks (GFL_VBlankTCBAdd), run by one of HeartGold's VBlank tasks from Init to Exit. Exit must
// come before the overlay that holds them is unloaded.
void Gen5Shim_TCBInit(u32 heapId);
void Gen5Shim_TCBExit(void);

// Seeds Black 2's random numbers: GFL_RandomMT, GFL_RandomLC and the battle's own seed (buildSeed). Until this is
// called, they are seeded from HeartGold's random numbers.
void Gen5Shim_SeedRandom(u32 seed);

#endif // POKEHEARTGOLD_BATTLE_GEN5_COMPAT_GEN5_SHIM_H
