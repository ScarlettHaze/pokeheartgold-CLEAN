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

// NitroSDK's, in HeartGold's ROM but not its headers
void MTX_MultVec43(const VecFx32 *vec, const MtxFx43 *mtx, VecFx32 *dst);

// From pokebw2's lib/nnsys/src/g3d/util.c (stage 3c): where a point of the world is on the screen, 0 if it is within
// the viewport, or -1. The point goes through the camera matrix and then the projection matrix, and its x and y are
// divided by the w that comes out; they become the fractions of the viewport's width and height that the point is at
int NNS_G3dWorldPosToScrPos(const VecFx32 *world, int *x, int *y) {
    const MtxFx44 *proj = &NNS_G3dGlb.projMtx;
    VecFx32 view;
    fx32 w;
    fx32 clipX;
    fx32 clipY;
    fx64c invW;
    fx32 fracX;
    fx32 fracY;
    int result;
    int x1;
    int y1;
    int x2;
    int y2;
    int width;
    int height;

    MTX_MultVec43(world, &NNS_G3dGlb.cameraMtx, &view);
    w = (fx32)(((fx64)view.x * proj->m[0][3] + (fx64)view.y * proj->m[1][3] + (fx64)view.z * proj->m[2][3]) >>
               FX32_SHIFT);
    w += proj->m[3][3];
    FX_InvAsync(w);
    clipX = (fx32)(((fx64)view.x * proj->m[0][0] + (fx64)view.y * proj->m[1][0] + (fx64)view.z * proj->m[2][0]) >>
                   FX32_SHIFT);
    clipX += proj->m[3][0];
    clipY = (fx32)(((fx64)view.x * proj->m[0][1] + (fx64)view.y * proj->m[1][1] + (fx64)view.z * proj->m[2][1]) >>
                   FX32_SHIFT);
    clipY += proj->m[3][1];
    invW = FX_GetDivResultFx64c();
    fracX = (FX_Mul32x64cInline(clipX, invW) + FX32_ONE) / 2;
    fracY = (FX_Mul32x64cInline(clipY, invW) + FX32_ONE) / 2;
    if (fracX < 0 || fracY < 0 || fracX > FX32_ONE || fracY > FX32_ONE) {
        result = -1;
    } else {
        result = 0;
    }
    // The viewport's y counts up from the bottom of the screen, whose last line is 191
    NNS_G3dGlbGetViewPort(&x1, &y1, &x2, &y2);
    width = x2 - x1;
    height = y2 - y1;
    *x = x1 + ((fracX * width + FX32_HALF) >> FX32_SHIFT);
    *y = 191 - y1 - ((fracY * height + FX32_HALF) >> FX32_SHIFT);
    return result;
}
