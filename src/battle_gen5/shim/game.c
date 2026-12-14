// The game around Black 2's battle: its options, bag, Pokédex, records, player, Chatot and Easy Chat, from the
// BattleSetup that starts a battle. Stage 4's adapter fills the setup from HeartGold's game: the bag and Pokédex
// are HeartGold's (through hg_bridge.h); the options are Black 2's Config, filled from HeartGold's. Black 2's game
// records, Chatot's recorded cry and Easy Chat messages have no HeartGold counterpart wired up yet: they do nothing.

#include "types.h"
#include "battle/battle_main.h"
#include "battle/battle_overlay.h"
#include "nitro/mi.h"
#include "communication/irc/irc_infrared_check.h"
#include "gen5_shim.h"
#include "gfl/gfl_gf_standard.h"
#include "gfl/heap/heap.h"
#include "gfl/task/task_gf_overlay.h"
#include "gfl/text/text_string_buffer.h"
#include "hg_bridge.h"
#include "pml/pml_chatot_voice.h"
#include "pml/pml_trainer_tool.h"
#include "system/battle/battle_setup.h"
#include "system/easy_chat/easy_chat_data.h"
#include "system/game/game_config.h"
#include "system/game/game_data.h"
#include "system/game/game_record.h"
#include "system/net/net_comm_player_support.h"
#include "system/player/player_my_status.h"
#include "system/save_data/save_data_bag.h"
#include "system/save_data/save_data_box.h"
#include "pml/pml_pokemon_party.h"
#include "system/save_data/save_data_high_link.h"
#include "system/save_data/save_data_pokedex.h"
#include "system/save_data/save_data_save_control.h"
#include "system/sound/sound_ringtone_system.h"
#include "system/ui/ui_text_speed.h"

// pokebw2's system/battle/battle_setup.c
u32 BattleSetup_CheckFlag(BattleSetup *setup, u32 flag) {
    return setup->flags & flag;
}

// pokebw2's system/game/game_config.c
u32 Config_GetTextSpeed(const Config *config) {
    return config->textSpeed;
}

BOOL Config_GetBattleScene(const Config *config) {
    return config->battleScene;
}

BOOL Config_GetBattleStyle(const Config *config) {
    return config->battleStyle;
}

// The bag is HeartGold's Bag, and the Pokédex HeartGold's Pokedex. A battle with none (the headless test) changes
// nothing and has caught nothing
BOOL BagSave_AddItem(BagSave *bag, u16 item, u16 count, u32 heapId) {
    return bag != NULL && HGBridge_BagAddItem(bag, item, count, Gen5Shim_MapHeap(heapId));
}

BOOL BagSave_SubItem(BagSave *bag, u16 item, u16 count, HeapID heapId) {
    return bag != NULL && HGBridge_BagTakeItem(bag, item, count, Gen5Shim_MapHeap(heapId));
}

BOOL PokemonDex_IsCaught(PokemonDexSave *pokedex, u16 species) {
    return pokedex != NULL && HGBridge_DexIsCaught(pokedex, species);
}

void PokemonDex_RegistPkm(PokemonDexSave *pokedex, PartyPkm *pkm) {
    if (pokedex != NULL) {
        HGBridge_DexSetCaught(pokedex, pkm);
    }
}

u16 PokemonDex_GetCaughtNoNational(PokemonDexSave *pokedex) {
    return pokedex != NULL ? HGBridge_DexCountNationalOwned(pokedex) : 0;
}

// Black 2's game records: HeartGold's game stats are numbered differently (stage 4)
u32 RecordAdd(GameRecords *records, u32 id, u32 value) {
    return 0;
}

u32 RecordAddOne(GameRecords *records, u32 id) {
    return 0;
}

// The save: only Chatot's cry, the trainer card and the money reach it from the battle, and the adapter does not pass
// Black 2's save, so there is none
SaveControl *GameData_GetSaveControl(GameData *gameData) {
    return NULL;
}

TrainerCardSave *getTrainerCardDataBlkAddress(GameData *gameData) {
    return NULL;
}

u32 getCash(TrainerGameInfoSave *info) {
    return 0;
}

// Pass Powers are Black 2's: none is on
u32 PassPower_ApplyPrizeMoney(u32 money) {
    return money;
}

// The player, as Black 2's PlayerInfo (the adapter makes it from HeartGold's player)
PlayerInfo *PlayerInfo_Create(u32 heapId) {
    return GFL_HeapAllocate(heapId, sizeof(PlayerInfo), TRUE, __FILE__, __LINE__);
}

void PlayerInfo_Copy(const PlayerInfo *src, PlayerInfo *dest) {
    *dest = *src;
}

u8 PlayerInfo_GetVersion(PlayerInfo *info) {
    return info->version;
}

u32 getTrainerGender(const PlayerInfo *info) {
    return info->gender;
}

void copyTrainerName(PlayerInfo *info, const u16 *name) {
    u32 i;

    for (i = 0; i < NELEMS(info->name); i++) {
        info->name[i] = name[i];
    }
}

PlayerInfo *CommPlayerSupport_GetSupporter(CommPlayerSupport *support) {
    return NULL;
}

// Chatot's recorded cry: none, until HeartGold's is wired up (stage 4)
static ChatotVoice sNoChatter;

u32 ChatotVoice_GetSize(void) {
    return sizeof(ChatotVoice);
}

ChatotVoice *getChatterBlockAddress(SaveControl *save) {
    return &sNoChatter;
}

ChatotVoice *allocChatotChatterBlk(HeapID heapId) {
    return GFL_HeapAllocate(heapId, sizeof(ChatotVoice), TRUE, __FILE__, __LINE__);
}

void moveChatter(ChatotVoice *dest, const ChatotVoice *src) {
    *dest = *src;
}

BOOL doesChatotExist(ChatotVoice *chatter) {
    return chatter->exists;
}

u8 ChatotVoice_GetChatterEffect(ChatotVoice *chatter) {
    return 0;
}

// Easy Chat messages (link trainers' greetings): none
BOOL EasyChatData_IsNotEmpty(const EasyChatData *data) {
    return FALSE;
}

void EasyChatData_Clear(EasyChatData *data) {
    MI_CpuFill8(data, 0, sizeof(EasyChatData));
}

void EasyChatData_Copy(EasyChatData *dest, const EasyChatData *src) {
    *dest = *src;
}

StringBuf *EasyChatData_ToString(const EasyChatData *data, u32 heapId) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "Easy Chat messages come with link battles (stage 5)");
    return NULL;
}

// Trainers' battle messages are HeartGold's: the text comes in stage 3
BOOL TrainerMessage_CheckExists(int trainerId, u32 messageId, HeapID heapId) {
    return FALSE;
}

// The anti-piracy check of the card's infrared port, which turns experience off: always genuine
BOOL InfraredCheck_IsGenuineCard(void) {
    return TRUE;
}

// Black 2's overlays: the battle needs none of them in HeartGold, where its code is in OVY_GEN5_BATTLE
u32 OVERLAY_338_ID[1];

BOOL GFL_OvlLoad(u32 overlayId) {
    return TRUE;
}

void GFL_OvlUnload(u32 overlayId) {
}

void BattleOverlay_LoadDev(void) {
}

void BattleOverlay_UnloadDev(void) {
}

// The ringtone system's DS lid callbacks: HeartGold has none to restore
void RingtoneSystem_RestoreLidCallbacks(void) {
}

// pokebw2's system/player/player_my_status.c: a name in Black 2's characters, as the player's is
void textCopy(const u16 *src, StringBuf *dest) {
    GFL_StringBufLoadString(dest, src);
}

// The PC's boxes are HeartGold's: their names, and the Pokémon in them, come with the switch-over (stage 4)
void loadBoxNameToStringBuffer(BoxSaveAccessor *boxes, u32 box, StringBuf *str) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "box names come with stage 4");
}

u32 PML_PkmGetParam(BoxPkm *pkm, u32 param, void *buffer) {
    GFL_DebugAssertFail(__FILE__, __LINE__, "boxed Pokémon come with stage 4");
    return 0;
}

