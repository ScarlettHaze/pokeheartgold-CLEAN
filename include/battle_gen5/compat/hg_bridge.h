#ifndef POKEHEARTGOLD_BATTLE_GEN5_COMPAT_HG_BRIDGE_H
#define POKEHEARTGOLD_BATTLE_GEN5_COMPAT_HG_BRIDGE_H

// HeartGold's systems, for the shims that give the code ported from pokebw2 Black 2's API (src/battle_gen5/shim).
// Those files see only Black 2's headers, so they reach HeartGold through these functions, which take plain types;
// src/battle_gen5/hg implements them with HeartGold's headers, and checks the constants below against HeartGold's.

#include <nitro/types.h>

// HeartGold's heap IDs (constants/heap.h) that the battle uses
#define HGB_HEAP_DEFAULT 0
#define HGB_HEAP_APP 3 // HEAP_ID_3
#define HGB_HEAP_BATTLE 5 // HEAP_ID_BATTLE
#define HGB_HEAP_GEN5_BATTLE_VIEW 161
#define HGB_HEAP_GEN5_BATTLE_SUB 162
#define HGB_HEAP_GEN5_BATTLE_PROC 163

void *HGBridge_HeapAlloc(u32 heapId, u32 size, BOOL atEnd);
void HGBridge_HeapFree(void *ptr);
BOOL HGBridge_HeapCreate(u32 parentHeapId, u32 heapId, u32 size);
void HGBridge_HeapDestroy(u32 heapId);
u32 HGBridge_HeapGetFreeSize(u32 heapId);

// HeartGold's Pokémon fields (constants/pokemon.h, MON_DATA_*) that Black 2's map to. Below HGB_MON_IS_EGG, the
// two games number their fields the same.
#define HGB_MON_IS_EGG 76
#define HGB_MON_HAS_NICKNAME 77
#define HGB_MON_COOL_RIBBON 78
#define HGB_MON_FATEFUL_ENCOUNTER 110
#define HGB_MON_GENDER 111
#define HGB_MON_FORM 112
#define HGB_MON_NICKNAME 117
#define HGB_MON_NICKNAME_STRING 119
#define HGB_MON_NICKNAME_STRING_AND_FLAG 120
#define HGB_MON_MET_GAME 122
#define HGB_MON_SUPER_COOL_RIBBON 123
#define HGB_MON_OT_NAME 144
#define HGB_MON_OT_NAME_STRING 145
#define HGB_MON_EGG_YEAR 146
#define HGB_MON_EGG_LOCATION 152
#define HGB_MON_MET_LOCATION 153
#define HGB_MON_POKERUS 154
#define HGB_MON_POKEBALL 155
#define HGB_MON_MET_LEVEL 156
#define HGB_MON_OT_GENDER 157
#define HGB_MON_MET_TERRAIN 158
#define HGB_MON_STATUS 160
#define HGB_MON_LEVEL 161
#define HGB_MON_BALL_CAPSULE_ID 162
#define HGB_MON_HP 163
#define HGB_MON_MAX_HP 164
#define HGB_MON_ATK 165
#define HGB_MON_DEF 166
#define HGB_MON_SPEED 167
#define HGB_MON_SP_ATK 168
#define HGB_MON_SP_DEF 169
#define HGB_MON_MAIL 170
#define HGB_MON_SPECIES_EXISTS 172
#define HGB_MON_SANITY_IS_EGG 173
#define HGB_MON_SPECIES_OR_EGG 174
#define HGB_MON_COMBINED_IVS 175
#define HGB_MON_NO_PRINT_GENDER 176

// HeartGold's Pokémon (pokemon.h) and parties (party.h), as untyped pointers
u32 HGBridge_MonGet(void *mon, u32 field, void *buffer);
void HGBridge_MonSet(void *mon, u32 field, const void *value);
BOOL HGBridge_MonLock(void *mon);
BOOL HGBridge_MonUnlock(void *mon, BOOL wasLocked);
void HGBridge_MonRecalcStats(void *mon);
void HGBridge_MonSetMove(void *mon, u16 move, u8 slot);
u8 HGBridge_MonGetGender(void *mon);
void *HGBridge_PartyGetMon(void *party, u32 index);
u32 HGBridge_PartyGetCount(void *party);

// HeartGold's strings (pm_string.h): Black 2's StringBuf is HeartGold's String
void *HGBridge_StringNew(u32 size, u32 heapId);
void HGBridge_StringFree(void *string);

// The buttons pressed this frame (PAD_BUTTON_*, the same bits as Black 2's), and whether the touch screen was
u32 HGBridge_GetNewKeys(void);
BOOL HGBridge_IsTouchNew(void);

// HeartGold's trainer data (trainer_data.h), by HeartGold's trainer ID
enum {
    HGB_TRAINER_CLASS,
    HGB_TRAINER_POKEMON_COUNT,
    HGB_TRAINER_ITEM_1, // to 4
    HGB_TRAINER_AI_FLAGS = HGB_TRAINER_ITEM_1 + 4,
    HGB_TRAINER_DOUBLES,
};
u32 HGBridge_TrainerGetParam(u32 trainerId, u32 param);
// A HeartGold trainer class's kind of boss: 0 a Gym Leader, 1 the Elite Four, 2 the Champion, 15 none (Black 2's
// numbers, GetTrainerClassBGMGroupId's)
u32 HGBridge_TrainerClassBossKind(u32 trainerClass);

// HeartGold's assertion failure: stops the game in builds that keep assertions
void HGBridge_AssertFail(void);

#endif // POKEHEARTGOLD_BATTLE_GEN5_COMPAT_HG_BRIDGE_H
