// The headless battle test's log and script (gen5_headless.h). The null view (null_view.c) writes to the log and
// reads the script in every GEN5_BATTLE build until stage 3 brings the battle screen; only the
// GEN5_HEADLESS_TEST build starts a battle at boot (headless_main.c).

#include "types.h"
#include "gen5_headless.h"

Gen5Headless gGen5Headless;

static u32 sNextChoice;

void Gen5Headless_Log(u32 kind, u32 id, u32 argCount, const u32 *args) {
    u32 i;
    u32 at = gGen5Headless.logWords;

    if (at + 1 + argCount > GEN5_HEADLESS_LOG_WORDS) {
        gGen5Headless.logOverflow++;
        return;
    }
    gGen5Headless.log[at++] = (kind << 24) | (argCount << 16) | (u16)id;
    for (i = 0; i < argCount; i++) {
        gGen5Headless.log[at++] = args[i];
    }
    gGen5Headless.logWords = at;
}

void Gen5Headless_Log0(u32 kind, u32 id) {
    Gen5Headless_Log(kind, id, 0, NULL);
}

void Gen5Headless_Log1(u32 kind, u32 id, u32 arg) {
    Gen5Headless_Log(kind, id, 1, &arg);
}

void Gen5Headless_Log2(u32 kind, u32 id, u32 arg0, u32 arg1) {
    u32 args[2];

    args[0] = arg0;
    args[1] = arg1;
    Gen5Headless_Log(kind, id, 2, args);
}

u32 Gen5Headless_NextChoice(void) {
    u32 choice = 0;

    if (sNextChoice < gGen5Headless.scenario.choiceCount && sNextChoice < GEN5_HEADLESS_CHOICE_MAX) {
        choice = gGen5Headless.scenario.choices[sNextChoice++];
    }
    Gen5Headless_Log1(GEN5_LOG_CHOICE, choice >> 16, (u16)choice);
    return choice;
}
