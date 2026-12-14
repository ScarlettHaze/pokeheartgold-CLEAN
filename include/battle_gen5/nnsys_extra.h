#ifndef POKEHEARTGOLD_BATTLE_GEN5_NNSYS_EXTRA_H
#define POKEHEARTGOLD_BATTLE_GEN5_NNSYS_EXTRA_H

// The NitroSDK and NitroSystem functions that HeartGold's ROM never linked and the GEN5_BATTLE build adds
// (src/battle_gen5/nnsys), in HeartGold's names for their types. Black 2's code sees them through
// include/battle_gen5/compat, in its own names.
#include <nitro.h>
#include <nnsys/fnd_internal.h>
#include <nnsys/g2d_internal.h>
#include <nnsys/g3d/kernel.h>

// nitro_sdk.c
fx32 FX_MulFunc(fx32 v1, fx32 v2);
void G3_MultTransMtx33(const MtxFx33 *mtx, const VecFx32 *trans);
void MTX_FrustumW(fx32 t, fx32 b, fx32 l, fx32 r, fx32 n, fx32 f, fx32 scaleW, MtxFx44 *mtx);
void G3_MultMtx44(const MtxFx44 *mtx);
void MTX_Copy33To44_(const MtxFx33 *src, MtxFx44 *dst);
void MTX_Scale22_(MtxFx22 *mtx, fx32 x, fx32 y);
void MTX_RotAxis43(MtxFx43 *mtx, const VecFx32 *axis, fx32 sin, fx32 cos);
u16 FX_AcosIdx(fx32 x);

// nnsys_g2d.c
extern const u16 NNSi_objSizeWTbl[3][4];
extern const u16 NNSi_objSizeHTbl[3][4];
void NNS_G2dSetAnimCtrlCallBackFunctor(NNSG2dAnimController *animCtrl, NNSG2dAnmCallbackType type, u32 param,
                                       NNSG2dAnmCallBackPtr pFunc);
void NNS_G2dSetAnimCtrlCallBackFunctorAtAnimFrame(NNSG2dAnimController *animCtrl, u32 param, NNSG2dAnmCallBackPtr pFunc,
                                                  u16 frameIdx);
void NNS_G2dRestartCellAnimation(NNSG2dCellAnimation *cellAnim);
void NNS_G2dSetCellAnimationSpeed(NNSG2dCellAnimation *cellAnim, fx32 speed);
u32 NNS_G2dGetMCWorkAreaSize(const NNSG2dMultiCellDataBank *mcBank, NNSG2dMCType mcType);
void NNS_G2dInitMCAnimationInstance(NNSG2dMultiCellAnimation *mcAnim, void *work, const NNSG2dCellAnimBankData *anims,
                                    const NNSG2dCellDataBank *cells, const NNSG2dMultiCellDataBank *mcBank,
                                    NNSG2dMCType mcType);
void NNS_G2dResetMCCellAnimationAll(NNSG2dMultiCellInstance *instance);
void NNS_G2dSetMCAnimationSpeed(NNSG2dMultiCellAnimation *mcAnim, fx32 speed);
typedef BOOL (*NNSG2dMCTraverseNodeCallBack)(u32 param, const NNSG2dMultiCellHierarchyData *node,
                                             NNSG2dCellAnimation *cellAnim, u16 nodeIdx);
void NNS_G2dRestartMCAnimation(NNSG2dMultiCellAnimation *mcAnim);
void NNS_G2dTraverseMCNodes(NNSG2dMultiCellInstance *instance, NNSG2dMCTraverseNodeCallBack callback, u32 param);
BOOL NNS_G2dGetNewOamManagerInstanceAsFastTransferMode(OamManagerInstance *man, u16 from, u16 num, int type);

// nnsys_g3d.c
void NNS_G3dGlbFlushVP(void);
void NNS_G3dGlbFlushWVP(void);
NNSG3dRenderObj *NNS_G3dAllocRenderObj(NNSFndAllocator *allocator);
void NNS_G3dFreeRenderObj(NNSFndAllocator *allocator, NNSG3dRenderObj *obj);
BOOL NNS_G3dGeIsBufferExist(void);
u32 *NNS_G3dGeReleaseBuffer(void);
void NNS_G3dGeSetBuffer(u32 *buf);
int NNS_G3dWorldPosToScrPos(const VecFx32 *world, int *x, int *y);

// nnsys_snd.c
struct NNSSndHandle;
void NNS_SndPlayerSetTrackModDepth(struct NNSSndHandle *handle, u16 trackBitMask, int depth);
void NNS_SndPlayerSetTrackModSpeed(struct NNSSndHandle *handle, u16 trackBitMask, int speed);

#endif // POKEHEARTGOLD_BATTLE_GEN5_NNSYS_EXTRA_H
