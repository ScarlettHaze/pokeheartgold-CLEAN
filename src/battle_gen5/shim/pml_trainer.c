// Black 2's trainers (pml/pml_trainer_tool.h) on HeartGold's: the battle's trainer IDs and classes are HeartGold's,
// which the setup adapter passes (stage 4).
#include "types.h"
#include "gfl/gfl_gf_standard.h"
#include "gfl/heap/heap.h"
#include "gen5_shim.h"
#include "gfl/text/text_string_buffer.h"
#include "hg_bridge.h"
#include "pml/pml_trainer_tool.h"

u32 TrainerData_GetParam(int trainerId, TrainerDataParam param) {
    switch (param) {
    case TRAINER_PARAM_CLASS:
        return HGBridge_TrainerGetParam(trainerId, HGB_TRAINER_CLASS);
    case TRAINER_PARAM_POKEMON_COUNT:
        return HGBridge_TrainerGetParam(trainerId, HGB_TRAINER_POKEMON_COUNT);
    case TRAINER_PARAM_ITEM_1:
    case TRAINER_PARAM_ITEM_2:
    case TRAINER_PARAM_ITEM_3:
    case TRAINER_PARAM_ITEM_4:
        return HGBridge_TrainerGetParam(trainerId, HGB_TRAINER_ITEM_1 + (param - TRAINER_PARAM_ITEM_1));
    case TRAINER_PARAM_AI_FLAGS:
        return HGBridge_TrainerGetParam(trainerId, HGB_TRAINER_AI_FLAGS);
    case TRAINER_PARAM_MONEY:
        // GEN5 PORT: the server reckons the prize as the battle starts. HeartGold's table is in its own battle
        // overlay, which isn't loaded: no prize money until stage 4 brings the table over
        return 0;
    }
    // GEN5 PORT: the rest has no HeartGold equivalent: stage 4 decides them
    GFL_DebugAssertFail("pml_trainer.c", __LINE__, "trainer data from stage 4");
    return 0;
}

// 0 for a Gym Leader and 1 for the Elite Four, as BattleCalculation_IsGymLeaderClass and _IsEliteFourClass read it
u32 GetTrainerClassBGMGroupId(u32 trainerClass) {
    return HGBridge_TrainerClassBossKind(trainerClass);
}

// The sprite in Black 2's trainer graphics archive for a class. The classes here are HeartGold's, which have no
// sprite in Black 2's archive: stage 3d maps them (and the player's back) onto the archive the view loads. Until
// then every trainer shows Black 2's first sprite.
u8 GetTrainerSpriteBaseDataID(u32 trainerClass, u32 flags) {
    return 0;
}

// A trainer class's sex, for the word sets' grammar: HeartGold's classes, whose numbers for it are Black 2's
u8 TrainerClass_GetSex(u32 trainerClass) {
    return (u8)HGBridge_TrainerClassGetSex(trainerClass);
}

// The battle's trainer lines (Black 2's constants/trainer_messages.h) in HeartGold's trainer text (TRMSG_* of
// HeartGold's constants/trainers.h): what the trainer says on losing and on winning. Black 2's line for the start of a
// battle has none: HeartGold's trainers speak before it, in the field
#define BW2_TRMSG_LOSE 1
#define BW2_TRMSG_WIN 8
#define HG_TRMSG_LOSE 1
#define HG_TRMSG_WIN 20
#define NO_MESSAGE 0xffffffff
// The longest trainer line, in characters
#define TRAINER_MESSAGE_CHARS 256

static u32 MapTrainerMessage(u32 messageId) {
    switch (messageId) {
    case BW2_TRMSG_LOSE:
        return HG_TRMSG_LOSE;
    case BW2_TRMSG_WIN:
        return HG_TRMSG_WIN;
    }
    return NO_MESSAGE;
}

BOOL TrainerMessage_CheckExists(int trainerId, u32 messageId, HeapID heapId) {
    u32 message = MapTrainerMessage(messageId);

    if (message == NO_MESSAGE) {
        return FALSE;
    }
    return HGBridge_TrainerMessageExists(trainerId, message, Gen5Shim_MapHeap(heapId));
}

void TrainerMessage_Load(int trainerId, u32 messageId, StringBuf *stringBuffer, HeapID heapId) {
    u16 *text = GFL_HeapAllocate(heapId, TRAINER_MESSAGE_CHARS * sizeof(u16), FALSE, "pml_trainer.c", __LINE__);

    HGBridge_TrainerMessageLoad(trainerId, MapTrainerMessage(messageId), text, TRAINER_MESSAGE_CHARS,
                                Gen5Shim_MapHeap(heapId));
    GFL_StringBufLoadString(stringBuffer, text);
    GFL_HeapFree(text);
}
