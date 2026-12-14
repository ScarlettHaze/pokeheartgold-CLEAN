// NitroSystem G2D functions that Black 2's graphics code calls and HeartGold's ROM never linked. Ported from pokebw2's
// lib/nnsys/src/g2d (g2d_Animation.c, g2d_CellAnimation.c, g2d_MultiCellAnimation.c, g2d_OAM.c, g2d_Renderer.c),
// written against HeartGold's NitroSystem, whose names differ: Black 2's NNSG2dOamManagerInstance is HeartGold's
// OamManagerInstance with the same fields in the same order, its NNSG2dMCCellAnimation is SharedCellAnim, and its
// renderer's opzHint flags NOT_SR and LOCK_PARAMS are RENDERER_OPZ_TRANSLATE_ONLY and RENDERER_OPZ_SINGLE_SURFACE.
#include <nitro.h>
#include "battle_gen5/nnsys_extra.h"
#include <nnsys/g2d_internal.h>
#include <nnsys/g2d_renderer_internal.h>

// The size in dots of each OBJ shape and size, for Black 2's NNS_G2dGetOamSizeX and NNS_G2dGetOamSizeY
const u16 NNSi_objSizeWTbl[3][4] = {
    { 8, 16, 32, 64 },  // Square
    { 16, 32, 32, 64 }, // Wide
    { 8, 8, 16, 32 },   // Tall
};

const u16 NNSi_objSizeHTbl[3][4] = {
    { 8, 16, 32, 64 },  // Square
    { 8, 8, 16, 32 },   // Wide
    { 16, 32, 32, 64 }, // Tall
};

void NNS_G2dSetAnimCtrlCallBackFunctor(NNSG2dAnimController *animCtrl, NNSG2dAnmCallbackType type, u32 param,
                                       NNSG2dAnmCallBackPtr pFunc) {
    animCtrl->callbackFunctor.pFunc = pFunc;
    animCtrl->callbackFunctor.param = param;
    animCtrl->callbackFunctor.type = type;
    animCtrl->callbackFunctor.frameIdx = 0;
}

void NNS_G2dSetAnimCtrlCallBackFunctorAtAnimFrame(NNSG2dAnimController *animCtrl, u32 param, NNSG2dAnmCallBackPtr pFunc,
                                                  u16 frameIdx) {
    animCtrl->callbackFunctor.type = NNS_G2D_ANMCALLBACKTYPE_SPEC_FRM;
    animCtrl->callbackFunctor.pFunc = pFunc;
    animCtrl->callbackFunctor.param = param;
    animCtrl->callbackFunctor.frameIdx = frameIdx;
}

void NNS_G2dRestartCellAnimation(NNSG2dCellAnimation *cellAnim) {
    NNS_G2dResetAnimCtrlState(&cellAnim->animCtrl);
    cellAnim->animCtrl.bActive = TRUE;
    ApplyCurrentAnimResult_(cellAnim);
}

void NNS_G2dSetCellAnimationSpeed(NNSG2dCellAnimation *cellAnim, fx32 speed) {
    cellAnim->animCtrl.speed = speed;
}

// The most cell animations a multi-cell of the bank uses
static u16 GetMCBankNumCellAnimRequired_(const NNSG2dMultiCellDataBank *mcBank) {
    u16 max = 0;
    u16 i;

    for (i = 0; i < mcBank->numMultiCellData; i++) {
        const NNSG2dMultiCellData *mcData = NNS_G2dGetMultiCellDataByIdx(mcBank, i);

        if (mcData->numCellAnim > max) {
            max = mcData->numCellAnim;
        }
    }
    return max;
}

u32 NNS_G2dGetMCWorkAreaSize(const NNSG2dMultiCellDataBank *mcBank, NNSG2dMCType mcType) {
    if (mcType == NNS_G2D_MCTYPE_SHARE_CELLANIM) {
        return GetMCBankNumCellAnimRequired_(mcBank) * sizeof(SharedCellAnim);
    } else {
        return NNS_G2dGetMCBankNumNodesRequired(mcBank) * (sizeof(NNSG2dNode) + sizeof(NNSG2dCellAnimation));
    }
}

void NNS_G2dInitMCAnimationInstance(NNSG2dMultiCellAnimation *mcAnim, void *work, const NNSG2dCellAnimBankData *anims,
                                    const NNSG2dCellDataBank *cells, const NNSG2dMultiCellDataBank *mcBank,
                                    NNSG2dMCType mcType) {
    if (mcType == NNS_G2D_MCTYPE_SHARE_CELLANIM) {
        // Cell animations for the most a multi-cell of the bank uses, shared by their index
        NNSG2dMultiCellInstance *instance = &mcAnim->multiCellInstance;
        SharedCellAnim *cellAnims;
        u16 num;
        u16 i;

        instance->mcType = NNS_G2D_MCTYPE_SHARE_CELLANIM;
        instance->pAnimDataBank = anims;
        instance->pCellAnimInstasnces = work;
        num = GetMCBankNumCellAnimRequired_(mcBank);
        cellAnims = work;
        for (i = 0; i < num; i++) {
            NNS_G2dInitCellAnimation(&cellAnims[i].cellAnim, NNS_G2dGetAnimSequenceByIdx(anims, 0), cells);
            cellAnims[i].isAssigned = TRUE;
        }
        NNS_G2dInitAnimCtrl(&mcAnim->animCtrl);
        mcAnim->pMultiCellDataBank = mcBank;
        NNSi_G2dSrtcInitControl(&mcAnim->srtCtrl, NNS_G2D_SRTCONTROLTYPE_SRT);
        mcAnim->totalVideoFrame = 0;
    } else {
        // A cell animation for each node: the work holds the most nodes of a multi-cell of the bank, and then their
        // cell animations. HeartGold's NNS_G2dInitMCAnimation sets up just this
        u16 numNodes = NNS_G2dGetMCBankNumNodesRequired(mcBank);

        NNS_G2dInitMCAnimation(mcAnim, work, (NNSG2dCellAnimation *)((NNSG2dNode *)work + numNodes), numNodes, anims,
                               cells, mcBank);
    }
}

void NNS_G2dResetMCCellAnimationAll(NNSG2dMultiCellInstance *instance) {
    u16 i;

    if (instance->mcType == NNS_G2D_MCTYPE_SHARE_CELLANIM) {
        SharedCellAnim *cellAnims = instance->pCellAnimInstasnces;

        for (i = 0; i < instance->pCurrentMultiCell->numCellAnim; i++) {
            NNS_G2dSetCellAnimationCurrentFrame(&cellAnims[i].cellAnim, 0);
        }
    } else {
        NNSG2dNode *nodes = instance->pCellAnimInstasnces;

        for (i = 0; i < instance->pCurrentMultiCell->numNodes; i++) {
            NNS_G2dSetCellAnimationCurrentFrame(nodes[i].pContent, 0);
        }
    }
}

void NNS_G2dSetMCAnimationSpeed(NNSG2dMultiCellAnimation *mcAnim, fx32 speed) {
    NNSG2dMultiCellInstance *instance = &mcAnim->multiCellInstance;
    u16 i;

    mcAnim->animCtrl.speed = speed;
    if (instance->mcType == NNS_G2D_MCTYPE_SHARE_CELLANIM) {
        SharedCellAnim *cellAnims = instance->pCellAnimInstasnces;

        for (i = 0; i < instance->pCurrentMultiCell->numCellAnim; i++) {
            NNS_G2dSetCellAnimationSpeed(&cellAnims[i].cellAnim, speed);
        }
    } else {
        NNSG2dNode *nodes = instance->pCellAnimInstasnces;

        for (i = 0; i < instance->pCurrentMultiCell->numNodes; i++) {
            NNS_G2dSetCellAnimationSpeed(nodes[i].pContent, speed);
        }
    }
}

static BOOL IsRangeFree(const u16 *owners, u16 first, u16 last) {
    u16 i;

    for (i = first; i <= last; i++) {
        if (owners[i] != OAM_MANAGER_NO_OWNER) {
            return FALSE;
        }
    }
    return TRUE;
}

// A manager of num OAMs from from, and of the affine parameters that share their OAM slots (four to each), which
// NNS_G2dApplyOamManagerToHW copies in one go
BOOL NNS_G2dGetNewOamManagerInstanceAsFastTransferMode(OamManagerInstance *man, u16 from, u16 num, int type) {
    OamManagerBuffer *buffer = &gOamBuffers[type];
    u16 last = from + (num - 1);
    u16 affineFrom = from / 4;
    u16 affineLast = affineFrom + (num / 4 - 1);

    if (!IsRangeFree(buffer->oamOwners, from, last)) {
        return FALSE;
    }
    man->managerId = gOamManagerNextId++;
    man->oam.first = from;
    man->oam.last = last;
    man->oam.next = from;
    MIi_CpuClear16(man->managerId, &buffer->oamOwners[from], (last - from + 1) * 2);
    if (!IsRangeFree(buffer->affineOwners, affineFrom, affineLast)) {
        return FALSE;
    }
    man->affine.first = affineFrom;
    man->affine.last = affineLast;
    man->affine.next = affineFrom;
    MIi_CpuClear16(man->managerId, &buffer->affineOwners[affineFrom], (affineLast - affineFrom + 1) * 2);
    man->useFastTransfer = TRUE;
    man->type = type;
    return TRUE;
}

void NNS_G2dBeginRenderingEx(NNSG2dRendererInstance *rend, u32 opzHint) {
    rend->opzHint = opzHint;
    if (opzHint & RENDERER_OPZ_TRANSLATE_ONLY) {
        gRendererWork.state.translateOnly = TRUE;
    }
    if (opzHint & RENDERER_OPZ_SINGLE_SURFACE) {
        // Begin rendering to the first surface now: DrawCellImpl_ draws to it without switching
        NNSG2dRenderSurface *surface = rend->pTargetSurfaceList;

        if (surface->bActive) {
            rend->pCurrentSurface = surface;
            NNS_G2dSetRndCoreSurface(&rend->rendererCore, &surface->coreSurface);
            if (surface->type != NNS_G2D_SURFACETYPE_MAIN3D) {
                NNS_G2dSetRndCoreOamRegisterFunc(&rend->rendererCore, surface->pFuncOamRegister,
                                                 surface->pFuncOamAffineRegister);
            }
            NNS_G2dRndCoreBeginRendering(&rend->rendererCore);
        }
    }
    NNS_G2dBeginRendering(rend);
}

void NNS_G2dDrawCell(const NNSG2dCellData *cell) {
    if (gRendererWork.state.pRenderer->spriteZoffsetStep != 0) {
        fx32 step = NNSi_G2dGetOamSoftEmuAutoZOffsetStep();

        NNSi_G2dSetOamSoftEmuAutoZOffsetFlag(TRUE);
        NNSi_G2dSetOamSoftEmuAutoZOffsetStep(gRendererWork.state.pRenderer->spriteZoffsetStep);
        DrawCellImpl_(cell);
        NNSi_G2dSetOamSoftEmuAutoZOffsetFlag(FALSE);
        NNSi_G2dSetOamSoftEmuAutoZOffsetStep(step);
        NNSi_G2dResetOamSoftEmuAutoZOffset();
    } else {
        DrawCellImpl_(cell);
    }
}

// Restarts a multi-cell animation, and each of its cell animations, from their first frames
void NNS_G2dRestartMCAnimation(NNSG2dMultiCellAnimation *mcAnim) {
    NNSG2dMultiCellInstance *instance = &mcAnim->multiCellInstance;
    u16 i;

    mcAnim->totalVideoFrame = 0;
    NNS_G2dSetAnimSequenceToMCAnimation(mcAnim, mcAnim->animCtrl.pAnimSequence);
    mcAnim->animCtrl.bActive = TRUE;
    if (instance->mcType == NNS_G2D_MCTYPE_SHARE_CELLANIM) {
        SharedCellAnim *cellAnims = instance->pCellAnimInstasnces;

        for (i = 0; i < instance->pCurrentMultiCell->numCellAnim; i++) {
            NNS_G2dRestartCellAnimation(&cellAnims[i].cellAnim);
        }
    } else {
        NNSG2dNode *nodes = instance->pCellAnimInstasnces;

        for (i = 0; i < instance->pCurrentMultiCell->numNodes; i++) {
            NNS_G2dRestartCellAnimation(nodes[i].pContent);
        }
    }
}

// Calls callback for each node of the current multi-cell, with its cell animation, until it returns FALSE. A node's
// shared cell animation is in the high byte of its attributes
void NNS_G2dTraverseMCNodes(NNSG2dMultiCellInstance *instance, NNSG2dMCTraverseNodeCallBack callback, u32 param) {
    u16 i;
    const NNSG2dMultiCellData *mcData = instance->pCurrentMultiCell;
    u16 numNodes = mcData->numNodes;

    if (instance->mcType == NNS_G2D_MCTYPE_SHARE_CELLANIM) {
        SharedCellAnim *cellAnims = instance->pCellAnimInstasnces;

        for (i = 0; i < numNodes; i++) {
            const NNSG2dMultiCellHierarchyData *node = &mcData->pHierDataArray[i];

            if (!callback(param, node, &cellAnims[(node->nodeAttr & 0xff00) >> 8].cellAnim, i)) {
                break;
            }
        }
    } else {
        NNSG2dNode *nodes = instance->pCellAnimInstasnces;

        for (i = 0; i < numNodes; i++) {
            if (!callback(param, &mcData->pHierDataArray[i], nodes[i].pContent, i)) {
                break;
            }
        }
    }
}
