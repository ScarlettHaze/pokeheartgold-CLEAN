// NitroSDK functions that Black 2's graphics code calls and HeartGold's ROM never linked. Ported from pokebw2's
// lib/nitro (fx/fx.c, fx/fx_mtx44.c, gx/g3imm.c), written against HeartGold's SDK headers.
#include <nitro.h>
#include "battle_gen5/nnsys_extra.h"
#include <nnsys/g3d_util_internal.h>

static inline void CP_SetDivImm64_32(u64 numer, u32 denom) {
    *(u64 *)REG_DIV_NUMER_ADDR = numer;
    *(u64 *)REG_DIV_DENOM_ADDR = denom;
}

fx32 FX_MulFunc(fx32 v1, fx32 v2) {
    return (fx32)(((fx64)v1 * v2 + 0x800LL) >> FX32_SHIFT);
}

void G3_MultTransMtx33(const MtxFx33 *mtx, const VecFx32 *trans) {
    reg_G3X_GXFIFO = G3OP_MTX_MULT_4x3;
    MI_Copy36B(mtx, (void *)&reg_G3X_GXFIFO);
    reg_G3X_GXFIFO = trans->x;
    reg_G3X_GXFIFO = trans->y;
    reg_G3X_GXFIFO = trans->z;
}

// A projection matrix for the view frustum, its w scaled by scaleW. The divider works on the next reciprocal while
// the current one is used
void MTX_FrustumW(fx32 t, fx32 b, fx32 l, fx32 r, fx32 n, fx32 f, fx32 scaleW, MtxFx44 *mtx) {
    fx64c invWidth;
    fx64c invHeight;
    fx64c invDepth;
    fx32 n2;

    FX_InvAsync(r - l);
    n2 = n * 2;
    mtx->m[0][1] = 0;
    mtx->m[0][2] = 0;
    mtx->m[0][3] = 0;
    mtx->m[1][0] = 0;
    mtx->m[1][2] = 0;
    mtx->m[1][3] = 0;
    mtx->m[2][3] = -scaleW;
    mtx->m[3][0] = 0;
    mtx->m[3][1] = 0;
    mtx->m[3][3] = 0;
    invWidth = FX_GetDivResultFx64c();
    CP_SetDivImm64_32((u64)FX32_ONE << 32, (u32)(t - b));
    if (scaleW != FX32_ONE) {
        invWidth = invWidth * scaleW / FX32_ONE;
    }
    mtx->m[0][0] = (fx32)((invWidth * n2 + 0x80000000LL) >> 32);
    invHeight = FX_GetDivResultFx64c();
    CP_SetDivImm64_32((u64)FX32_ONE << 32, (u32)(n - f));
    if (scaleW != FX32_ONE) {
        invHeight = invHeight * scaleW / FX32_ONE;
    }
    mtx->m[1][1] = (fx32)((invHeight * n2 + 0x80000000LL) >> 32);
    mtx->m[2][0] = (fx32)((invWidth * (r + l) + 0x80000000LL) >> 32);
    mtx->m[2][1] = (fx32)((invHeight * (t + b) + 0x80000000LL) >> 32);
    invDepth = FX_GetDivResultFx64c();
    if (scaleW != FX32_ONE) {
        invDepth = invDepth * scaleW / FX32_ONE;
    }
    mtx->m[2][2] = (fx32)((invDepth * (f + n) + 0x80000000LL) >> 32);
    mtx->m[3][2] = (fx32)((invDepth * FX_Mul(n2, f) + 0x80000000LL) >> 32);
}

void G3_MultMtx44(const MtxFx44 *mtx) {
    int i;

    reg_G3X_GXFIFO = G3OP_MTX_MULT_4x4;
    for (i = 0; i < 16; i++) {
        reg_G3X_GXFIFO = mtx->a[i];
    }
}

// The 4x4 matrix of a 3x3 one: no translation, w 1 (in C here; the SDK's is assembly)
void MTX_Copy33To44_(const MtxFx33 *src, MtxFx44 *dst) {
    int row;
    int col;

    for (row = 0; row < 3; row++) {
        for (col = 0; col < 3; col++) {
            dst->m[row][col] = src->m[row][col];
        }
        dst->m[row][3] = 0;
    }
    dst->m[3][0] = 0;
    dst->m[3][1] = 0;
    dst->m[3][2] = 0;
    dst->m[3][3] = FX32_ONE;
}
