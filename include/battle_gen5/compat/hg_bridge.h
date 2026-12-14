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
// allocator is an NNSFndAllocator, which both worlds define
void HGBridge_HeapInitAllocator(void *allocator, u32 heapId, int alignment);
void HGBridge_HeapResize(void *ptr, u32 size);

// HeartGold's Pokémon fields (constants/pokemon.h, MON_DATA_*) that Black 2's map to. Below HGB_MON_IS_EGG, the
// two games number their fields the same.
#define HGB_MON_IS_EGG 76
#define HGB_MON_HAS_NICKNAME 77
#define HGB_MON_COOL_RIBBON 78
#define HGB_MON_FATEFUL_ENCOUNTER 110
#define HGB_MON_GENDER 111
#define HGB_MON_FORM 112
#define HGB_MON_NICKNAME 117
#define HGB_MON_NICKNAME_FLAT_COMPARE 118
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
void *HGBridge_MonToBoxMon(void *mon);
u32 HGBridge_BoxMonGet(void *boxMon, u32 field, void *buffer);
BOOL HGBridge_BoxMonLock(void *boxMon);
BOOL HGBridge_BoxMonUnlock(void *boxMon, BOOL wasLocked);
BOOL HGBridge_BoxMonIsShiny(void *boxMon);
// The experience a Pokémon's level starts at
u32 HGBridge_MonGetLevelStartExp(void *mon);
void *HGBridge_PartyGetMon(void *party, u32 index);
u32 HGBridge_PartyGetCount(void *party);
u32 HGBridge_PartySizeof(void);
void *HGBridge_PartyNew(u32 heapId);
void HGBridge_PartyInit(void *party);
void HGBridge_PartyCopy(const void *src, void *dest);
BOOL HGBridge_PartyAddMon(void *party, const void *mon);
void *HGBridge_MonNew(u32 heapId);
// CreateMon: IVs all fixedIV (32 for random ones), the personality given when hasPersonality, the trainer ID given
void HGBridge_MonCreate(void *mon, u16 species, u8 level, u8 fixedIV, BOOL hasPersonality, u32 personality, u32 otId);
// MonTryLearnMoveOnLevelUp: the next move of the level-up learnset at the Pokémon's level, from *index; the move,
// 0 when none is left, or HGB_MOVE_APPEND_FULL (then *move) or HGB_MOVE_APPEND_KNOWN
#define HGB_MOVE_APPEND_FULL 0xffff
#define HGB_MOVE_APPEND_KNOWN 0xfffe
u32 HGBridge_MonLearnLevelUpMove(void *mon, int *index, u16 *move);
// MonApplyFriendshipMod, with HeartGold's FRIENDSHIP_EVENT_*
#define HGB_FRIENDSHIP_EVENT_GROW_LEVEL 0
#define HGB_FRIENDSHIP_EVENT_BATTLE_ITEM 2
#define HGB_FRIENDSHIP_EVENT_FAINT_SMALL 6
#define HGB_FRIENDSHIP_EVENT_FAINT_LARGE 8
void HGBridge_MonFriendship(void *mon, u32 event, u16 location);

// HeartGold's bag (bag.h) and Pokédex (pokedex.h)
BOOL HGBridge_BagAddItem(void *bag, u16 item, u16 count, u32 heapId);
BOOL HGBridge_BagTakeItem(void *bag, u16 item, u16 count, u32 heapId);
BOOL HGBridge_BagHasItem(void *bag, u16 item, u16 count, u32 heapId);
// HeartGold's pockets (POCKET_* of constants/items.h)
enum {
    HGB_POCKET_ITEMS,
    HGB_POCKET_MEDICINE,
    HGB_POCKET_BALLS,
    HGB_POCKET_TMHMS,
    HGB_POCKET_BERRIES,
    HGB_POCKET_MAIL,
    HGB_POCKET_BATTLE_ITEMS,
    HGB_POCKET_KEY_ITEMS,
};
// A slot of a pocket, as Black 2's BagItem (item, then count, as HeartGold's ItemSlot), or NULL past its last
void *HGBridge_BagGetSlot(void *bag, u32 pocket, u32 slot);
BOOL HGBridge_DexIsCaught(void *pokedex, u16 species);
void HGBridge_DexSetCaught(void *pokedex, void *mon);
u16 HGBridge_DexCountNationalOwned(void *pokedex);

// Text: Black 2's is Unicode, HeartGold's in its own character codes (charmap.txt). Both end with 0xffff. Each copies
// to the terminator, which it copies too, or n characters if sooner; a character with no counterpart becomes '?'
void HGBridge_CharsToUnicode(const u16 *src, u16 *dest, u32 n);
void HGBridge_CharsFromUnicode(const u16 *src, u16 *dest, u32 n);

// The player's text speed option: 0 slow, 1 mid, 2 fast
u32 HGBridge_GetTextSpeed(void);

// Runs func(data) every VBlank, from HeartGold's VBlank task queue, until it is set to NULL
void HGBridge_SetVBlankHook(void (*func)(void *data), void *data);

// A 32-bit random number from HeartGold's generator, for seeds
u32 HGBridge_Random32(void);

// The buttons pressed this frame (PAD_BUTTON_*, the same bits as Black 2's), and whether the touch screen was
u32 HGBridge_GetNewKeys(void);
BOOL HGBridge_IsTouchNew(void);
// The buttons held, and those pressed this frame or repeating while held; whether the touch screen is held, and where
// it is touched (the last point, if it isn't)
u32 HGBridge_GetHeldKeys(void);
u32 HGBridge_GetRepeatedKeys(void);
BOOL HGBridge_IsTouchHeld(void);
void HGBridge_GetTouchPoint(u32 *x, u32 *y);

// Runs func(data) in every HBlank, until it is set to NULL. FALSE if HeartGold has an HBlank handler of its own set
BOOL HGBridge_SetHBlankHook(void (*func)(void *data), void *data);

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
// A HeartGold trainer class's sex: 0 male, 1 female, 2 a pair (Black 2's numbers, which are HeartGold's)
u32 HGBridge_TrainerClassGetSex(u32 trainerClass);
// A trainer's line of HeartGold's trainer text (TRMSG_*), whether there is one, and loading it into dest as Unicode
// text of at most size characters with the terminator (HGBridge_TextToUnicode). heapId is HeartGold's
BOOL HGBridge_TrainerMessageExists(u32 trainerId, u32 message, u32 heapId);
void HGBridge_TrainerMessageLoad(u32 trainerId, u32 message, u16 *dest, u32 size, u32 heapId);
// HeartGold text to Black 2's, with its control codes: new lines, and page breaks that scroll or clear (Black 2's
// stream commands). Other commands of HeartGold's (such as its word variables) are left out. Writes at most size
// characters, the terminator included
void HGBridge_TextToUnicode(const u16 *src, u16 *dest, u32 size);

// HeartGold's assertion failure: stops the game in builds that keep assertions
void HGBridge_AssertFail(void);

#endif // POKEHEARTGOLD_BATTLE_GEN5_COMPAT_HG_BRIDGE_H
