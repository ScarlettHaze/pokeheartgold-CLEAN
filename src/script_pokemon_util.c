#include "script_pokemon_util.h"

#include "global.h"

#include "constants/battle.h"
#include "constants/field_poison.h"
#include "constants/items.h"
#include "constants/moves.h"
#include "constants/species.h"

#include "get_egg.h"
#include "math_util.h"
#include "party.h"
#include "pokemon_mood.h"
#include "render_animation.h"
#include "update_dex_received.h"

static BOOL MonNotFaintedOrEgg(Pokemon *mon) {
    if (GetMonData(mon, MON_DATA_HP, NULL) == 0) {
        return FALSE;
    }
    return !GetMonData(mon, MON_DATA_IS_EGG, NULL);
}

BOOL GiveMon(enum HeapID heapID, SaveData *saveData, int species, int level, int form, u8 ability, u16 heldItem, int ball, int encounterType) {
    Party *party;
    Pokemon *mon;
    PlayerProfile *profile;
    u32 heldItemValue;
    BOOL result;

    profile = Save_PlayerData_GetProfile(saveData);
    party = SaveArray_Party_Get(saveData);
    {
        mon = AllocMonZeroed(heapID);
        ZeroMonData(mon);
#if SHINY_CHANCE
        if (ShinyChance_Roll()) {
            ShinyChance_SeedShinyPersonality(PlayerProfile_GetTrainerID(profile));
        }
#endif
        CreateMon(mon, species, level, 32, FALSE, 0, 0, 0);
        MonSetCatchData(mon, profile, ITEM_POKE_BALL, ball, encounterType, heapID);
        heldItemValue = heldItem;
        SetMonData(mon, MON_DATA_HELD_ITEM, &heldItemValue);
        SetMonData(mon, MON_DATA_FORM, &form);
        if (ability != 0) {
            SetMonData(mon, MON_DATA_ABILITY, &ability);
        }
        result = Party_AddMon(party, mon);
        if (result) {
            UpdatePokedexWithReceivedSpecies(saveData, mon);
        }
        Heap_Free(mon);
    }
    return result;
}

BOOL GiveEgg(enum HeapID heapID, SaveData *saveData, int species, u8 metLocation, MapsecType mapsecType, int maploc) {
#pragma unused(heapID)
    PlayerProfile *profile;
    Party *party;
    Pokemon *mon;
    BOOL result;

    profile = Save_PlayerData_GetProfile(saveData);
    party = SaveArray_Party_Get(saveData);
    mon = AllocMonZeroed(HEAP_ID_FIELD3);
    ZeroMonData(mon);
    SetEggStats(mon, species, metLocation, profile, 4, Mapsec_FromTypeAndIndex(mapsecType, maploc));
    result = Party_AddMon(party, mon);
    Heap_Free(mon);
    return result;
}

void PartyMonSetMoveInSlot(Party *party, int mon_slot, int move_slot, u16 moveId) {
    MonSetMoveInSlot_ResetPpUp(Party_GetMonByIndex(party, mon_slot), moveId, move_slot);
}

#if HM_HELPERS
// HM_HELPERS (expansion_config.h): who comes to help with each field move. Gen 1-2 Pokémon that can learn it, without
// legendaries, mythicals and starters.
static const u16 sHMHelpersCut[] = { // Cut
    SPECIES_BEEDRILL, SPECIES_RATTATA, SPECIES_RATICATE, SPECIES_SANDSHREW, SPECIES_SANDSLASH, SPECIES_NIDORAN_F,
    SPECIES_NIDORINA, SPECIES_NIDOQUEEN, SPECIES_NIDORAN_M, SPECIES_NIDORINO, SPECIES_NIDOKING, SPECIES_ODDISH,
    SPECIES_GLOOM, SPECIES_VILEPLUME, SPECIES_PARAS, SPECIES_PARASECT, SPECIES_DIGLETT, SPECIES_DUGTRIO,
    SPECIES_MEOWTH, SPECIES_PERSIAN, SPECIES_BELLSPROUT, SPECIES_WEEPINBELL, SPECIES_VICTREEBEL, SPECIES_TENTACOOL,
    SPECIES_TENTACRUEL, SPECIES_FARFETCHD, SPECIES_KRABBY, SPECIES_KINGLER, SPECIES_LICKITUNG, SPECIES_RHYDON,
    SPECIES_TANGELA, SPECIES_KANGASKHAN, SPECIES_SCYTHER, SPECIES_PINSIR, SPECIES_KABUTOPS, SPECIES_DRAGONITE,
    SPECIES_SENTRET, SPECIES_FURRET, SPECIES_BELLOSSOM, SPECIES_AIPOM, SPECIES_SUNKERN, SPECIES_SUNFLORA,
    SPECIES_ESPEON, SPECIES_UMBREON, SPECIES_GLIGAR, SPECIES_STEELIX, SPECIES_SCIZOR, SPECIES_HERACROSS,
    SPECIES_SNEASEL, SPECIES_TEDDIURSA, SPECIES_URSARING, SPECIES_SKARMORY, SPECIES_TYRANITAR,
};

static const u16 sHMHelpersRockSmash[] = { // Rock Smash
    SPECIES_BEEDRILL, SPECIES_RATTATA, SPECIES_RATICATE, SPECIES_PIKACHU, SPECIES_RAICHU, SPECIES_SANDSHREW,
    SPECIES_SANDSLASH, SPECIES_NIDORAN_F, SPECIES_NIDORINA, SPECIES_NIDOQUEEN, SPECIES_NIDORAN_M, SPECIES_NIDORINO,
    SPECIES_NIDOKING, SPECIES_CLEFAIRY, SPECIES_CLEFABLE, SPECIES_PARAS, SPECIES_PARASECT, SPECIES_DIGLETT,
    SPECIES_DUGTRIO, SPECIES_PSYDUCK, SPECIES_GOLDUCK, SPECIES_MANKEY, SPECIES_PRIMEAPE, SPECIES_GROWLITHE,
    SPECIES_ARCANINE, SPECIES_POLIWHIRL, SPECIES_POLIWRATH, SPECIES_MACHOP, SPECIES_MACHOKE, SPECIES_MACHAMP,
    SPECIES_GEODUDE, SPECIES_GRAVELER, SPECIES_GOLEM, SPECIES_SLOWBRO, SPECIES_MUK, SPECIES_GENGAR, SPECIES_ONIX,
    SPECIES_KRABBY, SPECIES_KINGLER, SPECIES_CUBONE, SPECIES_MAROWAK, SPECIES_HITMONLEE, SPECIES_HITMONCHAN,
    SPECIES_LICKITUNG, SPECIES_RHYHORN, SPECIES_RHYDON, SPECIES_CHANSEY, SPECIES_TANGELA, SPECIES_KANGASKHAN,
    SPECIES_SCYTHER, SPECIES_ELECTABUZZ, SPECIES_MAGMAR, SPECIES_PINSIR, SPECIES_TAUROS, SPECIES_GYARADOS,
    SPECIES_LAPRAS, SPECIES_VAPOREON, SPECIES_JOLTEON, SPECIES_FLAREON, SPECIES_OMANYTE, SPECIES_OMASTAR,
    SPECIES_KABUTO, SPECIES_KABUTOPS, SPECIES_AERODACTYL, SPECIES_SNORLAX, SPECIES_DRAGONITE, SPECIES_FURRET,
    SPECIES_LEDIAN, SPECIES_TOGEPI, SPECIES_TOGETIC, SPECIES_FLAAFFY, SPECIES_AMPHAROS, SPECIES_MARILL,
    SPECIES_AZUMARILL, SPECIES_SUDOWOODO, SPECIES_POLITOED, SPECIES_AIPOM, SPECIES_WOOPER, SPECIES_QUAGSIRE,
    SPECIES_SLOWKING, SPECIES_GIRAFARIG, SPECIES_PINECO, SPECIES_FORRETRESS, SPECIES_DUNSPARCE, SPECIES_GLIGAR,
    SPECIES_STEELIX, SPECIES_SNUBBULL, SPECIES_GRANBULL, SPECIES_SCIZOR, SPECIES_SHUCKLE, SPECIES_HERACROSS,
    SPECIES_SNEASEL, SPECIES_TEDDIURSA, SPECIES_URSARING, SPECIES_SLUGMA, SPECIES_MAGCARGO, SPECIES_SWINUB,
    SPECIES_PILOSWINE, SPECIES_CORSOLA, SPECIES_SKARMORY, SPECIES_HOUNDOUR, SPECIES_HOUNDOOM, SPECIES_PHANPY,
    SPECIES_DONPHAN, SPECIES_TYROGUE, SPECIES_HITMONTOP, SPECIES_ELEKID, SPECIES_MAGBY, SPECIES_MILTANK,
    SPECIES_BLISSEY, SPECIES_LARVITAR, SPECIES_PUPITAR, SPECIES_TYRANITAR,
};

static const u16 sHMHelpersStrength[] = { // Strength
    SPECIES_RATICATE, SPECIES_EKANS, SPECIES_ARBOK, SPECIES_PIKACHU, SPECIES_RAICHU, SPECIES_SANDSHREW,
    SPECIES_SANDSLASH, SPECIES_NIDORAN_F, SPECIES_NIDORINA, SPECIES_NIDOQUEEN, SPECIES_NIDORAN_M, SPECIES_NIDORINO,
    SPECIES_NIDOKING, SPECIES_CLEFAIRY, SPECIES_CLEFABLE, SPECIES_JIGGLYPUFF, SPECIES_WIGGLYTUFF, SPECIES_PSYDUCK,
    SPECIES_GOLDUCK, SPECIES_MANKEY, SPECIES_PRIMEAPE, SPECIES_GROWLITHE, SPECIES_ARCANINE, SPECIES_POLIWHIRL,
    SPECIES_POLIWRATH, SPECIES_MACHOP, SPECIES_MACHOKE, SPECIES_MACHAMP, SPECIES_GEODUDE, SPECIES_GRAVELER,
    SPECIES_GOLEM, SPECIES_PONYTA, SPECIES_RAPIDASH, SPECIES_SLOWPOKE, SPECIES_SLOWBRO, SPECIES_GRIMER, SPECIES_MUK,
    SPECIES_GENGAR, SPECIES_ONIX, SPECIES_KRABBY, SPECIES_KINGLER, SPECIES_EXEGGCUTE, SPECIES_EXEGGUTOR,
    SPECIES_CUBONE, SPECIES_MAROWAK, SPECIES_HITMONLEE, SPECIES_HITMONCHAN, SPECIES_LICKITUNG, SPECIES_RHYHORN,
    SPECIES_RHYDON, SPECIES_CHANSEY, SPECIES_KANGASKHAN, SPECIES_ELECTABUZZ, SPECIES_MAGMAR, SPECIES_PINSIR,
    SPECIES_TAUROS, SPECIES_GYARADOS, SPECIES_LAPRAS, SPECIES_VAPOREON, SPECIES_JOLTEON, SPECIES_FLAREON,
    SPECIES_AERODACTYL, SPECIES_SNORLAX, SPECIES_DRAGONITE, SPECIES_FURRET, SPECIES_LEDIAN, SPECIES_FLAAFFY,
    SPECIES_AMPHAROS, SPECIES_MARILL, SPECIES_AZUMARILL, SPECIES_SUDOWOODO, SPECIES_POLITOED, SPECIES_AIPOM,
    SPECIES_QUAGSIRE, SPECIES_SLOWKING, SPECIES_GIRAFARIG, SPECIES_PINECO, SPECIES_FORRETRESS, SPECIES_DUNSPARCE,
    SPECIES_GLIGAR, SPECIES_STEELIX, SPECIES_SNUBBULL, SPECIES_GRANBULL, SPECIES_SCIZOR, SPECIES_SHUCKLE,
    SPECIES_HERACROSS, SPECIES_SNEASEL, SPECIES_TEDDIURSA, SPECIES_URSARING, SPECIES_MAGCARGO, SPECIES_SWINUB,
    SPECIES_PILOSWINE, SPECIES_CORSOLA, SPECIES_HOUNDOOM, SPECIES_PHANPY, SPECIES_DONPHAN, SPECIES_TYROGUE,
    SPECIES_HITMONTOP, SPECIES_MILTANK, SPECIES_BLISSEY, SPECIES_TYRANITAR,
};

static const u16 sHMHelpersRockClimb[] = { // Rock Climb
    SPECIES_SANDSHREW, SPECIES_SANDSLASH, SPECIES_NIDOQUEEN, SPECIES_NIDOKING, SPECIES_GOLDUCK, SPECIES_MANKEY,
    SPECIES_PRIMEAPE, SPECIES_ARCANINE, SPECIES_POLIWRATH, SPECIES_MACHOP, SPECIES_MACHOKE, SPECIES_MACHAMP,
    SPECIES_GEODUDE, SPECIES_GRAVELER, SPECIES_GOLEM, SPECIES_ONIX, SPECIES_CUBONE, SPECIES_MAROWAK,
    SPECIES_HITMONLEE, SPECIES_HITMONCHAN, SPECIES_LICKITUNG, SPECIES_RHYHORN, SPECIES_RHYDON, SPECIES_CHANSEY,
    SPECIES_KANGASKHAN, SPECIES_ELECTABUZZ, SPECIES_MAGMAR, SPECIES_PINSIR, SPECIES_TAUROS, SPECIES_OMASTAR,
    SPECIES_KABUTOPS, SPECIES_SNORLAX, SPECIES_AMPHAROS, SPECIES_STEELIX, SPECIES_GRANBULL, SPECIES_URSARING,
    SPECIES_BLISSEY, SPECIES_TYRANITAR,
};

// If move is a field move a helper does, picks the helper and returns TRUE. Surf, Waterfall and Whirlpool use no
// random number, since the game checks for Waterfall on every frame of player input.
BOOL HMHelpers_PickHelper(u16 move) {
    const u16 *list;
    u32 count;
    switch (move) {
    case MOVE_SURF:
    case MOVE_WATERFALL:
    case MOVE_WHIRLPOOL:
        HMHelpers_SetSpecies(HM_HELPERS_SURF_SPECIES);
        return TRUE;
    case MOVE_CUT:
        list = sHMHelpersCut;
        count = NELEMS(sHMHelpersCut);
        break;
    case MOVE_ROCK_SMASH:
        list = sHMHelpersRockSmash;
        count = NELEMS(sHMHelpersRockSmash);
        break;
    case MOVE_STRENGTH:
        list = sHMHelpersStrength;
        count = NELEMS(sHMHelpersStrength);
        break;
    case MOVE_ROCK_CLIMB:
        list = sHMHelpersRockClimb;
        count = NELEMS(sHMHelpersRockClimb);
        break;
    default:
        return FALSE;
    }
    HMHelpers_SetSpecies(list[(LCRandom() * count) >> 16]);
    return TRUE;
}
#endif

int GetIdxOfFirstPartyMonWithMove(Party *party, u16 move) {
    int i;
    int n;
    Pokemon *mon;

#if HM_HELPERS
    if (HMHelpers_PickHelper(move)) {
        return HM_HELPER_SLOT;
    }
#endif
    n = Party_GetCount(party);
    for (i = 0; i < n; i++) {
        mon = Party_GetMonByIndex(party, i);
        if (GetMonData(mon, MON_DATA_IS_EGG, NULL)) {
            continue;
        }
        if (GetMonData(mon, MON_DATA_MOVE1, NULL) == move
            || GetMonData(mon, MON_DATA_MOVE2, NULL) == move
            || GetMonData(mon, MON_DATA_MOVE3, NULL) == move
            || GetMonData(mon, MON_DATA_MOVE4, NULL) == move) {
            return i;
        }
    }
    return 0xFF;
}

int CountAlivePokemon(Party *party) {
    int i;
    int n;
    int c;
    Pokemon *mon;

    n = Party_GetCount(party);
    c = 0;
    for (i = 0; i < n; i++) {
        mon = Party_GetMonByIndex(party, i);
        if (MonNotFaintedOrEgg(mon)) {
            c++;
        }
    }
    return c;
}

Pokemon *GetFirstAliveMonInParty_CrashIfNone(Party *party) {
    int i;
    int n;
    Pokemon *mon;

    n = Party_GetCount(party);
    for (i = 0; i < n; i++) {
        mon = Party_GetMonByIndex(party, i);
        if (MonNotFaintedOrEgg(mon)) {
            return mon;
        }
    }
    GF_ASSERT(FALSE);
    return NULL;
}

u8 GetIdxOfFirstAliveMonInParty_CrashIfNone(Party *party) {
    int i;
    int n;
    Pokemon *mon;

    n = Party_GetCount(party);
    for (i = 0; i < n; i++) {
        mon = Party_GetMonByIndex(party, i);
        if (MonNotFaintedOrEgg(mon)) {
            return i;
        }
    }
    GF_ASSERT(FALSE);
    return 0;
}

Pokemon *GetFirstNonEggInParty(Party *party) {
    u16 i;
    u16 n;
    Pokemon *mon;

    n = Party_GetCount(party);
    for (i = 0; i < n; i++) {
        mon = Party_GetMonByIndex(party, i);
        if (!GetMonData(mon, MON_DATA_IS_EGG, NULL)) {
            return mon;
        }
    }
    return NULL;
}

BOOL HasEnoughAlivePokemonForDoubleBattle(Party *party) {
    return CountAlivePokemon(party) >= 2;
}

// Takes 1 HP from each poisoned Pokémon, stopping at 1 HP. Returns a FIELD_POISON_* value.
int ApplyPoisonStep(Party *party, u16 location) {
    int n;
    int i;
    int n_poisoned;
    int n_survived;
    u32 hp;
    Pokemon *mon;

    n_poisoned = 0;
    n_survived = 0;
    n = Party_GetCount(party);
    for (i = 0; i < n; i++) {
        mon = Party_GetMonByIndex(party, i);
        if (!MonNotFaintedOrEgg(mon)) {
            continue;
        }
        if (!(GetMonData(mon, MON_DATA_STATUS, NULL) & (STATUS_POISON | STATUS_BAD_POISON))) {
            continue;
        }
        hp = GetMonData(mon, MON_DATA_HP, NULL);
        if (hp > 1) {
            hp--;
        }
        SetMonData(mon, MON_DATA_HP, &hp);
        if (hp == 1) {
            n_survived++;
            MonApplyFriendshipMod(mon, FRIENDSHIP_EVENT_HEAL_FIELD_PSN, location);
            ApplyMonMoodModifier(mon, MON_MOOD_MODIFIER_SURVIVED_PSN);
        }
        n_poisoned++;
    }
    if (n_survived != 0) {
        return FIELD_POISON_SURVIVE;
    } else if (n_poisoned != 0) {
        return FIELD_POISON_DAMAGE;
    } else {
        return FIELD_POISON_NONE;
    }
}

BOOL SurvivePoisoning(Pokemon *mon) {
    u32 status;
    if ((GetMonData(mon, MON_DATA_STATUS, NULL) & (STATUS_POISON | STATUS_BAD_POISON)) && GetMonData(mon, MON_DATA_HP, NULL) == 1) {
        status = 0;
        SetMonData(mon, MON_DATA_STATUS, &status);
        return TRUE;
    } else {
        return FALSE;
    }
}
