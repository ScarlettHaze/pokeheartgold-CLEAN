// NitroSystem G3D functions that Black 2's graphics code calls and HeartGold's ROM never linked. Ported from
// pokebw2's lib/nnsys/src/g3d (glbstate.c, mem.c, gecom.c), written against HeartGold's NitroSystem: its global state
// is the same struct, and its geometry command buffer is gGeBufferState.pBuffer, laid out as Black 2's NNSG3dGeBuffer
// (the count of words in use, then G3D_GE_BUFFER_WORDS of commands).
#include <nitro.h>
#include "battle_gen5/nnsys_extra.h"
#include <nnsys/fnd_internal.h>
#include <nnsys/g3d.h>
#include <nnsys/g3d_internal.h>
#include <nnsys/g3d_util_internal.h>

int MTX_Inverse33(const MtxFx33 *src, MtxFx33 *dst);

static inline void GeIdentity(void) {
    NNS_G3dGeBufferOP_N(G3OP_MTX_IDENTITY, NULL, 0);
}

static inline void GeLoadMtx43(const MtxFx43 *mtx) {
    NNS_G3dGeBufferOP_N(G3OP_MTX_LOAD_4x3, (const u32 *)mtx, 12);
}

// Sends the projection matrix with the camera matrix applied to it, then the rest of the state from cmd1: the position
// matrix starts as the identity, and gets the base transformation
void NNS_G3dGlbFlushVP(void) {
    NNS_G3dGeBufferOP_N(0x1610, &NNS_G3dGlb.mtxmode_proj, 17); // MTX_MODE and MTX_LOAD_4x4
    NNS_G3dGeMultMtx43(&NNS_G3dGlb.cameraMtx);
    NNS_G3dGeMtxMode(GX_MTXMODE_POSITION_VECTOR);
    NNS_G3dGeBufferOP_N(G3OP_MTX_IDENTITY, &NNS_G3dGlb.cmd1, 32);
    NNS_G3dGlb.flag &= ~NNS_G3D_GLB_FLAG_FLUSH_WVP;
    NNS_G3dGlb.flag |= NNS_G3D_GLB_FLAG_FLUSH_VP;
}

// Sends the projection matrix with the camera matrix and the base transformation applied to it, the inverse of the base
// rotation as the matrix the light vectors are transformed by, and the state from cmd1. prmBaseRot, prmBaseTrans and
// prmBaseScale follow each other: Black 2 names the first two prmBaseMtx
void NNS_G3dGlbFlushWVP(void) {
    MtxFx43 invBaseRot;

    NNS_G3dGeBufferOP_N(0x1610, &NNS_G3dGlb.mtxmode_proj, 17); // MTX_MODE and MTX_LOAD_4x4
    NNS_G3dGeMultMtx43(&NNS_G3dGlb.cameraMtx);
    NNS_G3dGeBufferOP_N(0x1b19, (const u32 *)&NNS_G3dGlb.prmBaseRot, 15); // MTX_MULT_4x3 and MTX_SCALE
    NNS_G3dGeMtxMode(GX_MTXMODE_POSITION_VECTOR);
    MTX_Inverse33(&NNS_G3dGlb.prmBaseRot, (MtxFx33 *)&invBaseRot); // its first three rows
    GeLoadMtx43(&invBaseRot);
    NNS_G3dGeBufferOP_N(NNS_G3dGlb.cmd1, (const u32 *)&NNS_G3dGlb.cmd1 + 1, 14);
    GeIdentity();
    NNS_G3dGeBufferOP_N(0x2a, &NNS_G3dGlb.prmTexImageParam, 1); // TEXIMAGE_PARAM
    NNS_G3dGlb.flag |= NNS_G3D_GLB_FLAG_FLUSH_WVP;
    NNS_G3dGlb.flag &= ~NNS_G3D_GLB_FLAG_FLUSH_VP;
}

NNSG3dRenderObj *NNS_G3dAllocRenderObj(NNSFndAllocator *allocator) {
    return NNS_FndAllocFromAllocator(allocator, sizeof(NNSG3dRenderObj));
}

void NNS_G3dFreeRenderObj(NNSFndAllocator *allocator, NNSG3dRenderObj *obj) {
    NNS_FndFreeToAllocator(allocator, obj);
}

BOOL NNS_G3dGeIsBufferExist(void) {
    return gGeBufferState.pBuffer != NULL;
}

u32 *NNS_G3dGeReleaseBuffer(void) {
    u32 *buf;

    NNS_G3dGeFlushBuffer();
    buf = gGeBufferState.pBuffer;
    gGeBufferState.pBuffer = NULL;
    return buf;
}

void NNS_G3dGeSetBuffer(u32 *buf) {
    if (gGeBufferState.pBuffer == NULL) {
        buf[0] = 0;
        gGeBufferState.pBuffer = buf;
    }
}
