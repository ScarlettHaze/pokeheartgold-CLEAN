#ifndef POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NNSYS_G3D_H
#define POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NNSYS_G3D_H

// HeartGold's nnsys/g3d.h, plus what BW2's headers name that HeartGold's leave out
#include <nnsys/gfd.h>
#include <nnsys/g3d/1mat1shp.h>
#include <nnsys/g3d/binres/res_struct.h>
#include <nnsys/g3d/binres/res_struct_accessor.h>
#include <nnsys/g3d/binres/res_struct_accessor_anm.h>
#include <nnsys/g3d/binres/res_struct_accessor_inline.h>
#include <nnsys/g3d/config.h>
#include <nnsys/g3d/gecom.h>
#include <nnsys/g3d/gecom_inline.h>
#include <nnsys/g3d/glbstate.h>
#include <nnsys/g3d/glbstate_inline.h>
#include <nnsys/g3d/kernel.h>
#include <nnsys/g3d/kernel_inline.h>
#include <nnsys/g3d/mem.h>
#include <nnsys/g3d/model.h>
#include <nnsys/g3d/model_inline.h>
#include <nnsys/g3d/util.h>
// Where HeartGold declares the rest of its NitroSystem functions
#include <nnsys/g3d_internal.h>

// From pokebw2's lib/nnsys/include/nnsys/g3d.h (stage 3)
#define NNS_G3D_SIGNATURE_BCA0 0x30414342
#define NNS_G3D_SIGNATURE_BMA0 0x30414d42
#define NNS_G3D_SIGNATURE_BMD0 0x30444d42
#define NNS_G3D_SIGNATURE_BTA0 0x30415442
#define NNS_G3D_SIGNATURE_BTP0 0x30505442
#define NNS_G3D_SIGNATURE_BTX0 0x30585442
#define NNS_G3D_SIGNATURE_BVA0 0x30415642
#define NNS_G3D_SIZE_COMBUFFER 192

typedef struct {
    u32 idx;
    u32 data[NNS_G3D_SIZE_COMBUFFER];
} NNSG3dGeBuffer;

static inline NNSG3dResMdlInfo *NNS_G3dGetMdlInfo(const NNSG3dResMdl *mdl) {
    return (NNSG3dResMdlInfo *)&mdl->info;
}

static inline void NNS_G3dGlbFrustumW(fx32 t, fx32 b, fx32 l, fx32 r, fx32 n, fx32 f, fx32 scaleW) {
    MTX_FrustumW(t, b, l, r, n, f, scaleW, &NNS_G3dGlb.projMtx);
    NNS_G3dGlb.flag &= ~(NNS_G3D_GLB_FLAG_INVPROJ_UPTODATE | NNS_G3D_GLB_FLAG_INVCAMERAPROJ_UPTODATE);
}

static inline void NNS_G3dGlbFrustum(fx32 t, fx32 b, fx32 l, fx32 r, fx32 n, fx32 f) {
    NNS_G3dGlbFrustumW(t, b, l, r, n, f, FX32_ONE);
}

static inline void NNS_G3dGlbOrthoW(fx32 t, fx32 b, fx32 l, fx32 r, fx32 n, fx32 f, fx32 scaleW) {
    MTX_OrthoW(t, b, l, r, n, f, scaleW, &NNS_G3dGlb.projMtx);
    NNS_G3dGlb.flag &= ~(NNS_G3D_GLB_FLAG_INVPROJ_UPTODATE | NNS_G3D_GLB_FLAG_INVCAMERAPROJ_UPTODATE);
}

static inline void NNS_G3dGlbPerspectiveW(fx32 fovySin, fx32 fovyCos, fx32 aspect, fx32 n, fx32 f, fx32 scaleW) {
    MTX_PerspectiveW(fovySin, fovyCos, aspect, n, f, scaleW, &NNS_G3dGlb.projMtx);
    NNS_G3dGlb.flag &= ~(NNS_G3D_GLB_FLAG_INVPROJ_UPTODATE | NNS_G3D_GLB_FLAG_INVCAMERAPROJ_UPTODATE);
}

// Not in HeartGold's NitroSystem: src/battle_gen5/nnsys brings them from pokebw2's
void NNS_G3dGlbFlushVP(void);
void NNS_G3dGlbFlushWVP(void);
NNSG3dRenderObj *NNS_G3dAllocRenderObj(NNSFndAllocator *allocator);
void NNS_G3dFreeRenderObj(NNSFndAllocator *allocator, NNSG3dRenderObj *obj);
BOOL NNS_G3dGeIsBufferExist(void);
NNSG3dGeBuffer *NNS_G3dGeReleaseBuffer(void);
void NNS_G3dGeSetBuffer(NNSG3dGeBuffer *buffer);

// Where a point of the world is on the screen (src/battle_gen5/nnsys/nnsys_g3d.c): 0 if within the viewport, or -1
int NNS_G3dWorldPosToScrPos(const VecFx32 *world, int *x, int *y);

#endif // POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NNSYS_G3D_H
