#ifndef POKEHEARTGOLD_BATTLE_GEN5_COMPAT_TYPES_H
#define POKEHEARTGOLD_BATTLE_GEN5_COMPAT_TYPES_H

// Stands in for pokebw2's types.h in the code ported from it (see common.mk): the same types, from NitroSDK's own
// header, so that they agree with HeartGold's libraries.

#include <nitro/types.h>

// An address held as an integer
typedef u32 uptr;

#ifndef NELEMS
#define NELEMS(array) (sizeof(array) / sizeof((array)[0]))
#endif

#ifndef ATTRIBUTE_ALIGN
#define ATTRIBUTE_ALIGN(num) __attribute__((aligned(num)))
#endif

#endif // POKEHEARTGOLD_BATTLE_GEN5_COMPAT_TYPES_H
