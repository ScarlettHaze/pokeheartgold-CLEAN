// The headless battle test's overlay (include/battle_gen5/compat/gen5_headless.h): waits for the test driver's
// scenario, then runs the battle a step every frame until it ends, and stays there.

#include "global.h"

#include "battle_gen5/battle_gen5.h"
#include "battle_gen5/compat/gen5_headless.h"

FS_EXTERN_OVERLAY(OVY_GEN5_BATTLE);

static BOOL Gen5HeadlessTest_Init(OverlayManager *man, int *state) {
    gGen5Headless.status = GEN5_HEADLESS_WAITING;
    gGen5Headless.magic = GEN5_HEADLESS_MAGIC;
    return TRUE;
}

static BOOL Gen5HeadlessTest_Main(OverlayManager *man, int *state) {
    switch (gGen5Headless.status) {
    case GEN5_HEADLESS_WAITING:
        if (gGen5Headless.ready) {
            Gen5Headless_Begin();
            gGen5Headless.status = GEN5_HEADLESS_RUNNING;
        }
        break;
    case GEN5_HEADLESS_RUNNING:
        if (Gen5Headless_Step()) {
            gGen5Headless.status = GEN5_HEADLESS_DONE;
        }
        break;
    }
    return FALSE;
}

static BOOL Gen5HeadlessTest_Exit(OverlayManager *man, int *state) {
    return TRUE;
}

const OverlayManagerTemplate gOverlayTemplate_Gen5HeadlessTest = {
    Gen5HeadlessTest_Init,
    Gen5HeadlessTest_Main,
    Gen5HeadlessTest_Exit,
    FS_OVERLAY_ID(OVY_GEN5_BATTLE),
};
