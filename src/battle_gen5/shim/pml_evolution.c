// Black 2's evolution data, which the battle reads to know whether a Pokémon can still evolve (Eviolite). From
// pokebw2's pml/pml_evolution_check.c, whose evolution checks themselves stay HeartGold's.
#include "types.h"
#include "constants/arc.h"
#include "gfl/archive/archive_arc_tool.h"
#include "pml/pml_evolution.h"
#include "pml/pml_pokemon_personal.h"

ArcTool *loadEvolutionFile(HeapID heapId) {
    return GFL_ArcSystemCreateFileHandle(ARCID_EVOLUTIONS, heapId);
}

// A field, EVOLUTION_FIELD_*, of one of a species' evolutions
BOOL getEvolutionInfoParam(ArcTool *evoFile, u16 species, u16 index, u16 field) {
    Evolution evo[EVOLUTION_COUNT];

    GFL_ArcToolRead(evoFile, species, evo);
    switch (field) {
    case EVOLUTION_FIELD_METHOD:
        return evo[index].method;
    case EVOLUTION_FIELD_PARAM:
        return evo[index].param;
    case EVOLUTION_FIELD_SPECIES:
        return evo[index].species;
    }
    return 0;
}
