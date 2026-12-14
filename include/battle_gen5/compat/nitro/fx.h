#ifndef POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NITRO_FX_H
#define POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NITRO_FX_H

// HeartGold's nitro/fx.h, plus what its headers leave out of the fixed-point module
#include <nitro/fx/fx.h>
#include <nitro/fx/fx_trig.h>
#include <nitro/fx/fx_mtx22.h>
#include <nitro/fx/fx_mtx33.h>
#include <nitro/fx/fx_mtx43.h>
#include <nitro/fx/fx_mtx44.h>
#include <nitro/fx/fx_vec.h>
#include <nitro/fx/fx_cp.h>

fx32 FX_Sqrt(fx32 x);

// From pokebw2's lib/nitro/include/nitro/fx.h (stage 3)
#define DEG_TO_IDX(deg) ((u16)((deg) * 0x10000 / 360))

fx32 FX_MulFunc(fx32 v1, fx32 v2);
fx32 MTX_Inverse43(const MtxFx43 *pSrc, MtxFx43 *pDst);
void MTX_FrustumW(fx32 t, fx32 b, fx32 l, fx32 r, fx32 n, fx32 f, fx32 scaleW, MtxFx44 *mtx);
u16 FX_Atan2Idx(fx32 y, fx32 x);
void MTX_Copy33To44_(const MtxFx33 *src, MtxFx44 *dst);
void MTX_Copy43To44_(const MtxFx43 *src, MtxFx44 *dst);
void MTX_Concat44(const MtxFx44 *a, const MtxFx44 *b, MtxFx44 *ab);

static inline void VEC_Set(VecFx32 *v, fx32 x, fx32 y, fx32 z) {
    v->x = x;
    v->y = y;
    v->z = z;
}

static inline void VEC_Fx16Set(VecFx16 *v, fx16 x, fx16 y, fx16 z) {
    v->x = x;
    v->y = y;
    v->z = z;
}

// From pokebw2's lib/nitro/include/nitro/fx.h (stage 3c). HeartGold's ROM has VEC_Distance, VEC_CrossProduct and
// MTX_MultVec43; src/battle_gen5/nnsys/nitro_sdk.c adds the others
fx32 VEC_Distance(const VecFx32 *a, const VecFx32 *b);
void VEC_CrossProduct(const VecFx32 *a, const VecFx32 *b, VecFx32 *axb);
void MTX_MultVec43(const VecFx32 *vec, const MtxFx43 *mtx, VecFx32 *dst);
void MTX_Scale22_(MtxFx22 *mtx, fx32 x, fx32 y);
void MTX_RotAxis43(MtxFx43 *mtx, const VecFx32 *axis, fx32 sin, fx32 cos);
u16 FX_AcosIdx(fx32 x);

#endif // POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NITRO_FX_H
