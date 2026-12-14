// Black 2's strings, random numbers, standard functions, input and clock, for the battle's rules. The random numbers,
// the memory compare and the day periods are Black 2's own code and data (pokebw2's gfl/gfl_gf_standard.c and
// system/game/game_rtc.c).
#include "types.h"
#include "gen5_shim.h"
#include "gfl/gfl_gf_standard.h"
#include "gfl/gfl_random.h"
#include "gfl/input/input_key.h"
#include "gfl/input/input_touch_panel.h"
#include "gfl/input/input_ui.h"
#include "gfl/task/task_proc_system.h"
#include "gfl/text/text_string_buffer.h"
#include "gen5_headless.h"
#include "hg_bridge.h"
#include "system/game/game_rtc.h"

s32 GFL_STD_MemCmp(const void *a, const void *b, u32 size) {
    const u8 *pa = a;
    const u8 *pb = b;
    u32 n = size;

    while (n-- != 0) {
        if (*pa != *pb) {
            return *pa - *pb;
        }
        pa++;
        pb++;
    }
    return 0;
}

// The Mersenne Twister of GFL_RandomMT
#define MT_N 624
#define MT_M 397
#define MT_UPPER_MASK 0x80000000
#define MT_LOWER_MASK 0x7fffffff
#define MT_DEFAULT_SEED 5489

static u32 sMT[MT_N];
static u32 sMTIndex = MT_N + 1;
static const u32 sMTMag01[2] = { 0, 0x9908b0df };

void GFL_RandomUpdateMT(u32 seed) {
    sMT[0] = seed;
    for (sMTIndex = 1; sMTIndex < MT_N; sMTIndex++) {
        sMT[sMTIndex] = 1812433253 * (sMT[sMTIndex - 1] ^ (sMT[sMTIndex - 1] >> 30)) + sMTIndex;
    }
}

u32 GFL_RandomMT(void) {
    u32 y;

    if (sMTIndex >= MT_N) {
        int kk;

        if (sMTIndex == MT_N + 1) {
            GFL_RandomUpdateMT(MT_DEFAULT_SEED);
        }
        for (kk = 0; kk < MT_N - MT_M; kk++) {
            y = (sMT[kk] & MT_UPPER_MASK) | (sMT[kk + 1] & MT_LOWER_MASK);
            sMT[kk] = sMT[kk + MT_M] ^ (y >> 1) ^ sMTMag01[y & 1];
        }
        for (; kk < MT_N - 1; kk++) {
            y = (sMT[kk] & MT_UPPER_MASK) | (sMT[kk + 1] & MT_LOWER_MASK);
            sMT[kk] = sMT[kk + (MT_M - MT_N)] ^ (y >> 1) ^ sMTMag01[y & 1];
        }
        y = (sMT[MT_N - 1] & MT_UPPER_MASK) | (sMT[0] & MT_LOWER_MASK);
        sMT[MT_N - 1] = sMT[MT_M - 1] ^ (y >> 1) ^ sMTMag01[y & 1];
        sMTIndex = 0;
    }
    y = sMT[sMTIndex++];
    y ^= y >> 11;
    y ^= (y << 7) & 0x9d2c5680;
    y ^= (y << 15) & 0xefc60000;
    y ^= y >> 18;
    return y;
}

// The buttons pressed this frame. In the headless test A is pressed every frame: the null view shows nothing to wait
// for, and the battle's own waits for a button (leaving the battle, the level-up windows) go on.
u32 GCTX_HIDGetPressedKeys(void) {
    if (gGen5Headless.status == GEN5_HEADLESS_RUNNING) {
        return PAD_BUTTON_A;
    }
    return HGBridge_GetNewKeys();
}

// The battery level Black 2's info window shows: full, as Black 2 starts it (HeartGold shows no battery)
int GCTX_HIDGetBatteryLevel(void) {
    return 5;
}

// The frame rate Black 2's input runs at: HeartGold's battle runs every frame
u8 GCTX_HIDGetUpdateRate(void) {
    return 60;
}

// Whether the player last used the touch screen rather than the buttons, which the menus open in
static BOOL sUsingTouch;

BOOL GCTX_HIDIsUsingTouch(void) {
    return sUsingTouch;
}

void GCTX_HIDSetUsingTouch(BOOL touch) {
    sUsingTouch = touch;
}

// The buttons held, and those pressed or repeating while held (HeartGold's key repeat, not Black 2's), from
// HeartGold's input. In the headless test nothing is held: only GCTX_HIDGetPressedKeys's A
u32 GCTX_HIDGetHeldKeys(void) {
    if (gGen5Headless.status == GEN5_HEADLESS_RUNNING) {
        return 0;
    }
    return HGBridge_GetHeldKeys();
}

u32 GCTX_HIDGetTypedKeys(void) {
    if (gGen5Headless.status == GEN5_HEADLESS_RUNNING) {
        return 0;
    }
    return HGBridge_GetRepeatedKeys();
}

BOOL GFL_HIDIsTouchPressed(void) {
    return HGBridge_IsTouchNew();
}

BOOL GFL_HIDIsTouchHeld(void) {
    return HGBridge_IsTouchHeld();
}

// Which of a table of rectangles the touch is in: from pokebw2's gfl/input/input_touch_panel.c, on HeartGold's
// touch point. A table ends with top TOUCH_RECT_END; a rectangle with top TOUCH_RECT_CIRCLE is a circle, and one with
// top TOUCH_RECT_SKIP is passed over
typedef struct {
    u8 code;
    u8 x;
    u8 y;
    u8 radius;
} TouchCircle;

static BOOL HitCircle(const TouchRect *rect, u32 x, u32 y) {
    const TouchCircle *circle = (const TouchCircle *)rect;
    u32 dx = circle->x - x;
    u32 dy = circle->y - y;

    return dx * dx + dy * dy < circle->radius * circle->radius;
}

static BOOL HitRect(const TouchRect *rect, u32 x, u32 y) {
    return x - rect->left <= (u32)(rect->right - rect->left) && y - rect->top <= (u32)(rect->bottom - rect->top);
}

static s32 GetHitRect(const TouchRect *rects) {
    u32 x;
    u32 y;
    int i;

    HGBridge_GetTouchPoint(&x, &y);
    for (i = 0; rects[i].top != TOUCH_RECT_END; i++) {
        if (rects[i].top == TOUCH_RECT_SKIP) {
            continue;
        }
        if (rects[i].top == TOUCH_RECT_CIRCLE) {
            if (HitCircle(&rects[i], x, y)) {
                return i;
            }
        } else if (HitRect(&rects[i], x, y)) {
            return i;
        }
    }
    return TOUCH_RECT_NONE;
}

s32 GFL_HIDGetTouchPressedRect(const TouchRect *rects) {
    if (!HGBridge_IsTouchNew()) {
        return TOUCH_RECT_NONE;
    }
    return GetHitRect(rects);
}

s32 GFL_HIDGetTouchHeldRect(const TouchRect *rects) {
    if (!HGBridge_IsTouchHeld()) {
        return TOUCH_RECT_NONE;
    }
    return GetHitRect(rects);
}

// The part of the day by season and hour. HeartGold has no seasons: the battle's setup gives season 0 (stage 4)
static const u8 sDayPart[4][24] = {
    {
        DAY_PERIOD_MIDNIGHT, DAY_PERIOD_MIDNIGHT, DAY_PERIOD_MIDNIGHT, DAY_PERIOD_MIDNIGHT,
        DAY_PERIOD_MIDNIGHT, DAY_PERIOD_MORNING, DAY_PERIOD_MORNING, DAY_PERIOD_MORNING,
        DAY_PERIOD_MORNING, DAY_PERIOD_MORNING, DAY_PERIOD_DAY, DAY_PERIOD_DAY,
        DAY_PERIOD_DAY, DAY_PERIOD_DAY, DAY_PERIOD_DAY, DAY_PERIOD_DAY,
        DAY_PERIOD_DAY, DAY_PERIOD_EVENING, DAY_PERIOD_EVENING, DAY_PERIOD_EVENING,
        DAY_PERIOD_NIGHT, DAY_PERIOD_NIGHT, DAY_PERIOD_NIGHT, DAY_PERIOD_NIGHT,
    },
    {
        DAY_PERIOD_MIDNIGHT, DAY_PERIOD_MIDNIGHT, DAY_PERIOD_MIDNIGHT, DAY_PERIOD_MIDNIGHT,
        DAY_PERIOD_MORNING, DAY_PERIOD_MORNING, DAY_PERIOD_MORNING, DAY_PERIOD_MORNING,
        DAY_PERIOD_MORNING, DAY_PERIOD_DAY, DAY_PERIOD_DAY, DAY_PERIOD_DAY,
        DAY_PERIOD_DAY, DAY_PERIOD_DAY, DAY_PERIOD_DAY, DAY_PERIOD_DAY,
        DAY_PERIOD_DAY, DAY_PERIOD_DAY, DAY_PERIOD_DAY, DAY_PERIOD_EVENING,
        DAY_PERIOD_EVENING, DAY_PERIOD_NIGHT, DAY_PERIOD_NIGHT, DAY_PERIOD_NIGHT,
    },
    {
        DAY_PERIOD_MIDNIGHT, DAY_PERIOD_MIDNIGHT, DAY_PERIOD_MIDNIGHT, DAY_PERIOD_MIDNIGHT,
        DAY_PERIOD_MIDNIGHT, DAY_PERIOD_MIDNIGHT, DAY_PERIOD_MORNING, DAY_PERIOD_MORNING,
        DAY_PERIOD_MORNING, DAY_PERIOD_MORNING, DAY_PERIOD_DAY, DAY_PERIOD_DAY,
        DAY_PERIOD_DAY, DAY_PERIOD_DAY, DAY_PERIOD_DAY, DAY_PERIOD_DAY,
        DAY_PERIOD_DAY, DAY_PERIOD_EVENING, DAY_PERIOD_EVENING, DAY_PERIOD_EVENING,
        DAY_PERIOD_NIGHT, DAY_PERIOD_NIGHT, DAY_PERIOD_NIGHT, DAY_PERIOD_NIGHT,
    },
    {
        DAY_PERIOD_MIDNIGHT, DAY_PERIOD_MIDNIGHT, DAY_PERIOD_MIDNIGHT, DAY_PERIOD_MIDNIGHT,
        DAY_PERIOD_MIDNIGHT, DAY_PERIOD_MIDNIGHT, DAY_PERIOD_MIDNIGHT, DAY_PERIOD_MORNING,
        DAY_PERIOD_MORNING, DAY_PERIOD_MORNING, DAY_PERIOD_MORNING, DAY_PERIOD_DAY,
        DAY_PERIOD_DAY, DAY_PERIOD_DAY, DAY_PERIOD_DAY, DAY_PERIOD_DAY,
        DAY_PERIOD_DAY, DAY_PERIOD_EVENING, DAY_PERIOD_EVENING, DAY_PERIOD_NIGHT,
        DAY_PERIOD_NIGHT, DAY_PERIOD_NIGHT, DAY_PERIOD_NIGHT, DAY_PERIOD_NIGHT,
    },
};

u16 GetDayPeriod(int season, u32 hour) {
    return sDayPart[season][hour];
}

StringBuf *copyTrainerNameToNewStringBuffer(const u16 *name, u32 heapId) {
    // A trainer's name, up to seven characters and the terminator
    StringBuf *stringBuffer = GFL_StringBufCreate(8, heapId);

    GFL_StringBufCopyString(stringBuffer, name, 8);
    return stringBuffer;
}

// GFL_RandomLC's generator, and the seed buildSeed gives the battle
static MATHRandContext32 sLCRandom;
static BOOL sRandomSeeded;
static u32 sBattleSeed;

void Gen5Shim_SeedRandom(u32 seed) {
    GFL_RandomUpdateMT(seed);
    MATH_InitRand32(&sLCRandom, seed);
    sBattleSeed = seed;
    sRandomSeeded = TRUE;
}

static void EnsureRandomSeeded(void) {
    if (!sRandomSeeded) {
        u32 seed = HGBridge_Random32();

        GFL_RandomUpdateMT(seed);
        MATH_InitRand32(&sLCRandom, seed);
        sRandomSeeded = TRUE;
    }
}

u32 GFL_RandomLC(u32 max) {
    EnsureRandomSeeded();
    return MATH_Rand32(&sLCRandom, max);
}

// Black 2 hashes the system's entropy into the battle's seed. Here it is the seed given to Gen5Shim_SeedRandom, which
// a battle uses once, or else one of HeartGold's random numbers
void buildSeed(MATHRandContext32 *context) {
    u32 seed;

    if (sBattleSeed != 0) {
        seed = sBattleSeed;
        sBattleSeed = 0;
    } else {
        seed = HGBridge_Random32();
    }
    MATH_InitRand32(context, seed);
}

// pokebw2's gfl/task/task_proc_system.c
void *GFL_ProcInitSubsystem(GameProc *proc, u32 size, HeapID heapId) {
    void *work = GFL_HeapAllocate(heapId, size, FALSE, __FILE__, __LINE__);

    proc->work = work;
    return work;
}

void GFL_ProcReleaseSubsystem(GameProc *proc) {
    GFL_HeapFree(proc->work);
    proc->work = NULL;
}
