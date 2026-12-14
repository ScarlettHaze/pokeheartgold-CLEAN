// GEN5 PORT: BW2's link layer (client_net.c) with no link, until stage 5 brings link battles onto HeartGold's. A battle
// alone sets up at once and never errs; the rest is only for link battles, so it asserts.

#include "types.h"
#include "battle/client/client_net.h"
#include "gfl/gfl_gf_standard.h"
#include "gfl/net/net_gfl_net.h"

BOOL BattleNet_AreChattersReceived(void) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return FALSE;
}

BOOL BattleNet_ArePartiesReceived(void) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return FALSE;
}

BOOL BattleNet_ArePlayerInfosReceived(void) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return FALSE;
}

BOOL BattleNet_AreRepliesReceived(void) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return FALSE;
}

void BattleNet_BeginChatterExchange(void) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
}

BOOL BattleNet_CheckError(void) {
    return FALSE;
}

BOOL BattleNet_CheckTiming(u8 id) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return FALSE;
}

BattleNetPartyPacket * BattleNet_CreatePartyPacket(u32 size, HeapID heapId) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return NULL;
}

void BattleNet_EndChatterExchange(void) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
}

void BattleNet_EndPartyExchange(void) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
}

void BattleNet_EndTrainerExchange(void) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
}

void BattleNet_Exit(void) {
    // No link
}

void BattleNet_FreePartyPacket(BattleNetPartyPacket *packet) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
}

void BattleNet_FreeTrainer(void) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
}

ChatotVoice * BattleNet_GetChatter(u8 clientId) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return NULL;
}

u8 BattleNet_GetCommonVersion(void) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return 0;
}

PokemonParty * BattleNet_GetParty(u8 clientId) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return NULL;
}

PlayerInfo * BattleNet_GetPlayerInfo(u8 clientId) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return NULL;
}

u16 BattleNet_GetReply(u8 clientId, void **data) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return 0;
}

u16 BattleNet_GetServerCommand(void **data) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return 0;
}

BOOL BattleNet_GetSyncData(BattleMainSyncData *data) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return FALSE;
}

BattleCommTrainerData * BattleNet_GetTrainer(void) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return NULL;
}

void BattleNet_Init(NetHandle *netHandle, u16 clientMask, HeapID heapId) {
    // No link: nothing to set up
}

BOOL BattleNet_IsClientPartyReceived(u8 clientId) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return FALSE;
}

BOOL BattleNet_IsInitSynced(void) {
    return TRUE;
}

BOOL BattleNet_IsServer(void) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return FALSE;
}

BOOL BattleNet_IsServerCommandReceived(void) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return FALSE;
}

BOOL BattleNet_IsServerDecided(void) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return FALSE;
}

BOOL BattleNet_IsTrainerReceived(void) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return FALSE;
}

void BattleNet_ResetReplies(void) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
}

BOOL BattleNet_SendChatter(void *chatter) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return FALSE;
}

u8 BattleNet_SendParty(PokemonParty *party) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return 0;
}

BOOL BattleNet_SendPartyPacket(BattleNetPartyPacket *data) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return FALSE;
}

BOOL BattleNet_SendPlayerInfo(PlayerInfo *info) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return FALSE;
}

BOOL BattleNet_SendReply(void *data, u32 size) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return FALSE;
}

BOOL BattleNet_SendServerCommand(u8 clientId, void *data, u32 size) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return FALSE;
}

BOOL BattleNet_SendSyncData(BattleMainSyncData *data) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return FALSE;
}

BOOL BattleNet_SendTrainer(BattleSetupTrainer *trainer) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return FALSE;
}

BOOL BattleNet_SendVersion(u8 clientId) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
    return FALSE;
}

void BattleNet_SetPartyPacket(BattleNetPartyPacket *packet, PokemonParty *party, u8 clientId) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
}

void BattleNet_StartTiming(u8 id) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "link battles come in stage 5");
}

// Where the BG system shows the wireless signal icon on BG1. Black 2's net library keeps it; there is no net here
void GFL_NetSetBG1Offset(int x, int y) {
#pragma unused(x, y)
}

// How many machines are linked: none
int GFL_NetGetNegotiatedCount(void) {
    return 0;
}

// Black 2's network library is never started here (links come with HeartGold's own, in stage 5)
BOOL GFL_NetIsInitialized(void) {
    return FALSE;
}

BOOL GflNet_IsWifiGameKind(void) {
    return FALSE;
}

// The music's volume while linked: no link, so the music is left as it is
void NetBgmVolume_Set(u16 trackMask, s32 volume) {
}

BOOL GFL_NetIsWifi(void) {
    return FALSE;
}

GFLNetInitData *GFL_NetGetInitData(void) {
    return NULL;
}

// The info window's signal bars: no access point scanned
u32 WirelessScanDwc_GetStatus(WifiList *wifiList) {
    return 0;
}


// The wireless icon: there is no link
void GFL_NetSetIconScreen(BOOL top, HeapID heapId) {
}
