// Black 2's Pokémon and parties (pml/pml_pokemon_party.h) on HeartGold's: a PartyPkm is HeartGold's Pokemon and a
// PokemonParty HeartGold's Party. The battle only handles them through these functions, never by their layout.
// Fields map to HeartGold's; what HeartGold doesn't store comes from Black 2's data or a default. The computations
// (Hidden Power, natures, experience, personal data) are Black 2's, from pokebw2's pml/pml_pokemon_tool.c.
#include "types.h"
#include "constants/arc.h"
#include "constants/pokemon.h"
#include "constants/types.h"
#include "gfl/archive/archive_arc_tool.h"
#include "gen5_shim.h"
#include "gfl/gfl_gf_standard.h"
#include "gfl/text/text_string_buffer.h"
#include "hg_bridge.h"
#include "nitro/mi.h"
#include "pml/pml_pokemon_party.h"
#include "pml/pml_pokemon_friendship.h"
#include "pml/pml_pokemon_personal.h"

#define NATURE_COUNT 25
#define FLAVOR_COUNT 5
#define GROWTH_TABLE_SIZE 101
#define NO_FIELD 0xFFFFFFFF

// Below PKM_PARAM_IS_EGG both games number their fields the same
typedef char CheckSameNumbering[(PKM_PARAM_IS_EGG == HGB_MON_IS_EGG && PKM_PARAM_MOVE1 == 54 &&
                                 PKM_PARAM_IV_HP == 70) ? 1 : -1];

// HeartGold's field for each of Black 2's above PKM_PARAM_IS_EGG, or NO_FIELD where HeartGold has none
static u32 MapField(u32 field) {
    if (field <= PKM_PARAM_IS_EGG) {
        return field;
    }
    // Black 2's Hoenn and Sinnoh contest ribbons, then Sinnoh's super contest ribbons, follow the same order as
    // HeartGold's
    if (field >= PKM_PARAM_RIBBON_G3_COOL && field < PKM_PARAM_FATEFUL_ENCOUNTER) {
        return HGB_MON_COOL_RIBBON + (field - PKM_PARAM_RIBBON_G3_COOL);
    }
    if (field >= PKM_PARAM_RIBBON_G4_COOL && field < PKM_PARAM_OT_NAME) {
        return HGB_MON_SUPER_COOL_RIBBON + (field - PKM_PARAM_RIBBON_G4_COOL);
    }
    if (field >= PKM_PARAM_EGG_YEAR && field <= PKM_PARAM_MET_DAY) {
        return HGB_MON_EGG_YEAR + (field - PKM_PARAM_EGG_YEAR);
    }
    if (field >= PKM_PARAM_ATTACK && field <= PKM_PARAM_SP_DEFENSE) {
        return HGB_MON_ATK + (field - PKM_PARAM_ATTACK);
    }
    switch (field) {
    case PKM_PARAM_FATEFUL_ENCOUNTER:
        return HGB_MON_FATEFUL_ENCOUNTER;
    case PKM_PARAM_SEX:
        return HGB_MON_GENDER;
    case PKM_PARAM_FORM:
        return HGB_MON_FORM;
    case PKM_PARAM_NICKNAME:
        return HGB_MON_NICKNAME_STRING;
    case PKM_PARAM_NICKNAME_RAW:
        return HGB_MON_NICKNAME;
    case PKM_PARAM_IS_NICKNAMED:
        return HGB_MON_HAS_NICKNAME;
    case PKM_PARAM_ORIGIN_GAME:
        return HGB_MON_MET_GAME;
    case PKM_PARAM_OT_NAME:
        return HGB_MON_OT_NAME_STRING;
    case PKM_PARAM_OT_NAME_RAW:
        return HGB_MON_OT_NAME;
    case PKM_PARAM_EGG_LOCATION:
        return HGB_MON_EGG_LOCATION;
    case PKM_PARAM_MET_LOCATION:
        return HGB_MON_MET_LOCATION;
    case PKM_PARAM_POKERUS:
        return HGB_MON_POKERUS;
    case PKM_PARAM_POKEBALL:
        return HGB_MON_POKEBALL;
    case PKM_PARAM_MET_LEVEL:
        return HGB_MON_MET_LEVEL;
    case PKM_PARAM_OT_GENDER:
        return HGB_MON_OT_GENDER;
    case PKM_PARAM_GROUND_TILE:
        return HGB_MON_MET_TERRAIN;
    case PKM_PARAM_STATUS:
        return HGB_MON_STATUS;
    case PKM_PARAM_LEVEL:
        return HGB_MON_LEVEL;
    case PKM_PARAM_CAPSULE_INDEX:
        return HGB_MON_BALL_CAPSULE_ID;
    case PKM_PARAM_HP:
        return HGB_MON_HP;
    case PKM_PARAM_MAX_HP:
        return HGB_MON_MAX_HP;
    case PKM_PARAM_MAIL:
        return HGB_MON_MAIL;
    case PKM_PARAM_SPECIES_VALID:
        return HGB_MON_SPECIES_EXISTS;
    case PKM_PARAM_EGG_OR_BAD_EGG:
        return HGB_MON_SANITY_IS_EGG;
    case PKM_PARAM_LEGAL_SPECIES:
        return HGB_MON_SPECIES_OR_EGG;
    case PKM_PARAM_IVS_ALL:
        return HGB_MON_COMBINED_IVS;
    case PKM_PARAM_SHOW_SEX:
        return HGB_MON_NO_PRINT_GENDER;
    case PKM_PARAM_NICKNAME_KEEP_FLAG:
        return HGB_MON_NICKNAME_STRING_AND_FLAG;
    }
    return NO_FIELD;
}

// The fields whose value PokemonParty_SetParam passes as a pointer
static BOOL IsPointerField(u32 field) {
    return field == PKM_PARAM_NICKNAME || field == PKM_PARAM_NICKNAME_RAW || field == PKM_PARAM_OT_NAME ||
           field == PKM_PARAM_OT_NAME_RAW || field == PKM_PARAM_MAIL || field == PKM_PARAM_NICKNAME_KEEP_FLAG;
}

// Names: HeartGold keeps them in its own characters and Black 2's text is Unicode, so they are converted on their way
// through. The fields without _RAW are a StringBuf, the others an array of NAME_CHARS characters
#define NAME_CHARS 11 // A nickname's ten and the terminator; an OT name is shorter

static BOOL IsNameField(u32 param) {
    return param == PKM_PARAM_NICKNAME || param == PKM_PARAM_NICKNAME_RAW || param == PKM_PARAM_OT_NAME ||
           param == PKM_PARAM_OT_NAME_RAW || param == PKM_PARAM_NICKNAME_KEEP_FLAG;
}

static BOOL IsOTName(u32 param) {
    return param == PKM_PARAM_OT_NAME || param == PKM_PARAM_OT_NAME_RAW;
}

static BOOL IsRawName(u32 param) {
    return param == PKM_PARAM_NICKNAME_RAW || param == PKM_PARAM_OT_NAME_RAW;
}

// Reads a field of HeartGold's Pokémon: the party one (HGBridge_MonGet) or its boxed part (HGBridge_BoxMonGet)
typedef u32 (*MonGetter)(void *mon, u32 field, void *buffer);

static u32 GetName(MonGetter get, void *mon, u32 param, void *buffer) {
    u16 hg[NAME_CHARS];
    u16 unicode[NAME_CHARS];

    MI_CpuFill16(hg, 0xFFFF, sizeof(hg));
    MI_CpuFill16(unicode, 0xFFFF, sizeof(unicode));
    get(mon, IsOTName(param) ? HGB_MON_OT_NAME : HGB_MON_NICKNAME, hg);
    HGBridge_CharsToUnicode(hg, unicode, NAME_CHARS - 1);
    if (IsRawName(param)) {
        MI_CpuCopy16(unicode, buffer, sizeof(unicode));
    } else {
        // To the terminator: a StringBuf keeps its length
        GFL_StringBufLoadString(buffer, unicode);
    }
    if (param == PKM_PARAM_NICKNAME_KEEP_FLAG) {
        return get(mon, HGB_MON_HAS_NICKNAME, NULL);
    }
    return 0;
}

static void SetName(void *mon, u32 param, const void *value) {
    u16 hg[NAME_CHARS];
    const u16 *unicode = IsRawName(param) ? value : GFL_StringBufGetStringPtr(value);
    u32 field;

    MI_CpuFill16(hg, 0xFFFF, sizeof(hg));
    HGBridge_CharsFromUnicode(unicode, hg, NAME_CHARS - 1);
    if (IsOTName(param)) {
        field = HGB_MON_OT_NAME;
    } else if (param == PKM_PARAM_NICKNAME_KEEP_FLAG) {
        // Sets whether it is nicknamed too, by comparing it with the species' name
        field = HGB_MON_NICKNAME_FLAT_COMPARE;
    } else {
        field = HGB_MON_NICKNAME;
    }
    HGBridge_MonSet(mon, field, hg);
}

// Personal data: the species read last
static struct {
    u16 species;
    u16 form;
    BOOL valid;
} sPersonalCacheKey;
static PersonalData sPersonalCache;

static PersonalData *LoadPersonal(u16 species, u16 form) {
    if (!sPersonalCacheKey.valid || species != sPersonalCacheKey.species || form != sPersonalCacheKey.form) {
        sPersonalCacheKey.species = species;
        sPersonalCacheKey.form = form;
        sPersonalCacheKey.valid = TRUE;
        PML_PersonalFetchBW2(species, form, &sPersonalCache);
    }
    return &sPersonalCache;
}

void PML_PersonalInit(HeapID heapId) {
    PML_PersonalArcInit(heapId);
    sPersonalCacheKey.valid = FALSE;
}

u32 PML_PersonalGetParamSingle(u16 species, u16 form, u32 param) {
    return PML_PersonalGetParam(LoadPersonal(species, form), param);
}

static u32 GetParam(MonGetter get, void *mon, u32 param, void *buffer) {
    u32 field;

    switch (param) {
    case PKM_PARAM_NATURE:
        return get(mon, PKM_PARAM_PID, NULL) % NATURE_COUNT;
    case PKM_PARAM_HIDDEN_ABILITY: // GEN5 PORT: HeartGold's Pokémon have no flag for it yet
    case PKM_PARAM_N_POKEMON:
    case PKM_PARAM_POKESTAR_FAME:
    case PKM_PARAM_SPARE_WORD:
    case PKM_PARAM_SPARE_BYTE:
    case PKM_PARAM_ENCOUNTER_TYPE:
        return 0;
    case PKM_PARAM_TYPE1:
    case PKM_PARAM_TYPE2: {
        // Black 2's types, from its personal data
        u16 species = get(mon, PKM_PARAM_SPECIES, NULL);
        u16 form = get(mon, HGB_MON_FORM, NULL);

        return PML_PersonalGetParamSingle(species, form, param == PKM_PARAM_TYPE1 ? PERSONAL_TYPE_1 : PERSONAL_TYPE_2);
    }
    }
    if (IsNameField(param)) {
        return GetName(get, mon, param, buffer);
    }
    field = MapField(param);
    if (field == NO_FIELD) {
        GFL_DebugAssertFail("pml_pokemon.c", __LINE__, "no such field in HeartGold");
        return 0;
    }
    return get(mon, field, buffer);
}

u32 PokemonParty_GetParam(const PartyPkm *pkm, PkmField param, void *buffer) {
    return GetParam(HGBridge_MonGet, (void *)pkm, param, buffer);
}

// Boxed Pokémon: a BoxPkm here is HeartGold's BoxPokemon, the first part of its Pokemon as in Black 2
u32 PML_PkmGetParam(BoxPkm *pkm, u32 param, void *buffer) {
    return GetParam(HGBridge_BoxMonGet, pkm, param, buffer);
}

BoxPkm *PokemonParty_ToBoxPkm(PartyPkm *pkm) {
    return HGBridge_MonToBoxMon(pkm);
}

BOOL PokemonParty_IsRare(PartyPkm *pkm) {
    return HGBridge_BoxMonIsShiny(HGBridge_MonToBoxMon(pkm));
}

u32 getExpForPkm_Wrapper(PartyPkm *pkm) {
    return HGBridge_MonGetLevelStartExp(pkm);
}

BOOL PML_PkmDecrypt(BoxPkm *pkm) {
    return HGBridge_BoxMonLock(pkm);
}

BOOL PML_PkmReEncrypt(BoxPkm *pkm, BOOL wasEncrypted) {
    return HGBridge_BoxMonUnlock(pkm, wasEncrypted);
}

BOOL PML_PkmIsRare(BoxPkm *pkm) {
    return HGBridge_BoxMonIsShiny(pkm);
}

void PokemonParty_SetParam(PartyPkm *pkm, PkmField param, u32 value) {
    u32 field;

    if (IsNameField(param)) {
        SetName(pkm, param, (const void *)value);
        return;
    }
    field = MapField(param);

    if (field == NO_FIELD) {
        // Black 2's fields that HeartGold doesn't keep: the nature follows the PID, and the rest has no use here
        return;
    }
    if (IsPointerField(param)) {
        HGBridge_MonSet(pkm, field, (const void *)value);
    } else {
        HGBridge_MonSet(pkm, field, &value);
    }
}

u32 GetStatusCond(PartyPkm *pkm) {
    return PokemonParty_GetParam(pkm, (PkmField)PKM_PARAM_STATUS, NULL);
}

void PokemonParty_SetStatusCond(PartyPkm *pkm, u32 status) {
    PokemonParty_SetParam(pkm, (PkmField)PKM_PARAM_STATUS, status);
}

u8 PokemonParty_GetSex(PartyPkm *pkm) {
    return HGBridge_MonGetGender(pkm);
}

void PokemonParty_SetMove(PartyPkm *pkm, u16 move, u8 slot) {
    HGBridge_MonSetMove(pkm, move, slot);
}

void PokemonParty_RecalcStats(PartyPkm *pkm) {
    HGBridge_MonRecalcStats(pkm);
}

BOOL PokemonParty_DecryptPkm(PartyPkm *pkm) {
    return HGBridge_MonLock(pkm);
}

BOOL PokemonParty_EncryptPkm(PartyPkm *pkm, BOOL wasEncrypted) {
    return HGBridge_MonUnlock(pkm, wasEncrypted);
}

BOOL PokemonParty_ChangeForme(PartyPkm *pkm, u16 forme) {
    u32 form = forme;

    if (PokemonParty_GetParam(pkm, (PkmField)PKM_PARAM_FORM, NULL) == form) {
        return FALSE;
    }
    PokemonParty_SetParam(pkm, (PkmField)PKM_PARAM_FORM, form);
    PokemonParty_RecalcStats(pkm);
    return TRUE;
}

PartyPkm *PokemonParty_GetPkm(PokemonParty *party, u32 index) {
    return HGBridge_PartyGetMon(party, index);
}

int PokemonParty_GetPkmCount(PokemonParty *party) {
    return (int)HGBridge_PartyGetCount(party);
}

// The types of Hidden Power, by the value its IVs give
static const u8 sHiddenPowerTypes[16] = {
    TYPE_FIGHTING, TYPE_FLYING, TYPE_POISON, TYPE_GROUND,   TYPE_ROCK,    TYPE_BUG, TYPE_GHOST,  TYPE_STEEL,
    TYPE_FIRE,     TYPE_WATER,  TYPE_GRASS,  TYPE_ELECTRIC, TYPE_PSYCHIC, TYPE_ICE, TYPE_DRAGON, TYPE_DARK,
};

static const PkmField sIVFields[] = {
    (PkmField)PKM_PARAM_IV_HP,        (PkmField)PKM_PARAM_IV_ATTACK,   (PkmField)PKM_PARAM_IV_DEFENSE,
    (PkmField)PKM_PARAM_IV_SPEED,     (PkmField)PKM_PARAM_IV_SP_ATTACK, (PkmField)PKM_PARAM_IV_SP_DEFENSE,
};

u8 getHiddenPowerType(PartyPkm *pkm) {
    u32 value = 0;
    u32 i;

    for (i = 0; i < NELEMS(sIVFields); i++) {
        if (PokemonParty_GetParam(pkm, sIVFields[i], NULL) & 1) {
            value += 1 << i;
        }
    }
    value = value * 15 / 63;
    while (value > NELEMS(sHiddenPowerTypes)) {
        value -= NELEMS(sHiddenPowerTypes);
    }
    return sHiddenPowerTypes[value];
}

u32 getHiddenPowerBasePwr(PartyPkm *pkm) {
    u32 value = 0;
    u32 i;

    for (i = 0; i < NELEMS(sIVFields); i++) {
        if ((PokemonParty_GetParam(pkm, sIVFields[i], NULL) & 3) > 1) {
            value += 1 << i;
        }
    }
    return value * 40 / 63 + 30;
}

// Whether each nature likes (1) or dislikes (-1) a flavor: spicy, dry, sweet, bitter and sour, which go with attack,
// special attack, speed, special defense and defense
static const s8 sStatNatureAdjust[NATURE_COUNT][FLAVOR_COUNT] = {
    { 0, 0, 0, 0, 0 },  { 1, 0, 0, 0, -1 }, { 1, 0, -1, 0, 0 }, { 1, -1, 0, 0, 0 }, { 1, 0, 0, -1, 0 },
    { -1, 0, 0, 0, 1 }, { 0, 0, 0, 0, 0 },  { 0, 0, -1, 0, 1 }, { 0, -1, 0, 0, 1 }, { 0, 0, 0, -1, 1 },
    { -1, 0, 1, 0, 0 }, { 0, 0, 1, 0, -1 }, { 0, 0, 0, 0, 0 },  { 0, -1, 1, 0, 0 }, { 0, 0, 1, -1, 0 },
    { -1, 1, 0, 0, 0 }, { 0, 1, 0, 0, -1 }, { 0, 1, -1, 0, 0 }, { 0, 0, 0, 0, 0 },  { 0, 1, 0, -1, 0 },
    { -1, 0, 0, 1, 0 }, { 0, 0, 0, 1, -1 }, { 0, 0, -1, 1, 0 }, { 0, -1, 0, 1, 0 }, { 0, 0, 0, 0, 0 },
};

s8 doesNatureAffectStat(PartyPkm *pkm, u32 stat) {
    return sStatNatureAdjust[PokemonParty_GetParam(pkm, (PkmField)PKM_PARAM_NATURE, NULL)][stat];
}

static u32 sGrowTable[GROWTH_TABLE_SIZE];

u32 PML_UtilGetPkmLvExp(u16 species, u16 form, u16 level) {
    GFL_ArcSystemRead(sGrowTable, ARCID_GROWTBL, PML_PersonalGetParamSingle(species, form, PERSONAL_GROWTH_RATE));
    return sGrowTable[level];
}

// Parties: HeartGold's Party
PokemonParty *PokemonParty_Create(HeapID heapId) {
    return HGBridge_PartyNew(Gen5Shim_MapHeap(heapId));
}

void PokemonParty_Init(PokemonParty *party) {
    HGBridge_PartyInit(party);
}

void PokemonParty_Copy(const PokemonParty *src, PokemonParty *dest) {
    HGBridge_PartyCopy(src, dest);
}

BOOL PokemonParty_AddPkm(PokemonParty *party, PartyPkm *pkm) {
    return HGBridge_PartyAddMon(party, pkm);
}

u32 PokemonParty_GetSaveDataSize(void) {
    return HGBridge_PartySizeof();
}

// A Pokémon with random IVs and personality
PartyPkm *PokemonParty_NewTempPkm(u16 species, u16 level, u64 trainerId, HeapID heapId) {
    PartyPkm *pkm = HGBridge_MonNew(Gen5Shim_MapHeap(heapId));

    HGBridge_MonCreate(pkm, species, level, 32, FALSE, 0, (u32)trainerId);
    return pkm;
}

// The next move the Pokémon learns at its level, from *index: the move, LEARN_MOVE_NO_SLOT with it when the Pokémon
// knows four, or 0 when none is left. HeartGold's learnsets until Gen V's (docs/bw2_battle_port, Decisions)
u16 PokemonParty_LearnNextLevelMove(PartyPkm *pkm, u32 *index, HeapID heapId) {
    int i = *index;
    u16 move;
    u32 result;

    do {
        result = HGBridge_MonLearnLevelUpMove(pkm, &i, &move);
    } while (result == HGB_MOVE_APPEND_KNOWN);
    *index = i;
    if (result == HGB_MOVE_APPEND_FULL) {
        return move | LEARN_MOVE_NO_SLOT;
    }
    return result;
}

// Friendship: Black 2's reasons, as HeartGold's events. HeartGold changes friendship for items used in battle when it
// uses them, so the battle does not
void FriendshipManagerCalculation(PartyPkm *pkm, u32 reason, u16 zoneId, u16 heapId) {
    switch (reason) {
    case FRIENDSHIP_REASON_LEVEL_UP:
        HGBridge_MonFriendship(pkm, HGB_FRIENDSHIP_EVENT_GROW_LEVEL, zoneId);
        break;
    case FRIENDSHIP_REASON_FAINT:
        HGBridge_MonFriendship(pkm, HGB_FRIENDSHIP_EVENT_FAINT_SMALL, zoneId);
        break;
    case FRIENDSHIP_REASON_FAINT_LEVEL_GAP:
        HGBridge_MonFriendship(pkm, HGB_FRIENDSHIP_EVENT_FAINT_LARGE, zoneId);
        break;
    }
}

void FriendshipManagerCalculationItem(PartyPkm *pkm, u16 item, u16 zoneId, HeapID heapId) {
}

void FriendshipManagerCalculationParty(PokemonParty *party, u16 zoneId, HeapID heapId) {
}

// Pokéstar Studios: Black 2's only
int PML_GetPokestarFameLevel(u8 fame) {
    return 0;
}
