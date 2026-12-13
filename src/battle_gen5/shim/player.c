// Black 2's player data that the battle's rules read. The setup adapter (stage 4) fills Black 2's PlayerInfo from
// HeartGold's, with the name in HeartGold's characters, as HeartGold's Pokémon keep their OT's.
#include "types.h"
#include "constants/pokemon.h"
#include "pml/pml_pokemon_party.h"
#include "system/player/player_my_status.h"

#define NAME_LENGTH 8
#define NAME_END 0xFFFF // HeartGold's

u8 TrainerInfo_GetRegion(PlayerInfo *info) {
    return info->region;
}

// Whether the player is the Pokémon's original trainer: the same ID, gender and name
BOOL IsTrainerOT(PartyPkm *pkm, PlayerInfo *player) {
    u16 name[NAME_LENGTH];
    u32 i;

    if (PokemonParty_GetParam(pkm, (PkmField)PKM_PARAM_ID, NULL) != player->id) {
        return FALSE;
    }
    if (PokemonParty_GetParam(pkm, (PkmField)PKM_PARAM_OT_GENDER, NULL) != player->gender) {
        return FALSE;
    }
    PokemonParty_GetParam(pkm, (PkmField)PKM_PARAM_OT_NAME_RAW, name);
    for (i = 0; i < NAME_LENGTH; i++) {
        if (name[i] != player->name[i]) {
            return FALSE;
        }
        if (name[i] == NAME_END) {
            break;
        }
    }
    return TRUE;
}
