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

#endif // POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NNSYS_G2D_H
