#include "global.h"

#include "battle_gen5/compat/hg_bridge.h"
#include "battle_gen5/hg_charset.h"

#include "error_handling.h"
#include "constants/trainer_class.h"

#include "bag.h"
#include "gf_rtc.h"
#include "heap.h"
#include "math_util.h"
#include "options.h"
#include "player_data.h"
#include "pokedex.h"
#include "pm_string.h"
#include "sys_task_api.h"
#include "system.h"
#include "trainer_data.h"
#include "party.h"
#include "pokemon.h"

// HeartGold's side of include/battle_gen5/compat/hg_bridge.h.

#define HGB_CHECK(name, cond) typedef char name[(cond) ? 1 : -1]

HGB_CHECK(HGBHeapDefault, HGB_HEAP_DEFAULT == HEAP_ID_DEFAULT);
HGB_CHECK(HGBHeapApp, HGB_HEAP_APP == HEAP_ID_3);
HGB_CHECK(HGBHeapBattle, HGB_HEAP_BATTLE == HEAP_ID_BATTLE);
HGB_CHECK(HGBHeapView, HGB_HEAP_GEN5_BATTLE_VIEW == HEAP_ID_GEN5_BATTLE_VIEW);
HGB_CHECK(HGBHeapSub, HGB_HEAP_GEN5_BATTLE_SUB == HEAP_ID_GEN5_BATTLE_SUB);
HGB_CHECK(HGBHeapProc, HGB_HEAP_GEN5_BATTLE_PROC == HEAP_ID_GEN5_BATTLE_PROC);
HGB_CHECK(HGBMon0, HGB_MON_IS_EGG == MON_DATA_IS_EGG);
HGB_CHECK(HGBMon1, HGB_MON_HAS_NICKNAME == MON_DATA_HAS_NICKNAME);
HGB_CHECK(HGBMon2, HGB_MON_COOL_RIBBON == MON_DATA_COOL_RIBBON);
HGB_CHECK(HGBMon3, HGB_MON_FATEFUL_ENCOUNTER == MON_DATA_FATEFUL_ENCOUNTER);
HGB_CHECK(HGBMon4, HGB_MON_GENDER == MON_DATA_GENDER);
HGB_CHECK(HGBMon5, HGB_MON_FORM == MON_DATA_FORM);
HGB_CHECK(HGBMon6, HGB_MON_NICKNAME == MON_DATA_NICKNAME);
HGB_CHECK(HGBMon6b, HGB_MON_NICKNAME_FLAT_COMPARE == MON_DATA_NICKNAME_FLAT_COMPARE);
HGB_CHECK(HGBMon7, HGB_MON_NICKNAME_STRING == MON_DATA_NICKNAME_STRING);
HGB_CHECK(HGBMon8, HGB_MON_NICKNAME_STRING_AND_FLAG == MON_DATA_NICKNAME_STRING_AND_FLAG);
HGB_CHECK(HGBMon9, HGB_MON_MET_GAME == MON_DATA_MET_GAME);
HGB_CHECK(HGBMon10, HGB_MON_SUPER_COOL_RIBBON == MON_DATA_SUPER_COOL_RIBBON);
HGB_CHECK(HGBMon11, HGB_MON_OT_NAME == MON_DATA_OT_NAME);
HGB_CHECK(HGBMon12, HGB_MON_OT_NAME_STRING == MON_DATA_OT_NAME_STRING);
HGB_CHECK(HGBMon13, HGB_MON_EGG_YEAR == MON_DATA_EGG_YEAR);
HGB_CHECK(HGBMon14, HGB_MON_EGG_LOCATION == MON_DATA_EGG_LOCATION);
HGB_CHECK(HGBMon15, HGB_MON_MET_LOCATION == MON_DATA_MET_LOCATION);
HGB_CHECK(HGBMon16, HGB_MON_POKERUS == MON_DATA_POKERUS);
HGB_CHECK(HGBMon17, HGB_MON_POKEBALL == MON_DATA_POKEBALL);
HGB_CHECK(HGBMon18, HGB_MON_MET_LEVEL == MON_DATA_MET_LEVEL);
HGB_CHECK(HGBMon19, HGB_MON_OT_GENDER == MON_DATA_OT_GENDER);
HGB_CHECK(HGBMon20, HGB_MON_MET_TERRAIN == MON_DATA_MET_TERRAIN);
HGB_CHECK(HGBMon21, HGB_MON_STATUS == MON_DATA_STATUS);
HGB_CHECK(HGBMon22, HGB_MON_LEVEL == MON_DATA_LEVEL);
HGB_CHECK(HGBMon23, HGB_MON_BALL_CAPSULE_ID == MON_DATA_BALL_CAPSULE_ID);
HGB_CHECK(HGBMon24, HGB_MON_HP == MON_DATA_HP);
HGB_CHECK(HGBMon25, HGB_MON_MAX_HP == MON_DATA_MAX_HP);
HGB_CHECK(HGBMon26, HGB_MON_ATK == MON_DATA_ATK);
HGB_CHECK(HGBMon27, HGB_MON_DEF == MON_DATA_DEF);
HGB_CHECK(HGBMon28, HGB_MON_SPEED == MON_DATA_SPEED);
HGB_CHECK(HGBMon29, HGB_MON_SP_ATK == MON_DATA_SP_ATK);
HGB_CHECK(HGBMon30, HGB_MON_SP_DEF == MON_DATA_SP_DEF);
HGB_CHECK(HGBMon31, HGB_MON_MAIL == MON_DATA_MAIL);
HGB_CHECK(HGBMon32, HGB_MON_SPECIES_EXISTS == MON_DATA_SPECIES_EXISTS);
HGB_CHECK(HGBMon33, HGB_MON_SANITY_IS_EGG == MON_DATA_SANITY_IS_EGG);
HGB_CHECK(HGBMon34, HGB_MON_SPECIES_OR_EGG == MON_DATA_SPECIES_OR_EGG);
HGB_CHECK(HGBMon35, HGB_MON_COMBINED_IVS == MON_DATA_COMBINED_IVS);
HGB_CHECK(HGBMon36, HGB_MON_NO_PRINT_GENDER == MON_DATA_NO_PRINT_GENDER);
HGB_CHECK(HGBMoveAppendFull, HGB_MOVE_APPEND_FULL == MOVE_APPEND_FULL);
HGB_CHECK(HGBMoveAppendKnown, HGB_MOVE_APPEND_KNOWN == MOVE_APPEND_KNOWN);
HGB_CHECK(HGBFriendshipGrowLevel, HGB_FRIENDSHIP_EVENT_GROW_LEVEL == FRIENDSHIP_EVENT_GROW_LEVEL);
HGB_CHECK(HGBFriendshipBattleItem, HGB_FRIENDSHIP_EVENT_BATTLE_ITEM == FRIENDSHIP_EVENT_BATTLE_ITEM);
HGB_CHECK(HGBFriendshipFaintSmall, HGB_FRIENDSHIP_EVENT_FAINT_SMALL == FRIENDSHIP_EVENT_FAINT_SMALL);
HGB_CHECK(HGBFriendshipFaintLarge, HGB_FRIENDSHIP_EVENT_FAINT_LARGE == FRIENDSHIP_EVENT_FAINT_LARGE);

void *HGBridge_HeapAlloc(u32 heapId, u32 size, BOOL atEnd) {
    if (atEnd) {
        return Heap_AllocAtEnd((enum HeapID)heapId, size);
    }
    return Heap_Alloc((enum HeapID)heapId, size);
}

void HGBridge_HeapFree(void *ptr) {
    Heap_Free(ptr);
}

BOOL HGBridge_HeapCreate(u32 parentHeapId, u32 heapId, u32 size) {
    return Heap_Create((enum HeapID)parentHeapId, (enum HeapID)heapId, size);
}

void HGBridge_HeapDestroy(u32 heapId) {
    Heap_Destroy((enum HeapID)heapId);
}

u32 HGBridge_HeapGetFreeSize(u32 heapId) {
    return HeapExp_FndGetTotalFreeSize((enum HeapID)heapId);
}

void HGBridge_HeapInitAllocator(void *allocator, u32 heapId, int alignment) {
    HeapExp_FndInitAllocator(allocator, (enum HeapID)heapId, alignment);
}

void HGBridge_HeapResize(void *ptr, u32 size) {
    Heap_Realloc(ptr, size);
}

void HGBridge_AssertFail(void) {
    GF_AssertFail();
}

u32 HGBridge_MonGet(void *mon, u32 field, void *buffer) {
    return GetMonData(mon, (int)field, buffer);
}

void HGBridge_MonSet(void *mon, u32 field, const void *value) {
    SetMonData(mon, (int)field, value);
}

BOOL HGBridge_MonLock(void *mon) {
    return AcquireMonLock(mon);
}

BOOL HGBridge_MonUnlock(void *mon, BOOL wasLocked) {
    return ReleaseMonLock(mon, wasLocked);
}

void HGBridge_MonRecalcStats(void *mon) {
    CalcMonLevelAndStats(mon);
}

void HGBridge_MonSetMove(void *mon, u16 move, u8 slot) {
    MonSetMoveInSlot(mon, move, slot);
}

u8 HGBridge_MonGetGender(void *mon) {
    return GetMonGender(mon);
}

void *HGBridge_MonToBoxMon(void *mon) {
    return Mon_GetBoxMon(mon);
}

u32 HGBridge_BoxMonGet(void *boxMon, u32 field, void *buffer) {
    return GetBoxMonData(boxMon, (int)field, buffer);
}

BOOL HGBridge_BoxMonLock(void *boxMon) {
    return AcquireBoxMonLock(boxMon);
}

BOOL HGBridge_BoxMonUnlock(void *boxMon, BOOL wasLocked) {
    return ReleaseBoxMonLock(boxMon, wasLocked);
}

BOOL HGBridge_BoxMonIsShiny(void *boxMon) {
    return BoxMonIsShiny(boxMon) != 0;
}

u32 HGBridge_MonGetLevelStartExp(void *mon) {
    return GetMonBaseExperienceAtCurrentLevel(mon);
}

void *HGBridge_PartyGetMon(void *party, u32 index) {
    return Party_GetMonByIndex(party, (int)index);
}

u32 HGBridge_PartyGetCount(void *party) {
    return (u32)Party_GetCount(party);
}



u32 HGBridge_GetNewKeys(void) {
    return (u32)gSystem.newKeys;
}

BOOL HGBridge_IsTouchNew(void) {
    return gSystem.touchNew != 0;
}

u32 HGBridge_GetHeldKeys(void) {
    return (u32)gSystem.heldKeys;
}

u32 HGBridge_GetRepeatedKeys(void) {
    return (u32)gSystem.newAndRepeatedKeys;
}

BOOL HGBridge_IsTouchHeld(void) {
    return gSystem.touchHeld != 0;
}

void HGBridge_GetTouchPoint(u32 *x, u32 *y) {
    *x = gSystem.touchX;
    *y = gSystem.touchY;
}

BOOL HGBridge_SetHBlankHook(void (*func)(void *data), void *data) {
    return Main_SetHBlankIntrCB(func, data);
}

u32 HGBridge_TrainerGetParam(u32 trainerId, u32 param) {
    switch (param) {
    case HGB_TRAINER_CLASS:
        return TrainerData_GetAttr(trainerId, TRATTR_CLASS);
    case HGB_TRAINER_POKEMON_COUNT:
        return TrainerData_GetAttr(trainerId, TRATTR_NPOKE);
    case HGB_TRAINER_ITEM_1:
    case HGB_TRAINER_ITEM_1 + 1:
    case HGB_TRAINER_ITEM_1 + 2:
    case HGB_TRAINER_ITEM_1 + 3:
        return TrainerData_GetAttr(trainerId, (TrainerAttr)(TRATTR_ITEM1 + (param - HGB_TRAINER_ITEM_1)));
    case HGB_TRAINER_AI_FLAGS:
        return TrainerData_GetAttr(trainerId, TRATTR_AIFLAGS);
    case HGB_TRAINER_DOUBLES:
        return TrainerData_GetAttr(trainerId, TRATTR_DOUBLEBTL);
    }
    GF_AssertFail();
    return 0;
}

u32 HGBridge_TrainerClassGetSex(u32 trainerClass) {
    return TrainerClass_GetGenderOrTrainerCount((int)trainerClass);
}

BOOL HGBridge_TrainerMessageExists(u32 trainerId, u32 message, u32 heapId) {
    return TrainerMessageWithIdPairExists(trainerId, message, (enum HeapID)heapId);
}

void HGBridge_TrainerMessageLoad(u32 trainerId, u32 message, u16 *dest, u32 size, u32 heapId) {
    String *string = String_New(size, (enum HeapID)heapId);

    GetTrainerMessageByIdPair(trainerId, message, string, (enum HeapID)heapId);
    HGBridge_TextToUnicode(String_cstr(string), dest, size);
    String_Delete(string);
}

u32 HGBridge_TrainerClassBossKind(u32 trainerClass) {
    switch (trainerClass) {
    case TRAINERCLASS_LEADER_FALKNER:
    case TRAINERCLASS_LEADER_BUGSY:
    case TRAINERCLASS_LEADER_WHITNEY:
    case TRAINERCLASS_LEADER_MORTY:
    case TRAINERCLASS_LEADER_PRYCE:
    case TRAINERCLASS_LEADER_JASMINE:
    case TRAINERCLASS_LEADER_CHUCK:
    case TRAINERCLASS_LEADER_CLAIR:
    case TRAINERCLASS_LEADER_BROCK:
    case TRAINERCLASS_LEADER_MISTY:
    case TRAINERCLASS_LEADER_LT_SURGE:
    case TRAINERCLASS_LEADER_ERIKA:
    case TRAINERCLASS_LEADER_JANINE:
    case TRAINERCLASS_LEADER_SABRINA:
    case TRAINERCLASS_LEADER_BLAINE:
    case TRAINERCLASS_LEADER_BLUE:
        return 0;
    case TRAINERCLASS_ELITE_FOUR_WILL:
    case TRAINERCLASS_ELITE_FOUR_KAREN:
    case TRAINERCLASS_ELITE_FOUR_KOGA:
    case TRAINERCLASS_ELITE_FOUR_BRUNO:
        return 1;
    case TRAINERCLASS_CHAMPION:
        return 2;
    }
    return 15;
}

u32 HGBridge_PartySizeof(void) {
    return SaveArray_Party_sizeof();
}

void *HGBridge_PartyNew(u32 heapId) {
    return SaveArray_Party_Alloc((enum HeapID)heapId);
}

void HGBridge_PartyInit(void *party) {
    SaveArray_Party_Init(party);
}

void HGBridge_PartyCopy(const void *src, void *dest) {
    Party_Copy(src, dest);
}

BOOL HGBridge_PartyAddMon(void *party, const void *mon) {
    return Party_AddMon(party, mon);
}

void *HGBridge_MonNew(u32 heapId) {
    return AllocMonZeroed((enum HeapID)heapId);
}

void HGBridge_MonCreate(void *mon, u16 species, u8 level, u8 fixedIV, BOOL hasPersonality, u32 personality, u32 otId) {
    CreateMon(mon, species, level, fixedIV, hasPersonality, (int)personality, OT_ID_PRESET, (int)otId);
}

u32 HGBridge_MonLearnLevelUpMove(void *mon, int *index, u16 *move) {
    return MonTryLearnMoveOnLevelUp(mon, index, move);
}

void HGBridge_MonFriendship(void *mon, u32 event, u16 location) {
    MonApplyFriendshipMod(mon, (u8)event, location);
}

BOOL HGBridge_BagAddItem(void *bag, u16 item, u16 count, u32 heapId) {
    return Bag_AddItem(bag, item, count, (enum HeapID)heapId);
}

BOOL HGBridge_BagHasItem(void *bag, u16 item, u16 count, u32 heapId) {
    return Bag_HasItem(bag, item, count, (enum HeapID)heapId);
}

HGB_CHECK(CheckPockets, HGB_POCKET_ITEMS == POCKET_ITEMS && HGB_POCKET_MEDICINE == POCKET_MEDICINE &&
          HGB_POCKET_BALLS == POCKET_BALLS && HGB_POCKET_TMHMS == POCKET_TMHMS && HGB_POCKET_BERRIES == POCKET_BERRIES &&
          HGB_POCKET_MAIL == POCKET_MAIL && HGB_POCKET_BATTLE_ITEMS == POCKET_BATTLE_ITEMS &&
          HGB_POCKET_KEY_ITEMS == POCKET_KEY_ITEMS);
HGB_CHECK(CheckItemSlot, sizeof(ItemSlot) == 4);

void *HGBridge_BagGetSlot(void *bag, u32 pocket, u32 slot) {
    return Bag_GetPocketSlotN(bag, (u8)pocket, slot);
}

BOOL HGBridge_BagTakeItem(void *bag, u16 item, u16 count, u32 heapId) {
    return Bag_TakeItem(bag, item, count, (enum HeapID)heapId);
}

BOOL HGBridge_DexIsCaught(void *pokedex, u16 species) {
    return Pokedex_CheckMonCaughtFlag(pokedex, species);
}

void HGBridge_DexSetCaught(void *pokedex, void *mon) {
    Pokedex_SetMonCaughtFlag(pokedex, mon);
}

u16 HGBridge_DexCountNationalOwned(void *pokedex) {
    return Pokedex_CountNationalDexOwned(pokedex);
}





#define UNICODE_QUESTION_MARK 0x003F
#define HG_CHAR_QUESTION_MARK 0x01AC

static u16 CharToUnicode(u16 c) {
    if (c == EOS) {
        return 0xFFFF;
    }
    if (c <= HG_CHARSET_LAST_CODE) {
        return gHGCharsetToUnicode[c];
    }
    return UNICODE_QUESTION_MARK;
}

static u16 CharFromUnicode(u16 c) {
    int low = 0;
    int high = HG_CHARSET_NUM_UNICODE - 1;

    if (c == 0xFFFF) {
        return EOS;
    }
    while (low <= high) {
        int mid = (low + high) / 2;

        if (gHGCharsetFromUnicode[mid][0] < c) {
            low = mid + 1;
        } else if (gHGCharsetFromUnicode[mid][0] > c) {
            high = mid - 1;
        } else {
            return gHGCharsetFromUnicode[mid][1];
        }
    }
    return HG_CHAR_QUESTION_MARK;
}

void HGBridge_CharsToUnicode(const u16 *src, u16 *dest, u32 n) {
    u32 i;

    for (i = 0; i < n; i++) {
        dest[i] = CharToUnicode(src[i]);
        if (src[i] == EOS) {
            break;
        }
    }
}

void HGBridge_CharsFromUnicode(const u16 *src, u16 *dest, u32 n) {
    u32 i;

    for (i = 0; i < n; i++) {
        dest[i] = CharFromUnicode(src[i]);
        if (src[i] == 0xFFFF) {
            break;
        }
    }
}

// Black 2's text: its new line, and its stream commands (STRCMD_CHAR, then the category and index, then the count of
// parameters), whose page breaks scroll (index 0) or clear (1) the window
#define BW2_CHAR_NEWLINE 0xFFFE
#define BW2_STRCMD_CHAR 0xF000
#define BW2_STRCMD_STREAM_PAGE_SCROLL 0xBE00
#define BW2_STRCMD_STREAM_PAGE_CLEAR 0xBE01

// HeartGold's control codes (charmap.txt): a new line, page breaks that scroll and clear, and the start of a command
// (the command, its count of parameters, then the parameters)
#define HG_CHAR_NEWLINE 0xE000
#define HG_CHAR_PAGE_SCROLL 0x25BC
#define HG_CHAR_PAGE_CLEAR 0x25BD
#define HG_CHAR_COMMAND 0xFFFE

void HGBridge_TextToUnicode(const u16 *src, u16 *dest, u32 size) {
    u32 n = 0;

    GF_ASSERT(size != 0);
    while (*src != EOS) {
        u16 c = *src;

        if (c == HG_CHAR_COMMAND) {
            src += 3 + src[2];
            continue;
        }
        if (c == HG_CHAR_PAGE_SCROLL || c == HG_CHAR_PAGE_CLEAR) {
            if (n + 3 >= size) {
                break;
            }
            dest[n++] = BW2_STRCMD_CHAR;
            dest[n++] = c == HG_CHAR_PAGE_SCROLL ? BW2_STRCMD_STREAM_PAGE_SCROLL : BW2_STRCMD_STREAM_PAGE_CLEAR;
            dest[n++] = 0;
        } else {
            if (n + 1 >= size) {
                break;
            }
            dest[n++] = c == HG_CHAR_NEWLINE ? BW2_CHAR_NEWLINE : CharToUnicode(c);
        }
        src++;
    }
    dest[n] = 0xFFFF;
}

u32 HGBridge_GetTextSpeed(void) {
    return Options_GetTextSpeed(Save_PlayerData_GetOptionsAddr(SaveData_Get()));
}

u32 HGBridge_Random32(void) {
    return MTRandom();
}

// Black 2 reads the clock through gfl_rtc_cache.c; HeartGold keeps the same kind of cache in gf_rtc.c.
// Their prototypes are in include/battle_gen5/compat/nitro/rtc.h, so the BW2 world calls them by Black 2's names.
void RTC_GetCachedTime(RTCTime *time);
void RTC_GetCachedDate(RTCDate *date);

void RTC_GetCachedTime(RTCTime *time) {
    GF_RTC_CopyTime(time);
}

void RTC_GetCachedDate(RTCDate *date) {
    GF_RTC_CopyDate(date);
}

// The ported engine's VBlank tasks (src/battle_gen5/shim/gfl_tcb.c), run by one task of HeartGold's VBlank queue
static struct {
    SysTask *task;
    void (*func)(void *data);
    void *data;
} sVBlankHook;

static void RunVBlankHook(SysTask *task, void *data) {
    sVBlankHook.func(sVBlankHook.data);
}

void HGBridge_SetVBlankHook(void (*func)(void *data), void *data) {
    if (sVBlankHook.task != NULL) {
        SysTask_Destroy(sVBlankHook.task);
        sVBlankHook.task = NULL;
    }
    sVBlankHook.func = func;
    sVBlankHook.data = data;
    if (func != NULL) {
        sVBlankHook.task = SysTask_CreateOnVBlankQueue(RunVBlankHook, NULL, 0);
    }
}
