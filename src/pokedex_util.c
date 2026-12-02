#include "pokedex_util.h"

#include "global.h"

#include "pokemon.h"

BOOL SaveArray_IsNatDexEnabled(SaveData *saveData) {
    return Pokedex_IsNatDexEnabled(Save_Pokedex_Get(saveData));
}

BOOL Pokedex_IsNatDexEnabled(const Pokedex *pokedex) {
    return Pokedex_GetNatDexFlag(pokedex) == TRUE;
}

u32 Pokedex_ConvertToCurrentDexNo(BOOL natDexFlag, u32 species) {
    if (natDexFlag == FALSE) {
        return SpeciesToJohtoDexNo((u16)species);
    }
    return species;
}

#if EXPANDED_SPECIES
#include "data/species_national_dex_numbers.h"

u32 Pokedex_ConvertToShownDexNo(BOOL natDexFlag, u32 species) {
    if (natDexFlag == FALSE) {
        return SpeciesToJohtoDexNo((u16)species);
    }
#if SPECIES_RENUMBERED_COUNT
    if (species >= SPECIES_FIRST_RENUMBERED && species <= MAX_SPECIES) {
        return sNationalDexNumbers[species - SPECIES_FIRST_RENUMBERED];
    }
#endif
    return species;
}
#endif
