#include "poketool/pokefoot/pokefoot.naix"

#include "constants/species.h"

#include "filesystem.h"

NarcId Pokefoot_GetNarcId(void);
int Pokefoot_GetCharFileId(int species);
int Pokefoot_GetPlttFileId(void);

NarcId Pokefoot_GetNarcId(void) {
    return NARC_poketool_pokefoot_pokefoot;
}

int Pokefoot_GetCharFileId(int species) {
#if EXPANDED_SPECIES
    // The species after Arceus have no footprint: the blank one follows Arceus's.
    if (species > SPECIES_ARCEUS) {
        species = SPECIES_ARCEUS + 1;
    }
#endif
    return species + NARC_pokefoot_pokefoot_00000003_NCGR_lz;
}

int Pokefoot_GetPlttFileId(void) {
    return NARC_pokefoot_pokefoot_00000000_NCLR;
}
