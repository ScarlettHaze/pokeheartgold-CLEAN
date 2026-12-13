#ifndef POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NITRO_MATH_H
#define POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NITRO_MATH_H

// NitroSDK's math module for the code ported from pokebw2: HeartGold's partial headers, plus the inline parts that
// they leave out (from pokebw2's lib/nitro/include/nitro/math.h).

#include <nitro/math/crc.h>
#include <nitro/math/dgt.h>

#ifndef MATH_ABS
#define MATH_ABS(a) (((a) < 0) ? -(a) : (a))
#endif
#ifndef MATH_CLAMP
#define MATH_CLAMP(x, low, high) (((x) > (high)) ? (high) : (((x) < (low)) ? (low) : (x)))
#endif
#ifndef MATH_MAX
#define MATH_MAX(a, b) (((a) >= (b)) ? (a) : (b))
#endif
#ifndef MATH_MIN
#define MATH_MIN(a, b) (((a) <= (b)) ? (a) : (b))
#endif
#ifndef MATH_ROUNDUP
#define MATH_ROUNDUP(x, base) (((x) + ((base) - 1)) & ~((base) - 1))
#define MATH_ROUNDDOWN(x, base) ((x) & ~((base) - 1))
#define MATH_ROUNDUP32(x) MATH_ROUNDUP(x, 32)
#define MATH_ROUNDDOWN32(x) MATH_ROUNDDOWN(x, 32)
#endif

// NitroSDK's linear congruential random numbers, inline in the SDK
typedef struct {
    u64 x;
    u64 mul;
    u64 add;
} MATHRandContext32;

static inline void MATH_InitRand32(MATHRandContext32 *context, u64 seed) {
    context->x = seed;
    context->mul = (1566083941LL << 32) + 1812433253LL;
    context->add = 2531011;
}

// A random number below max, or any 32-bit number when max is 0
static inline u32 MATH_Rand32(MATHRandContext32 *context, u32 max) {
    context->x = context->mul * context->x + context->add;
    if (max == 0) {
        return (u32)(context->x >> 32);
    } else {
        return (u32)(((context->x >> 32) * max) >> 32);
    }
}

#endif // POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NITRO_MATH_H
