#ifndef POKEHEARTGOLD_POKEDEX_UTIL_H
#define POKEHEARTGOLD_POKEDEX_UTIL_H

#include "expansion_config.h"
#include "pokedex.h"
#include "save.h"

BOOL Pokedex_IsNatDexEnabled(const Pokedex *pokedex);
BOOL SaveArray_IsNatDexEnabled(SaveData *saveData);
u32 Pokedex_ConvertToCurrentDexNo(BOOL natDexFlag, u32 species);
#if EXPANDED_SPECIES
// The number to show: Pokedex_ConvertToCurrentDexNo is also the position in the list, which for the species after
// #818 isn't their National Dex number.
u32 Pokedex_ConvertToShownDexNo(BOOL natDexFlag, u32 species);
// How many digits to print a shown number with: the numbers from #1000 on have four.
#define DEX_NO_DIGITS(dexNo) ((dexNo) >= 1000 ? 4 : 3)
#else
#define Pokedex_ConvertToShownDexNo Pokedex_ConvertToCurrentDexNo
#define DEX_NO_DIGITS(dexNo)        3
#endif

#endif // POKEHEARTGOLD_POKEDEX_UTIL_H
