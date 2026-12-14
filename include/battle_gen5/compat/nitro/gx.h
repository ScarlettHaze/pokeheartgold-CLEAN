#ifndef POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NITRO_GX_H
#define POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NITRO_GX_H

// HeartGold's nitro/gx.h, plus what its headers leave out of the graphics module
#include <nitro/gx/gxcommon.h>
#include <nitro/gx/gx.h>
#include <nitro/gx/gx_bgcnt.h>
#include <nitro/gx/g2.h>
#include <nitro/gx/g3.h>
#include <nitro/gx/g3b.h>
#include <nitro/gx/g3x.h>
#include <nitro/gx/g3_util.h>
#include <nitro/gx/g3imm.h>
#include <nitro/gx/gx_load.h>
#include <nitro/gx/g2_oam.h>
#include <nitro/gx/gx_vramcnt.h>

void GXx_SetMasterBrightness_(vu16 *dst, s32 brightness);

static inline void GX_SetMasterBrightness(int brightness) {
    GXx_SetMasterBrightness_(&reg_GX_MASTER_BRIGHT, brightness);
}

static inline void GXS_SetMasterBrightness(int brightness) {
    GXx_SetMasterBrightness_(&reg_GXS_DB_MASTER_BRIGHT, brightness);
}

// From pokebw2's lib/nitro/include/nitro/gx.h (stage 3): OAM attributes, register packing, and the immediate
// geometry commands HeartGold's headers leave out
#define GX_OAM_ATTR01_Y_SHIFT 0
#define GX_OAM_ATTR01_RSENABLE_SHIFT 8
#define GX_OAM_ATTR01_MODE_SHIFT 10
#define GX_OAM_ATTR01_MOSAIC_SHIFT 12
#define GX_OAM_ATTR01_CM_SHIFT 13
#define GX_OAM_ATTR01_SHAPE_SHIFT 14
#define GX_OAM_ATTR01_X_SHIFT 16
#define GX_OAM_ATTR01_RS_SHIFT 25
#define GX_OAM_ATTR01_HF_SHIFT 28
#define GX_OAM_ATTR01_VF_SHIFT 29
#define GX_OAM_ATTR01_SIZE_SHIFT 30
#define GX_OAM_ATTR01_SIZE_MASK 0xc0000000
#define GX_OAM_ATTR0_SHAPE_MASK 0x0000c000
#define GX_OAM_ATTR01_SHAPE_MASK 0xc000c000
#define GX_OAM_ATTR2_NAME_SHIFT 0
#define GX_OAM_ATTR2_PRIORITY_SHIFT 10
#define GX_OAM_ATTR2_CPARAM_SHIFT 12

#define GX_POLYGON_ATTR_MISC_FAR_CLIPPING 0x1000
#define GX_POLYGON_ATTR_MISC_DISP_1DOT 0x2000
#define GX_POLYGON_ATTR_MISC_FOG 0x8000

#define GX_PACK_LIGHTCOLOR_PARAM(lightID, rgb) ((u32)(((lightID) << REG_G3_LIGHT_VECTOR_LNUM_SHIFT) | (rgb)))
#define GX_PACK_LIGHTVECTOR_PARAM(lightID, x, y, z) \
    ((u32)(((lightID) << REG_G3_LIGHT_VECTOR_LNUM_SHIFT) | GX_VECFX10(GX_FX16_FX10(x), GX_FX16_FX10(y), GX_FX16_FX10(z))))
#define GX_VECFX10(x, y, z) ((u32)(((x) & 0x3ff) | (((y) & 0x3ff) << 10) | (((z) & 0x3ff) << 20)))
#define GX_FX16_FX10(x) ((fx16)((x) >> 3))
#define GX_ST(s, t) ((u32)(u16)((s) >> 8) | ((u32)(u16)((t) >> 8) << 16))

typedef enum {
    GX_OAM_SHAPE_8x8 = (0 << GX_OAM_ATTR01_SHAPE_SHIFT) | (0 << GX_OAM_ATTR01_SIZE_SHIFT),
    GX_OAM_SHAPE_16x16 = (0 << GX_OAM_ATTR01_SHAPE_SHIFT) | (1 << GX_OAM_ATTR01_SIZE_SHIFT),
    GX_OAM_SHAPE_32x32 = (0 << GX_OAM_ATTR01_SHAPE_SHIFT) | (2 << GX_OAM_ATTR01_SIZE_SHIFT),
    GX_OAM_SHAPE_64x64 = (0 << GX_OAM_ATTR01_SHAPE_SHIFT) | (3 << GX_OAM_ATTR01_SIZE_SHIFT),
    GX_OAM_SHAPE_16x8 = (1 << GX_OAM_ATTR01_SHAPE_SHIFT) | (0 << GX_OAM_ATTR01_SIZE_SHIFT),
    GX_OAM_SHAPE_32x8 = (1 << GX_OAM_ATTR01_SHAPE_SHIFT) | (1 << GX_OAM_ATTR01_SIZE_SHIFT),
    GX_OAM_SHAPE_32x16 = (1 << GX_OAM_ATTR01_SHAPE_SHIFT) | (2 << GX_OAM_ATTR01_SIZE_SHIFT),
    GX_OAM_SHAPE_64x32 = (1 << GX_OAM_ATTR01_SHAPE_SHIFT) | (3 << GX_OAM_ATTR01_SIZE_SHIFT),
    GX_OAM_SHAPE_8x16 = (2 << GX_OAM_ATTR01_SHAPE_SHIFT) | (0 << GX_OAM_ATTR01_SIZE_SHIFT),
    GX_OAM_SHAPE_8x32 = (2 << GX_OAM_ATTR01_SHAPE_SHIFT) | (1 << GX_OAM_ATTR01_SIZE_SHIFT),
    GX_OAM_SHAPE_16x32 = (2 << GX_OAM_ATTR01_SHAPE_SHIFT) | (2 << GX_OAM_ATTR01_SIZE_SHIFT),
    GX_OAM_SHAPE_32x64 = (2 << GX_OAM_ATTR01_SHAPE_SHIFT) | (3 << GX_OAM_ATTR01_SIZE_SHIFT),
} GXOamShape;

typedef enum {
    GX_OAM_COLORMODE_16 = 0,
    GX_OAM_COLORMODE_256 = 1,
} GXOamColorMode;

typedef enum {
    GX_OAM_EFFECT_NONE = 0,
    GX_OAM_EFFECT_FLIP_H = 1 << GX_OAM_ATTR01_HF_SHIFT,
    GX_OAM_EFFECT_FLIP_V = 1 << GX_OAM_ATTR01_VF_SHIFT,
    GX_OAM_EFFECT_FLIP_HV = (1 << GX_OAM_ATTR01_HF_SHIFT) | (1 << GX_OAM_ATTR01_VF_SHIFT),
    GX_OAM_EFFECT_AFFINE = 1 << GX_OAM_ATTR01_RSENABLE_SHIFT,
    GX_OAM_EFFECT_NODISPLAY = 2 << GX_OAM_ATTR01_RSENABLE_SHIFT,
    GX_OAM_EFFECT_AFFINE_DOUBLE = 3 << GX_OAM_ATTR01_RSENABLE_SHIFT,
} GXOamEffect;

typedef enum {
    GX_OBJVRAMMODE_BMP_2D_W128 = 0x00000000,
    GX_OBJVRAMMODE_BMP_2D_W256 = 0x00000020,
    GX_OBJVRAMMODE_BMP_1D_128K = 0x00000040,
} GXOBJVRamModeBmp;

static inline void G2_SetOBJAttr(GXOamAttr *oam, int x, int y, int priority, GXOamMode mode, BOOL mosaic,
                                 GXOamEffect effect, GXOamShape shape, GXOamColorMode color, int charName, int cParam,
                                 int rsParam) {
    oam->attr01 = (u32)(shape | ((y & 0xff) << GX_OAM_ATTR01_Y_SHIFT) | (mode << GX_OAM_ATTR01_MODE_SHIFT) |
                        (mosaic << GX_OAM_ATTR01_MOSAIC_SHIFT) | effect | (color << GX_OAM_ATTR01_CM_SHIFT) |
                        ((x & 0x1ff) << GX_OAM_ATTR01_X_SHIFT) | (rsParam << GX_OAM_ATTR01_RS_SHIFT));
    oam->attr2 = (u16)((charName << GX_OAM_ATTR2_NAME_SHIFT) | (priority << GX_OAM_ATTR2_PRIORITY_SHIFT) |
                       (cParam << GX_OAM_ATTR2_CPARAM_SHIFT));
}

static inline void GXS_SetOBJVRamModeBmp(GXOBJVRamModeBmp mode) {
    reg_GXS_DB_DISPCNT = (u32)((reg_GXS_DB_DISPCNT & ~REG_GX_DISPCNT_OBJMAP_BM_MASK) | mode);
}

static inline void GX_SetCapture(GXCaptureSize sz, GXCaptureMode mode, GXCaptureSrcA a, GXCaptureSrcB b,
                                 GXCaptureDest dest, int eva, int evb) {
    reg_GX_DISPCAPCNT = REG_GX_DISPCAPCNT_E_MASK | (mode << REG_GX_DISPCAPCNT_MOD_SHIFT) |
                        (b << REG_GX_DISPCAPCNT_SRCB_SHIFT) | (a << REG_GX_DISPCAPCNT_SRCA_SHIFT) |
                        (sz << REG_GX_DISPCAPCNT_WSIZE_SHIFT) | (dest << REG_GX_DISPCAPCNT_DEST_SHIFT) |
                        (evb << REG_GX_DISPCAPCNT_EVB_SHIFT) | (eva << REG_GX_DISPCAPCNT_EVA_SHIFT);
}

static inline void G3_Begin(GXBegin primitive) {
    reg_G3_BEGIN_VTXS = (u32)primitive;
}

static inline void G3_End(void) {
    reg_G3_END_VTXS = 0;
}

static inline void G3_Color(GXRgb rgb) {
    reg_G3_COLOR = rgb;
}

static inline void G3_LightColor(GXLightId lightID, GXRgb rgb) {
    reg_G3_LIGHT_COLOR = GX_PACK_LIGHTCOLOR_PARAM(lightID, rgb);
}

static inline void G3_LightVector(GXLightId lightID, fx16 x, fx16 y, fx16 z) {
    reg_G3_LIGHT_VECTOR = GX_PACK_LIGHTVECTOR_PARAM(lightID, x, y, z);
}

static inline void G3_Normal(fx16 x, fx16 y, fx16 z) {
    reg_G3_NORMAL = GX_VECFX10(GX_FX16_FX10(x), GX_FX16_FX10(y), GX_FX16_FX10(z));
}

static inline void G3_Scale(fx32 x, fx32 y, fx32 z) {
    reg_G3_MTX_SCALE = (u32)x;
    reg_G3_MTX_SCALE = (u32)y;
    reg_G3_MTX_SCALE = (u32)z;
}

static inline void G3_TexCoord(fx32 s, fx32 t) {
    reg_G3_TEXCOORD = GX_ST(s, t);
}

static inline void G3_Vtx(fx16 x, fx16 y, fx16 z) {
    reg_G3_VTX_16 = (u32)((u16)x | ((u16)y << 16));
    reg_G3_VTX_16 = (u32)(u16)z;
}

void G3_MultTransMtx33(const MtxFx33 *mtx, const VecFx32 *trans);
u32 G3X_GetBoxTestResult(u32 *result);
void G3i_LookAt_(const VecFx32 *camPos, const VecFx32 *camUp, const VecFx32 *target, BOOL isLoad, MtxFx43 *mtx);


static inline void G3_StoreMtx(int num) {
    reg_G3_MTX_STORE = (u32)num;
}

static inline void G3_RestoreMtx(int num) {
    reg_G3_MTX_RESTORE = (u32)num;
}

void G3_MultMtx44(const MtxFx44 *mtx);

// From pokebw2's lib/nitro/include/nitro/gx.h (stage 3c): register inlines HeartGold's trimmed headers leave out

// The BG control's screen and character base for an offset into BG VRAM
#define GX_BG_SCRBASE(offset) ((offset) / 0x800)
#define GX_BG_CHARBASE(offset) ((offset) / 0x4000)

// Whether the display is in a line's H-blank
static inline s32 GX_IsHBlank(void) {
    return reg_GX_DISPSTAT & REG_GX_DISPSTAT_HBLK_MASK;
}

#define REG_G2_MOSAIC_BGVSIZE_SHIFT 4

static inline void G2_SetBGMosaicSize(int hSize, int vSize) {
    *(vu8 *)REG_MOSAIC_ADDR = (u8)(hSize | (vSize << REG_G2_MOSAIC_BGVSIZE_SHIFT));
}

static inline void G2S_SetBGMosaicSize(int hSize, int vSize) {
    *(vu8 *)REG_DB_MOSAIC_ADDR = (u8)(hSize | (vSize << REG_G2_MOSAIC_BGVSIZE_SHIFT));
}

// The planes inside a window or outside all of them (HeartGold's GXWndPlane, one byte of the window registers):
// WININ holds window 0's then window 1's, WINOUT the outside's then the OBJ window's

static inline GXWndPlane G2_GetWnd0InsidePlane(void) {
    return *(volatile GXWndPlane *)&reg_G2_WININ;
}

static inline GXWndPlane G2_GetWnd1InsidePlane(void) {
    return *((volatile GXWndPlane *)&reg_G2_WININ + 1);
}

static inline GXWndPlane G2_GetWndOutsidePlane(void) {
    return *(volatile GXWndPlane *)&reg_G2_WINOUT;
}

static inline GXWndPlane G2S_GetWnd0InsidePlane(void) {
    return *(volatile GXWndPlane *)&reg_G2S_DB_WININ;
}

static inline GXWndPlane G2S_GetWnd1InsidePlane(void) {
    return *((volatile GXWndPlane *)&reg_G2S_DB_WININ + 1);
}

static inline GXWndPlane G2S_GetWndOutsidePlane(void) {
    return *(volatile GXWndPlane *)&reg_G2S_DB_WINOUT;
}

#endif // POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NITRO_GX_H
