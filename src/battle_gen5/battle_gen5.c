#include "battle_gen5/battle_gen5.h"

#include "global.h"

FS_EXTERN_OVERLAY(OVY_GEN5_BATTLE);

// Stage 0 placeholder for the Black 2 battle engine's entry point. The engine itself comes in
// stage 3; until then this overlay only proves that the build links an overlay of its own.

static BOOL BattleGen5_Init(OverlayManager *man, int *state) {
    return TRUE;
}

static BOOL BattleGen5_Main(OverlayManager *man, int *state) {
    return TRUE;
}

static BOOL BattleGen5_Exit(OverlayManager *man, int *state) {
    return TRUE;
}

const OverlayManagerTemplate gOverlayTemplate_BattleGen5 = {
    BattleGen5_Init,
    BattleGen5_Main,
    BattleGen5_Exit,
    FS_OVERLAY_ID(OVY_GEN5_BATTLE),
};
