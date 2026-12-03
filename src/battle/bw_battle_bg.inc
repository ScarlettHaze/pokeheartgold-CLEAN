// Black/White's 3D battle backgrounds (BW_BATTLE_BACKGROUNDS), included in battle_main.c.
//
// A background model and the two platforms, from files/species_expansion/bw_battle_bg.bin (made by
// tools/scripts/make_bw_battle_bg.py), seen through Black/White's battle camera (btlv_camera.c) and placed as
// btlv_stage.c places them, with their animations looping. They are drawn behind everything else: their depths are
// squeezed into the back of the depth range, behind the Pokémon and the move effects.

#include <nnsys/g2d/g2d_Softsprite.h>

#include "gf_rtc.h"
#include "model_animation.h"

#define BW_BG_BACKGROUNDS  23 // BattleBg, as the archive's table has them
#define BW_BG_TERRAINS     24 // Terrain
#define BW_BG_SEASONS      4
#define BW_BG_MODELS       3 // the background, the player's platform and the enemy's
#define BW_BG_ANIMS        3 // joint, texture and material animations

typedef struct BwBattleBg {
    ModelResource models[BW_BG_MODELS];
    ModelAnimation anims[BW_BG_MODELS][BW_BG_ANIMS];
    u8 numAnims[BW_BG_MODELS];
    ModelInstance instances[BW_BG_MODELS];
    NNSFndAllocator allocator;
    GXRgb light;
    NNSG3dGlb savedGlb;
} BwBattleBg;

// Black/White's battle camera
static const VecFx32 sBwBgCameraPos = { FX32_CONST(6.7), FX32_CONST(6.7), FX32_CONST(17.3) };
static const VecFx32 sBwBgCameraUp = { 0, FX32_ONE, 0 };
static const VecFx32 sBwBgCameraTarget = { 0, FX32_CONST(2.6), 0 };

// Where the platforms stand (btlv_stage.c): the player's, then the enemy's
static const fx32 sBwBgStageZ[2] = { FX32_CONST(5.449), FX32_CONST(-12.718) };

// Where Black/White's battle camera puts the Pokémon's feet on the screen (btlv_mcss.c's positions, projected), by
// battler type (BATTLER_TYPE_*)
static const s16 sBwBattlerFeet[6][2] = {
    { 62, 212 }, // BATTLER_TYPE_SOLO_PLAYER
    { 184, 98 }, // BATTLER_TYPE_SOLO_ENEMY
    { 16, 192 }, // BATTLER_TYPE_PLAYER_SIDE_SLOT_1
    { 216, 100 }, // BATTLER_TYPE_ENEMY_SIDE_SLOT_1
    { 113, 234 }, // BATTLER_TYPE_PLAYER_SIDE_SLOT_2
    { 156, 91 }, // BATTLER_TYPE_ENEMY_SIDE_SLOT_2
};

static void BwBattleBg_LoadModel(BwBattleBg *bg, int m, NARC *narc, const u16 *members) {
    ModelResource_LoadFromNarc(&bg->models[m], narc, members[0], HEAP_ID_BATTLE);
    ModelInstance_Init(&bg->instances[m], &bg->models[m]);
    for (int k = 1; k <= BW_BG_ANIMS; ++k) {
        if (members[k] != 0) {
            ModelAnimation *anim = &bg->anims[m][bg->numAnims[m]++];
            ModelAnimation_LoadFromNarc(anim, &bg->models[m], narc, members[k], HEAP_ID_BATTLE, &bg->allocator);
            ModelInstance_AddAnimation(&bg->instances[m], anim);
        }
    }
}

static BwBattleBg *BwBattleBg_New(BattleSystem *battleSystem) {
    BwBattleBg *bg = Heap_Alloc(HEAP_ID_BATTLE, sizeof(BwBattleBg));
    NARC *narc;
    u16 *table;
    RTCDate date;
    int background = battleSystem->backgroundId;
    int terrain = BattleSystem_GetTerrainId(battleSystem);
    int season;
    fx32 stageScale;

    MI_CpuClear8(bg, sizeof(BwBattleBg));
    HeapExp_FndInitAllocator(&bg->allocator, HEAP_ID_BATTLE, 4);
    if (background >= BW_BG_BACKGROUNDS) {
        background = 0;
    }
    if (terrain >= BW_BG_TERRAINS) {
        terrain = 0;
    }
    // Black/White's seasons go round with the months: spring in January, summer in February...
    GF_RTC_CopyDate(&date);
    season = (date.month + BW_BG_SEASONS - 1) % BW_BG_SEASONS;

    narc = NARC_New(NARC_battle_graphic_bw_battle_bg, HEAP_ID_BATTLE);
    table = NARC_AllocAndReadWholeMember(narc, 0, HEAP_ID_BATTLE);
    BwBattleBg_LoadModel(bg, 0, narc, &table[(background * BW_BG_SEASONS + season) * 4]);
    BwBattleBg_LoadModel(bg, 1, narc, &table[BW_BG_BACKGROUNDS * BW_BG_SEASONS * 4 + (terrain * BW_BG_SEASONS + season) * 8]);
    BwBattleBg_LoadModel(bg, 2, narc, &table[BW_BG_BACKGROUNDS * BW_BG_SEASONS * 4 + (terrain * BW_BG_SEASONS + season) * 8 + 4]);
    Heap_Free(table);
    NARC_Delete(narc);

    // Platforms are bigger in double battles (btlv_stage.c)
    stageScale = (BattleSystem_GetBattleType(battleSystem) & BATTLE_TYPE_DOUBLES) ? FX32_CONST(1.2) : FX32_ONE;
    for (int side = 0; side < 2; ++side) {
        ModelInstance_SetPosition(&bg->instances[1 + side], 0, 0, sBwBgStageZ[side]);
        ModelInstance_SetScale(&bg->instances[1 + side], stageScale, stageScale, stageScale);
    }

    // Lit as the time of day: this game's backgrounds have morning/day, evening and night colours
    switch (BattleSystem_GetBgTimeOfDay(battleSystem)) {
    case 1:
        bg->light = GX_RGB(31, 24, 18);
        break;
    case 2:
        bg->light = GX_RGB(15, 15, 22);
        break;
    default:
        bg->light = GX_RGB(31, 31, 31);
        break;
    }
    return bg;
}

static void BwBattleBg_Delete(BwBattleBg *bg) {
    if (bg == NULL) {
        return;
    }
    for (int m = 0; m < BW_BG_MODELS; ++m) {
        for (int k = 0; k < bg->numAnims[m]; ++k) {
            ModelAnimation_Free(&bg->anims[m][k], &bg->allocator);
        }
        ModelResource_Free(&bg->models[m]);
    }
    Heap_Free(bg);
}

static void BwBattleBg_Draw(BwBattleBg *bg) {
    MtxFx44 *proj;
    int m, k;

    if (bg == NULL) {
        return;
    }
    for (m = 0; m < BW_BG_MODELS; ++m) {
        for (k = 0; k < bg->numAnims[m]; ++k) {
            ModelAnimation_AdvanceLooped(&bg->anims[m][k], FX32_ONE);
        }
    }

    MI_CpuCopy32(&NNS_G3dGlb, &bg->savedGlb, sizeof(NNSG3dGlb));
    NNS_G3dGlbPerspective(FX32_SIN13, FX32_COS13, FX32_CONST(1.35), FX32_ONE, FX32_ONE * 512);
    // Depth z/w from [-1, 1] to [0.95, 1], behind the sprites and the effects: z' = z / 40 + w * 39 / 40
    proj = &NNS_G3dGlb.projMtx;
    proj->_02 = proj->_02 / 40 + proj->_03 * 39 / 40;
    proj->_12 = proj->_12 / 40 + proj->_13 * 39 / 40;
    proj->_22 = proj->_22 / 40 + proj->_23 * 39 / 40;
    proj->_32 = proj->_32 / 40 + proj->_33 * 39 / 40;
    NNS_G3dGlbLookAt(&sBwBgCameraPos, &sBwBgCameraUp, &sBwBgCameraTarget);
    NNS_G3dGlbLightVector(GX_LIGHTID_0, 0, -FX16_ONE, 0);
    NNS_G3dGlbLightColor(GX_LIGHTID_0, bg->light);
    for (m = 0; m < BW_BG_MODELS; ++m) {
        if (bg->models[m].texture == NULL || GF3dRender_ResTexIsLoaded(bg->models[m].texture)) {
            ModelInstance_Draw(&bg->instances[m]);
        }
    }
    MI_CpuCopy32(&bg->savedGlb, &NNS_G3dGlb, sizeof(NNSG3dGlb));
    NNS_G3dGlbFlushP();
    NNS_G2dSetupSoftwareSpriteCamera();
}

void BattleSystem_SetBwBattlerFeet(BattleSystem *battleSystem, Pokepic *pokepic, int battlerType, int height) {
    PokepicManager_SetBwFeet(battleSystem->pokepicManager, pokepic, sBwBattlerFeet[battlerType][0] - gBattlerSlideInTargetX[battlerType][0], sBwBattlerFeet[battlerType][1] - gBattlerPokepicPositions[0][battlerType][1], height);
}
