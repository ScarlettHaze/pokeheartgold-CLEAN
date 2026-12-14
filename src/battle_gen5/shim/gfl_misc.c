// Black 2's strings, random numbers, standard functions, input and clock, for the battle's rules. The random numbers,
// the memory compare and the day periods are Black 2's own code and data (pokebw2's gfl/gfl_gf_standard.c and
// system/game/game_rtc.c).
#include "types.h"
#include "gen5_shim.h"
#include "gfl/gfl_gf_standard.h"
#include "gfl/gfl_random.h"
#include "gfl/input/input_key.h"
#include "gfl/input/input_touch_panel.h"
#include "gfl/task/task_proc_system.h"
#include "gfl/text/text_string_buffer.h"
#include "gen5_headless.h"
#include "hg_bridge.h"
#include "system/game/game_rtc.h"

// A StringBuf is HeartGold's String: nicknames come from HeartGold's Pokémon as one (pml_pokemon.c). Its characters
// are HeartGold's until the text is ported (stage 3).
StringBuf *GFL_StringBufCreate(u32 size, HeapID heapId) {
    return HGBridge_StringNew(size, Gen5Shim_MapHeap(heapId));
}

void GFL_StringBufFree(StringBuf *stringBuffer) {
    HGBridge_StringFree(stringBuffer);
}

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

BOOL GFL_HIDIsTouchPressed(void) {
    return HGBridge_IsTouchNew();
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

StringBuf *GFL_StringBufClone(const StringBuf *stringBuffer, HeapID heapId) {
    return HGBridge_StringDup(stringBuffer, Gen5Shim_MapHeap(heapId));
}

const u16 *GFL_StringBufGetStringPtr(const StringBuf *stringBuffer) {
    return HGBridge_StringChars(stringBuffer);
}

u16 GFL_StringBufGetTerminator(void) {
    return 0xffff;
}

u32 GFL_StringBufGetCharCount(const StringBuf *stringBuffer) {
    return HGBridge_StringLength(stringBuffer);
}

void GFL_StringBufCopyString(StringBuf *dest, const u16 *str, u32 length) {
    HGBridge_StringSetChars(dest, str, length);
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
