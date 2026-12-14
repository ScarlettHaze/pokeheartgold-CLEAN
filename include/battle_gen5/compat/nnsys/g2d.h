#ifndef POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NNSYS_G2D_H
#define POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NNSYS_G2D_H

// HeartGold's nnsys/g2d.h, plus what BW2's headers name that HeartGold's leave out
#include <nnsys/g2d/fmt/g2d_Anim_data.h>
#include <nnsys/g2d/fmt/g2d_Cell_data.h>
#include <nnsys/g2d/fmt/g2d_Character_data.h>
#include <nnsys/g2d/fmt/g2d_Common_data.h>
#include <nnsys/g2d/fmt/g2d_MultiCell_data.h>
#include <nnsys/g2d/fmt/g2d_SRTControl_data.h>
#include <nnsys/g2d/fmt/g2d_Screen_data.h>
#include <nnsys/g2d/g2d_Animation.h>
#include <nnsys/g2d/g2d_Animation_inline.h>
#include <nnsys/g2d/g2d_CellAnimation.h>
#include <nnsys/g2d/g2d_CellTransferManager.h>
#include <nnsys/g2d/g2d_Image.h>
#include <nnsys/g2d/g2d_MultiCellAnimation.h>
#include <nnsys/g2d/g2d_Node.h>
#include <nnsys/g2d/g2d_OAM.h>
#include <nnsys/g2d/g2d_PaletteTable.h>
#include <nnsys/g2d/g2d_Renderer.h>
#include <nnsys/g2d/g2d_RendererCore.h>
#include <nnsys/g2d/g2d_Softsprite.h>
#include <nnsys/g2d/g2d_Sprite.h>
#include <nnsys/g2d/g2d_Vec_data.h>
#include <nnsys/g2d/load/g2d_NAN_load.h>
#include <nnsys/g2d/load/g2d_NCE_load.h>
#include <nnsys/g2d/load/g2d_NCG_load.h>
#include <nnsys/g2d/load/g2d_NCL_load.h>
#include <nnsys/g2d/load/g2d_NMC_load.h>
#include <nnsys/g2d/load/g2d_NSC_load.h>
// Where HeartGold declares the rest of its NitroSystem functions
#include <nnsys/g2d_internal.h>
#include <nnsys/g2d_renderer_internal.h>

// BW2's OAM manager (from pokebw2's lib/nnsys/include/nnsys/g2d.h). HeartGold's NitroSystem is older: its manager
// (OamManagerInstance in nnsys/g2d_internal.h) has no spriteZoffsetStep, so code that passes one of these to
// HeartGold's library has to be checked first (stage 3).
typedef struct {
    u16 fromIdx;
    u16 toIdx;
    u16 currentIdx;
} NNSG2dOAMManageArea;

typedef struct {
    u32 type;
    NNSG2dOAMManageArea managedAttrArea;
    NNSG2dOAMManageArea managedAffineArea;
    u16 GUID;
    u16 pad16_;
    BOOL bFastTransferEnable;
    fx32 spriteZoffsetStep;
} NNSG2dOamManagerInstance;

// From pokebw2's lib/nnsys/include/nnsys/g2d.h (stage 3)
#define NNS_G2D_CELL_HAS_BR_SHIFT 11
#define NNS_G2D_CELL_BS_R_MASK 0x3f
#define NNS_G2D_VRAM_ADDR_NONE 0xffffffff

typedef enum {
    NNS_G2D_OAMTYPE_MAIN,
    NNS_G2D_OAMTYPE_SUB,
    NNS_G2D_OAMTYPE_SOFTWAREEMULATION,
    NNS_G2D_OAMTYPE_INVALID,
    NNS_G2D_OAMTYPE_MAX,
} NNSG2dOamType;

// Hints to NNS_G2dBeginRenderingEx: the cells drawn are only translated, or are drawn to the first surface only
enum {
    NNS_G2D_RDR_OPZHINT_NONE = 0,
    NNS_G2D_RDR_OPZHINT_NOT_SR = 1 << 0,
    NNS_G2D_RDR_OPZHINT_LOCK_PARAMS = 1 << 1,
};

typedef struct {
    u32 *pAttr;
} NNSG2dUserExCellAttr;

typedef struct {
    u16 numCells;
    u16 numAttribute;
    NNSG2dUserExCellAttr *pCellAttrArray;
} NNSG2dUserExCellAttrBank;

typedef struct {
    s16 maxX;
    s16 maxY;
    s16 minX;
    s16 minY;
} NNSG2dCellBoundingRectS16;

// A cell whose attributes have NNS_G2D_CELL_HAS_BR set: its bounding rectangle follows it
typedef struct {
    NNSG2dCellData cellData;
    NNSG2dCellBoundingRectS16 boundingRect;
} NNSG2dCellDataWithBR;

#define NNS_G2D_USEREXBLK_CELLATTR 0x55434154

static inline const NNSG2dUserExCellAttrBank *NNS_G2dGetUserExCellAttrBankFromCellBank(const NNSG2dCellDataBank *bank) {
    const NNSG2dUserExDataBlock *blk = NNSi_G2dGetUserExDataBlkByID(bank->pExtendedData, NNS_G2D_USEREXBLK_CELLATTR);
    if (blk != NULL) {
        return (const NNSG2dUserExCellAttrBank *)(blk + 1);
    }
    return NULL;
}

static inline const NNSG2dUserExCellAttrBank *
NNS_G2dGetUserExCellAttrBankFromMCBank(const NNSG2dMultiCellDataBank *bank) {
    const NNSG2dUserExDataBlock *blk = NNSi_G2dGetUserExDataBlkByID(bank->pExtendedData, NNS_G2D_USEREXBLK_CELLATTR);
    if (blk != NULL) {
        return (const NNSG2dUserExCellAttrBank *)(blk + 1);
    }
    return NULL;
}

extern const u16 NNSi_objSizeWTbl[3][4];
extern const u16 NNSi_objSizeHTbl[3][4];

static inline int NNS_G2dGetOamSizeX(const GXOamShape *shape) {
    return NNSi_objSizeWTbl[(*shape & GX_OAM_ATTR0_SHAPE_MASK) >> GX_OAM_ATTR01_SHAPE_SHIFT]
                           [(*shape & GX_OAM_ATTR01_SIZE_MASK) >> GX_OAM_ATTR01_SIZE_SHIFT];
}

static inline int NNS_G2dGetOamSizeY(const GXOamShape *shape) {
    return NNSi_objSizeHTbl[(*shape & GX_OAM_ATTR0_SHAPE_MASK) >> GX_OAM_ATTR01_SHAPE_SHIFT]
                           [(*shape & GX_OAM_ATTR01_SIZE_MASK) >> GX_OAM_ATTR01_SIZE_SHIFT];
}

static inline u8 NNSi_G2dGetCellBoundingSphereR(const NNSG2dCellData *cell) {
    u8 r = cell->cellAttr & NNS_G2D_CELL_BS_R_MASK;

    return r << 2;
}

// Not in HeartGold's NitroSystem: src/battle_gen5/nnsys brings them from pokebw2's
u32 NNS_G2dGetMCWorkAreaSize(const NNSG2dMultiCellDataBank *bank, NNSG2dMCType mcType);
BOOL NNS_G2dGetNewOamManagerInstanceAsFastTransferMode(NNSG2dOamManagerInstance *man, u16 from, u16 num,
                                                       NNSG2dOamType type);
void NNS_G2dInitMCAnimationInstance(NNSG2dMultiCellAnimation *mcAnim, void *work, const NNSG2dCellAnimBankData *anims,
                                    const NNSG2dCellDataBank *cells, const NNSG2dMultiCellDataBank *mcBank,
                                    NNSG2dMCType mcType);
void NNS_G2dResetMCCellAnimationAll(NNSG2dMultiCellInstance *instance);
void NNS_G2dRestartCellAnimation(NNSG2dCellAnimation *cellAnim);
void NNS_G2dSetAnimCtrlCallBackFunctor(NNSG2dAnimController *animCtrl, NNSG2dAnmCallbackType type, u32 param,
                                       NNSG2dAnmCallBackPtr pFunc);
void NNS_G2dSetAnimCtrlCallBackFunctorAtAnimFrame(NNSG2dAnimController *animCtrl, u32 param, NNSG2dAnmCallBackPtr pFunc,
                                                  u16 frameIdx);
void NNS_G2dSetCellAnimationSpeed(NNSG2dCellAnimation *cellAnim, fx32 speed);
void NNS_G2dSetMCAnimationSpeed(NNSG2dMultiCellAnimation *mcAnim, fx32 speed);


// Animation frames' contents, by the sequence's animType: an index, or one with SRT or translation (from pokebw2's
// lib/nnsys/include/nnsys/g2d.h; HeartGold's headers only have the index)
enum {
    NNS_G2D_ANIMELEMENT_INDEX,
    NNS_G2D_ANIMELEMENT_INDEX_SRT,
    NNS_G2D_ANIMELEMENT_INDEX_T,
};

typedef struct {
    u16 index;
    u16 rotZ;
    fx32 sx;
    fx32 sy;
    s16 px;
    s16 py;
} NNSG2dAnimDataSRT;

typedef struct {
    u16 index;
    u16 pad_;
    s16 px;
    s16 py;
} NNSG2dAnimDataT;

// A cell animation of a multi-cell that shares them: HeartGold's SharedCellAnim
typedef struct {
    NNSG2dCellAnimation cellAnim;
    // Whether the current multi-cell has set it up yet
    BOOL bInited;
} NNSG2dMCCellAnimation;

// Called for each node of a multi-cell instance with its cell animation; returning FALSE stops the traversal
typedef BOOL (*NNSG2dMCTraverseNodeCallBack)(u32 param, const NNSG2dMultiCellHierarchyData *node,
                                             NNSG2dCellAnimation *cellAnim, u16 nodeIdx);
void NNS_G2dRestartMCAnimation(NNSG2dMultiCellAnimation *mcAnim);
void NNS_G2dTraverseMCNodes(NNSG2dMultiCellInstance *instance, NNSG2dMCTraverseNodeCallBack callback, u32 param);

#endif // POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NNSYS_G2D_H
