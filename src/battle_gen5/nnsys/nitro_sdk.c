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

// From pokebw2's lib/nitro/src/fx (stage 3c): fx_mtx22.c's MTX_Scale22_ (assembly there, C here), fx_mtx33.c's
// MTX_RotAxis33 for fx_mtx43.c's MTX_RotAxis43, and FX_AcosIdx, a binary search of the cosines in FX_SinCosTable_
void MTX_Scale22_(MtxFx22 *mtx, fx32 x, fx32 y) {
    mtx->_00 = x;
    mtx->_01 = 0;
    mtx->_10 = 0;
    mtx->_11 = y;
}

static void MTX_RotAxis33(MtxFx33 *mtx, const VecFx32 *axis, fx32 sin, fx32 cos) {
    fx64 omc = FX32_ONE - cos;
    fx64 x = axis->x;
    fx64 y = axis->y;
    fx64 z = axis->z;
    fx32 axisTerm;
    fx32 sinTerm;

    axisTerm = (fx32)((x * x * omc) >> 24);
    mtx->m[0][0] = axisTerm + cos;
    axisTerm = (fx32)((y * y * omc) >> 24);
    mtx->m[1][1] = axisTerm + cos;
    axisTerm = (fx32)((z * z * omc) >> 24);
    mtx->m[2][2] = axisTerm + cos;
    axisTerm = (fx32)((omc * x * y) >> 24);
    sinTerm = (fx32)(((fx64)sin * z) >> FX32_SHIFT);
    mtx->m[0][1] = axisTerm + sinTerm;
    mtx->m[1][0] = axisTerm - sinTerm;
    axisTerm = (fx32)((omc * x * z) >> 24);
    sinTerm = (fx32)(((fx64)sin * y) >> FX32_SHIFT);
    mtx->m[0][2] = axisTerm - sinTerm;
    mtx->m[2][0] = axisTerm + sinTerm;
    axisTerm = (fx32)((omc * y * z) >> 24);
    sinTerm = (fx32)(((fx64)sin * x) >> FX32_SHIFT);
    mtx->m[1][2] = axisTerm + sinTerm;
    mtx->m[2][1] = axisTerm - sinTerm;
}

void MTX_RotAxis43(MtxFx43 *mtx, const VecFx32 *axis, fx32 sin, fx32 cos) {
    MtxFx33 rot;
    int i;
    int j;

    MTX_RotAxis33(&rot, axis, sin, cos);
    for (i = 0; i < 3; i++) {
        for (j = 0; j < 3; j++) {
            mtx->m[i][j] = rot.m[i][j];
        }
    }
    mtx->_30 = 0;
    mtx->_31 = 0;
    mtx->_32 = 0;
}

u16 FX_AcosIdx(fx32 x) {
    int lo;
    int hi;
    int mid = 0;
    fx16 key;

    if (x >= 0) {
        lo = 0;
        hi = 1 << 10;
    } else {
        lo = 1 << 10;
        hi = lo * 2;
    }
    key = (fx16)x;
    while (lo <= hi) {
        mid = (lo + hi) / 2;
        if (key == FX_SinCosTable_[mid * 2 + 1]) {
            break;
        }
        if (FX_SinCosTable_[mid * 2 + 1] < key) {
            hi = mid - 1;
        } else {
            lo = mid + 1;
        }
    }
    return (u16)(((mid * 2 + 1) << 16) / 0x2000);
}
