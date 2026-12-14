// Black 2's features that HeartGold doesn't have: as if the player never used them.
#include "types.h"
#include "system/join_avenue/join_avenue_data.h"
#include "system/net/net_comm_player_support.h"
#include "system/net/net_game_beacon.h"
#include "system/player/player_shooter_item.h"
#include "system/game/game_data.h"
#include "system/save_data/save_data_high_link.h"
#include "entralink/funfest_mission/funfest_mission_data.h"
#include "gfl/gfl_gf_standard.h"
#include "pml/pml_country_region.h"
#include "system/easy_chat/easy_chat_data.h"
#include "system/easy_chat/easy_chat_word.h"
#include "system/system_funfest_mission.h"
#include "tournament/world_tournament/world_tournament.h"

// The Wonder Launcher's items: none is one
BOOL ShooterItem_IsEnabled(const u8 *disabled, u32 index) {
    return FALSE;
}

u32 ShooterItem_GetItem(u32 index) {
    return 0;
}

u32 ShooterItem_GetCost(u16 item) {
    return 0;
}

u32 ShooterItem_GetIndex(u16 item) {
    return 0;
}

// Black 2's Pass Powers, Join Avenue, Entralink beacons and support from other players: none of them in HeartGold,
// so they change nothing.

u32 PassPower_ApplyEXP(u32 exp) {
    return exp;
}

u32 PassPower_ApplyCapture(s32 rate) {
    return rate;
}

void JoinAvenue_RecordActivity(u32 id) {
}

// The C-Gear: off, so the info window looks for no beacons
BOOL GameData_IsCGearOn(GameData *gameData) {
    return FALSE;
}

WifiList *GameData_GetWifiList(GameData *gameData) {
    return NULL;
}

// No new beacon (Black 2's "none" is 30)
int GameBeaconSystem_GetNextNew(int *index) {
    return 30;
}

void GameBeaconSystem_SendCapture(u16 species, BOOL effectEncounter, BOOL disguised) {
}

void GameBeaconSystem_SendDefeatMission(u16 species, BOOL effectEncounter, BOOL disguised) {
}

void GameBeaconSystem_SendNickname(const StringBuf *nickname) {
}

u32 CommPlayerSupport_GetType(CommPlayerSupport *support) {
    return COMM_PLAYER_SUPPORT_NONE;
}

void CommPlayerSupport_SetUsed(CommPlayerSupport *support) {
}

// Word sets (system/ui/ui_word_set.c) for Black 2's features: the battle never shows them
#define NOT_IN_HEARTGOLD() GFL_DebugAssertFail("bw2_only.c", __LINE__, "not in HeartGold")

BOOL PassPower_IsIDValid(int passPower) {
    return FALSE;
}

FestivalText *getTextFileForFunfestMissions(HeapID heapId) {
    NOT_IN_HEARTGOLD();
    return NULL;
}

void FestivalText_Free(FestivalText *text) {
}

FunfestMissionConfig *allocateForFunfestMission(HeapID heapId) {
    NOT_IN_HEARTGOLD();
    return NULL;
}

void FunfestMission_Load(ArcTool *arc, u8 index, u32 level, FunfestMissionConfig *mission) {
    NOT_IN_HEARTGOLD();
}

void FunfestMission_GetMessage(FestivalText *text, StringBuf *dest, const FunfestMissionConfig *mission,
                               HeapID heapId) {
    NOT_IN_HEARTGOLD();
}

void LoadPWTTournamentTypeText(HeapID heapId, u32 tournament, StringBuf *stringBuffer) {
    NOT_IN_HEARTGOLD();
}

u32 fetchFileNumberOfDividedCountry(u32 country) {
    NOT_IN_HEARTGOLD();
    return 0;
}

// Easy Chat words come with link battles (stage 5)
BOOL EasyChatNumber_Validate(int *number, BOOL allowZero) {
    return FALSE;
}

BOOL EasyChatWord_Validate(u16 *word, BOOL allowEmpty, BOOL allowNumber) {
    return FALSE;
}

void loadSayingToString(u16 saying, StringBuf *stringBuffer, HeapID heapId) {
    NOT_IN_HEARTGOLD();
}

