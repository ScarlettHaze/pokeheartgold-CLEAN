// Black 2's trainers (pml/pml_trainer_tool.h) on HeartGold's: the battle's trainer IDs and classes are HeartGold's,
// which the setup adapter passes (stage 4).
#include "types.h"
#include "gfl/gfl_gf_standard.h"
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
