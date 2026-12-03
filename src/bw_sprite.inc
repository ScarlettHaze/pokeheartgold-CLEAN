// Black/White's animated sprites (BW_ANIMATED_SPRITES), included by pokepic.c.
//
// bw_pokegra.narc (files/species_expansion/bw_pokegra.bin, made by tools/scripts/make_bw_pokegra.py) has the members
// of pokegra.narc, six per species: back female, back male, front female, front male, normal palette, shiny palette,
// each LZ-compressed. A sprite member holds the Black/White sprite: a bitmap of its parts, its cells (parts put
// together), its cell animations and its multi-cell (whole sprite) animation. A female member is empty when the
// species looks the same either way, and every member of a species without a Black/White sprite is empty.
//
// Like Black/White, a pic draws each part as its own quad, moved, turned and scaled by the animation, from the
// sprite's bitmap in texture VRAM. That needs 16 KB of texture VRAM per pic besides the pics' own
// (PokepicManager_SetBwTexture; the battle sets it). Without it, or while a pic is partly hidden (POKEPIC_VISIBLE) or
// mosaic, the pose is drawn into the pic's 80x80 picture instead each time it changes.

typedef struct BwSpriteHeader {
    s16 originX; // the sprite's origin (its feet) in the 80x80 picture
    s16 originY;
    u8 scale16; // size shown, in sixteenths, around the origin (back sprites twice their size)
    u8 anchorX; // (the same as the origin)
    u8 anchorY;
    u8 tileRows; // the bitmap's height, in rows of 8 pixels
    u16 counts[8];  // objects, cells, sequences, frames, multi-cells, nodes, multi-cell frames
    u32 offsets[8]; // of the same, then the bitmap
} BwSpriteHeader;

enum BwSpriteBlock {
    BW_OBJECTS,
    BW_CELLS,
    BW_SEQUENCES,
    BW_FRAMES,
    BW_MULTI_CELLS,
    BW_NODES,
    BW_MULTI_FRAMES,
    BW_BITMAP,
};

typedef struct BwSpriteObject {
    s16 x; // top left, from the cell's origin
    s16 y;
    u8 width;
    u8 height;
    u8 flags; // 1 horizontal flip, 2 vertical flip
    u8 padding_07;
    u16 u; // where its pixels are in the bitmap
    u16 v;
} BwSpriteObject;

typedef struct BwSpriteCell {
    u16 firstObject; // stored bottom first: the last is on top
    u16 numObjects;
} BwSpriteCell;

typedef struct BwSpriteSequence {
    u16 firstFrame;
    u16 numFrames;
    u16 duration;
    u16 padding_06;
} BwSpriteSequence;

typedef struct BwSpriteFrame {
    u16 cell;
    u16 duration;
    u16 rotation;
    s16 scaleX; // fx16
    s16 scaleY;
    s16 x;
    s16 y;
} BwSpriteFrame;

typedef struct BwSpriteMultiCell {
    u16 firstNode; // stored bottom first: the last is on top
    u16 numNodes;
} BwSpriteMultiCell;

typedef struct BwSpriteNode {
    u16 sequence;
    s16 x;
    s16 y;
    u16 padding_06;
} BwSpriteNode;

typedef struct BwSpriteMultiFrame {
    u16 multiCell;
    u16 duration;
} BwSpriteMultiFrame;

#define BW_SPRITE_MEMBERS  (650 * 6)
#define BW_PIC_SIZE        80
#define BW_BITMAP_WIDTH    256
#define BW_TEXTURE_PER_PIC 0x4000 // a 256x128 4bpp bitmap

#define BwSprite_Block(data, type, block) ((const type *)((const u8 *)(data) + ((const BwSpriteHeader *)(data))->offsets[block]))

// An uncompressed member of bw_pokegra.narc.
static void *BwSprite_LoadMember(int member, enum HeapID heapID) {
    void *compressed = AllocAtEndAndReadWholeNarcMemberByIdPair(NARC_poketool_pokegra_bw_pokegra, member, heapID);
    void *data = Heap_Alloc(heapID, MI_GetUncompressedSize(compressed));
    MI_UncompressLZ8(compressed, data);
    Heap_Free(compressed);
    return data;
}

// The bw_pokegra.narc member with the Black/White sprite of the picture, or -1.
static int BwSprite_GetMember(PokepicTemplate *template) {
    int member = template->charDataID;
    if (template->narcID != NARC_poketool_pokegra_pokegra || member >= BW_SPRITE_MEMBERS || member % 6 >= 4) {
        return -1;
    }
    if (GetNarcMemberSizeByIdPair(NARC_poketool_pokegra_bw_pokegra, member) == 0 && member % 2 == 0) {
        ++member; // looks the same as the male
    }
    if (GetNarcMemberSizeByIdPair(NARC_poketool_pokegra_bw_pokegra, member) == 0) {
        return -1;
    }
    return member;
}

static const BwSpriteMultiCell *BwSprite_GetMultiCell(const void *data, u32 time, u32 *pLocalTime) {
    const BwSpriteHeader *header = data;
    const BwSpriteMultiFrame *multiFrames = BwSprite_Block(data, BwSpriteMultiFrame, BW_MULTI_FRAMES);
    u32 total = 0;
    int i;
    for (i = 0; i < header->counts[BW_MULTI_FRAMES]; ++i) {
        total += multiFrames[i].duration;
    }
    time %= total;
    for (i = 0; i < header->counts[BW_MULTI_FRAMES] - 1 && time >= multiFrames[i].duration; ++i) {
        time -= multiFrames[i].duration;
    }
    *pLocalTime = time;
    return BwSprite_Block(data, BwSpriteMultiCell, BW_MULTI_CELLS) + multiFrames[i].multiCell;
}

static const BwSpriteFrame *BwSprite_GetFrame(const void *data, int sequence, u32 time) {
    const BwSpriteSequence *seq = BwSprite_Block(data, BwSpriteSequence, BW_SEQUENCES) + sequence;
    const BwSpriteFrame *frames = BwSprite_Block(data, BwSpriteFrame, BW_FRAMES);
    int i;
    time %= seq->duration;
    for (i = seq->firstFrame; i < seq->firstFrame + seq->numFrames - 1 && time >= frames[i].duration; ++i) {
        time -= frames[i].duration;
    }
    return &frames[i];
}

// A number that changes when the pose does.
static u32 BwSprite_GetPose(const void *data, u32 time) {
    u32 localTime;
    const BwSpriteMultiCell *multiCell = BwSprite_GetMultiCell(data, time, &localTime);
    const BwSpriteNode *nodes = BwSprite_Block(data, BwSpriteNode, BW_NODES) + multiCell->firstNode;
    u32 pose = (u32)multiCell;
    for (int i = 0; i < multiCell->numNodes; ++i) {
        pose = pose * 33 + (u32)BwSprite_GetFrame(data, nodes[i].sequence, localTime);
    }
    return pose;
}

// Whether the pic is drawn as Black/White draws it, part by part, rather than as a picture.
static BOOL BwSprite_DrawsParts(PokepicManager *pokepicManager, int i) {
    Pokepic *pic = &pokepicManager->pics[i];
    return pokepicManager->bwTexBase != 0 && pokepicManager->bw[i].data != NULL && (pokepicManager->bwTexReady & (1 << i)) && !pic->drawParam.visible && pic->drawParam.mosaic == 0;
}

// ---- Drawing into the 80x80 picture ----

static void BwSprite_DrawObjectInPicture(const void *data, const BwSpriteObject *obj, const BwSpriteFrame *frame, int nodeX, int nodeY, u8 *dest) {
    const BwSpriteHeader *header = data;
    const u8 *bitmap = BwSprite_Block(data, u8, BW_BITMAP);
    s64 c = FX_CosIdx(frame->rotation);
    s64 s = FX_SinIdx(frame->rotation);
    s64 sx = frame->scaleX;
    s64 sy = frame->scaleY;
    s32 moveX = nodeX + frame->x + header->originX;
    s32 moveY = nodeY + frame->y + header->originY;
    s32 x0, y0, x1, y1;
    int k;

    if (sx == 0 || sy == 0) {
        return;
    }

    // Where the object lands in the picture: its corners, in 1/4096 pixel.
    x0 = y0 = 0x7FFFFFFF;
    x1 = y1 = -0x7FFFFFFF;
    for (k = 0; k < 4; ++k) {
        s64 u = (s64)(obj->x + (k & 1 ? obj->width : 0)) * sx;
        s64 v = (s64)(obj->y + (k & 2 ? obj->height : 0)) * sy;
        s32 px = (s32)(((c * u - s * v) >> FX32_SHIFT) + ((s64)moveX << FX32_SHIFT));
        s32 py = (s32)(((s * u + c * v) >> FX32_SHIFT) + ((s64)moveY << FX32_SHIFT));
        if (px < x0) {
            x0 = px;
        }
        if (px > x1) {
            x1 = px;
        }
        if (py < y0) {
            y0 = py;
        }
        if (py > y1) {
            y1 = py;
        }
    }
    x0 = (x0 >> FX32_SHIFT) - 1;
    y0 = (y0 >> FX32_SHIFT) - 1;
    x1 = (x1 >> FX32_SHIFT) + 2;
    y1 = (y1 >> FX32_SHIFT) + 2;
    if (x0 < 0) {
        x0 = 0;
    }
    if (y0 < 0) {
        y0 = 0;
    }
    if (x1 > BW_PIC_SIZE) {
        x1 = BW_PIC_SIZE;
    }
    if (y1 > BW_PIC_SIZE) {
        y1 = BW_PIC_SIZE;
    }
    if (x0 >= x1 || y0 >= y1) {
        return;
    }

    // Each picture pixel back to the object's pixels: u, v in 1/65536 pixel, stepped per picture pixel.
    {
        s64 wx = ((((s64)x0 * 2 + 1) << 16) >> 1) - ((s64)moveX << 16);
        s64 wy = ((((s64)y0 * 2 + 1) << 16) >> 1) - ((s64)moveY << 16);
        s32 duX = (s32)((c << 16) / sx);
        s32 duY = (s32)((s << 16) / sx);
        s32 dvX = (s32)((-s << 16) / sy);
        s32 dvY = (s32)((c << 16) / sy);
        s32 rowU = (s32)((c * wx + s * wy) / sx) - (obj->x << 16);
        s32 rowV = (s32)((-s * wx + c * wy) / sy) - (obj->y << 16);
        u32 width = obj->width;
        u32 height = obj->height;
        int px, py;

        for (py = y0; py < y1; ++py) {
            s32 u = rowU;
            s32 v = rowV;
            u8 *row = dest + py * BW_PIC_SIZE;
            for (px = x0; px < x1; ++px) {
                u32 i = (u32)(u >> 16);
                u32 j = (u32)(v >> 16);
                if (i < width && j < height) {
                    u8 color;
                    if (obj->flags & 1) {
                        i = width - 1 - i;
                    }
                    if (obj->flags & 2) {
                        j = height - 1 - j;
                    }
                    i += obj->u;
                    color = bitmap[(obj->v + j) * (BW_BITMAP_WIDTH / 2) + i / 2];
                    color = (i & 1) ? color >> 4 : color & 0xF;
                    if (color != 0) {
                        if (px & 1) {
                            row[px / 2] = (row[px / 2] & 0x0F) | (color << 4);
                        } else {
                            row[px / 2] = (row[px / 2] & 0xF0) | color;
                        }
                    }
                }
                u += duX;
                v += dvX;
            }
            rowU += duY;
            rowV += dvY;
        }
    }
}

// Draws the pose at the time into dest as this game's sprite pictures are laid out: 80 rows of 80 bytes, the two
// frames side by side (both the same pose). The picture is at the sprite's size; back sprites are shown larger
// (BwSprite_Place).
static void BwSprite_DrawPicture(const void *data, u32 time, u8 *dest) {
    u32 localTime;
    const BwSpriteMultiCell *multiCell = BwSprite_GetMultiCell(data, time, &localTime);
    const BwSpriteNode *nodes = BwSprite_Block(data, BwSpriteNode, BW_NODES) + multiCell->firstNode;
    const BwSpriteCell *cells = BwSprite_Block(data, BwSpriteCell, BW_CELLS);
    const BwSpriteObject *objects = BwSprite_Block(data, BwSpriteObject, BW_OBJECTS);
    int i, j;

    MI_CpuClearFast(dest, BW_PIC_SIZE * BW_PIC_SIZE);
    for (i = 0; i < multiCell->numNodes; ++i) {
        const BwSpriteFrame *frame = BwSprite_GetFrame(data, nodes[i].sequence, localTime);
        const BwSpriteCell *cell = &cells[frame->cell];
        for (j = 0; j < cell->numObjects; ++j) {
            BwSprite_DrawObjectInPicture(data, &objects[cell->firstObject + j], frame, nodes[i].x, nodes[i].y, dest);
        }
    }
    for (i = 0; i < BW_PIC_SIZE; ++i) {
        u8 *row = dest + i * BW_PIC_SIZE;
        MI_CpuCopy8(row, row + BW_PIC_SIZE / 2, BW_PIC_SIZE / 2);
    }
}

// How much larger than its picture a pic is shown (in sixteenths): back sprites twice, around their feet.
static int BwSprite_GetScale(PokepicManager *pokepicManager, int i) {
    const BwSpriteHeader *header = pokepicManager->bw[i].data;
    return header == NULL ? 16 : header->scale16;
}

// Where picture pixel p (along x or y) is shown, from the picture's top left corner when shown at its size.
static int BwSprite_Place(PokepicManager *pokepicManager, int i, int p, BOOL y) {
    const BwSpriteHeader *header = pokepicManager->bw[i].data;
    int anchor;
    if (header == NULL) {
        return p;
    }
    anchor = y ? header->originY : header->originX;
    return anchor + (p - anchor) * header->scale16 / 16;
}

// ---- Drawing part by part ----

static inline void BwSprite_G3Scale(fx32 x, fx32 y) {
    reg_G3_MTX_SCALE = (u32)x;
    reg_G3_MTX_SCALE = (u32)y;
    reg_G3_MTX_SCALE = (u32)FX32_ONE;
}

// Draws the pic as Black/White does: each part a quad from the sprite's bitmap, at the pic's place, turn, scale and
// flips. The matrix is the pic's (its turn around its pivot), as for its picture.
static void BwSprite_DrawParts(PokepicManager *pokepicManager, int i) {
    Pokepic *pic = &pokepicManager->pics[i];
    const void *data = pokepicManager->bw[i].data;
    const BwSpriteHeader *header = data;
    const BwSpriteNode *nodes;
    const BwSpriteCell *cells = BwSprite_Block(data, BwSpriteCell, BW_CELLS);
    const BwSpriteObject *objects = BwSprite_Block(data, BwSpriteObject, BW_OBJECTS);
    const BwSpriteMultiCell *multiCell;
    u32 localTime;
    fx32 scaleX = (fx32)pic->drawParam.affineWidth << 4; // 1/256 to fx32
    fx32 scaleY = (fx32)pic->drawParam.affineHeight << 4;
    int n, k;

    G3_TexImageParam(GX_TEXFMT_PLTT16, GX_TEXGEN_TEXCOORD, GX_TEXSIZE_S256, GX_TEXSIZE_T128, GX_TEXREPEAT_NONE, GX_TEXFLIP_NONE, GX_TEXPLTTCOLOR0_TRNS, pokepicManager->bwTexBase + BW_TEXTURE_PER_PIC * i);

    // The picture's centre; the pic's scale and flips around it; the origin (feet) in the picture; the sprite's size.
#if BW_BATTLE_BACKGROUNDS
    if (pokepicManager->bw[i].feet) {
        // The origin 40 below the centre, which PokepicManager_DrawAll has moved onto Black/White's feet; the sprite's
        // own data says how high it stands
        G3_Translate((pic->drawParam.xCenter + pic->drawParam.xOffset) << FX32_SHIFT, (pic->drawParam.yCenter + pic->drawParam.yOffset + BW_PIC_SIZE / 2) << FX32_SHIFT, (pic->drawParam.zCenter + pic->drawParam.zOffset) << FX32_SHIFT);
        BwSprite_G3Scale(pic->drawParam.hflip ? -scaleX : scaleX, pic->drawParam.vflip ? -scaleY : scaleY);
    } else
#endif
    {
        G3_Translate((pic->drawParam.xCenter + pic->drawParam.xOffset) << FX32_SHIFT, (pic->drawParam.yCenter + pic->drawParam.yOffset - pic->shadow.height) << FX32_SHIFT, (pic->drawParam.zCenter + pic->drawParam.zOffset) << FX32_SHIFT);
        BwSprite_G3Scale(pic->drawParam.hflip ? -scaleX : scaleX, pic->drawParam.vflip ? -scaleY : scaleY);
        G3_Translate((header->originX - BW_PIC_SIZE / 2) << FX32_SHIFT, (header->originY - BW_PIC_SIZE / 2) << FX32_SHIFT, 0);
    }
    BwSprite_G3Scale(header->scale16 << (FX32_SHIFT - 4), header->scale16 << (FX32_SHIFT - 4));

    multiCell = BwSprite_GetMultiCell(data, pokepicManager->bw[i].time, &localTime);
    nodes = BwSprite_Block(data, BwSpriteNode, BW_NODES) + multiCell->firstNode;
    // Drawn top first, so that a part behind another fails the depth test where they overlap.
    for (n = multiCell->numNodes - 1; n >= 0; --n) {
        const BwSpriteFrame *frame = BwSprite_GetFrame(data, nodes[n].sequence, localTime);
        const BwSpriteCell *cell = &cells[frame->cell];
        if (frame->scaleX == 0 || frame->scaleY == 0) {
            continue;
        }
        G3_PushMtx();
        G3_Translate((nodes[n].x + frame->x) << FX32_SHIFT, (nodes[n].y + frame->y) << FX32_SHIFT, 0);
        if (frame->rotation != 0) {
            G3_RotZ(FX_SinIdx(frame->rotation), FX_CosIdx(frame->rotation));
        }
        BwSprite_G3Scale(frame->scaleX, frame->scaleY);
        for (k = cell->numObjects - 1; k >= 0; --k) {
            const BwSpriteObject *obj = &objects[cell->firstObject + k];
            int u0 = obj->u;
            int u1 = obj->u + obj->width;
            int v0 = obj->v;
            int v1 = obj->v + obj->height;
            G3_PushMtx();
            NNS_G2dDrawSpriteFast(obj->x, obj->y, 0, obj->width, obj->height, (obj->flags & 1) ? u1 : u0, (obj->flags & 2) ? v1 : v0, (obj->flags & 1) ? u0 : u1, (obj->flags & 2) ? v0 : v1);
            G3_PopMtx(1);
        }
        G3_PopMtx(1);
    }

    // Back to the pics' texture
    G3_TexImageParam(pokepicManager->imageProxy.attr.fmt, GX_TEXGEN_TEXCOORD, pokepicManager->imageProxy.attr.sizeS, pokepicManager->imageProxy.attr.sizeT, GX_TEXREPEAT_NONE, GX_TEXFLIP_NONE, pokepicManager->imageProxy.attr.plttUse, pokepicManager->charBaseAddr);
}

// ---- Loading and timing ----

// Loads and frees pics' Black/White sprites as their pictures change and moves their animations on. Returns the
// pics whose picture has to be drawn again (those not drawn part by part, when their pose changed).
static u8 BwSprite_Update(PokepicManager *pokepicManager) {
    u8 changed = 0;
    for (int i = 0; i < 4; ++i) {
        Pokepic *pic = &pokepicManager->pics[i];
        int member = -1;
        if (pic->active) {
            member = pic->needReloadChar ? BwSprite_GetMember(&pic->template) : pokepicManager->bw[i].member;
        }
        if (member != pokepicManager->bw[i].member) {
            if (pokepicManager->bw[i].data != NULL) {
                Heap_Free(pokepicManager->bw[i].data);
                pokepicManager->bw[i].data = NULL;
            }
            pokepicManager->bw[i].member = member;
            pokepicManager->bw[i].time = 0;
            pokepicManager->bwTexReady &= ~(1 << i);
            if (member >= 0) {
                pokepicManager->bw[i].data = BwSprite_LoadMember(member, pokepicManager->heapID);
                pokepicManager->bw[i].pose = BwSprite_GetPose(pokepicManager->bw[i].data, 0); // drawn with the reload
                if (pokepicManager->bwTexBase != 0) {
                    pokepicManager->bwTexLoadMask |= 1 << i;
                }
            }
            pic->needReloadPltt = TRUE;
        } else if (pokepicManager->bw[i].data != NULL) {
            ++pokepicManager->bw[i].time;
            if (!BwSprite_DrawsParts(pokepicManager, i)) {
                u32 pose = BwSprite_GetPose(pokepicManager->bw[i].data, pokepicManager->bw[i].time);
                if (pose != pokepicManager->bw[i].pose) {
                    pokepicManager->bw[i].pose = pose;
                    changed |= 1 << i;
                }
            } else {
                pokepicManager->bw[i].pose = 0; // the picture is drawn again when it is next needed
            }
        }
    }
    return changed;
}

// Uploads the pictures of the pics in bwLoadMask, and the bitmaps of those in bwTexLoadMask.
static void BwSprite_Upload(PokepicManager *pokepicManager) {
    u32 start = 0x8000;
    u32 end = 0;
    int i;
    for (i = 0; i < 4; ++i) {
        if (pokepicManager->bwLoadMask & (1 << i)) {
            // Pics 0-2 are 80 rows of 128 bytes each; pic 3 is beside them in the first 160 rows.
            u32 picStart = i == 3 ? 0 : 10240 * i;
            u32 picEnd = i == 3 ? 20480 : 10240 * (i + 1);
            if (picStart < start) {
                start = picStart;
            }
            if (picEnd > end) {
                end = picEnd;
            }
        }
    }
    pokepicManager->bwLoadMask = 0;
    if (start < end || pokepicManager->bwTexLoadMask != 0) {
        GX_BeginLoadTex();
        if (start < end) {
            DC_FlushRange(pokepicManager->charRawData + start, end - start);
            GX_LoadTex(pokepicManager->charRawData + start, pokepicManager->charBaseAddr + start, end - start);
        }
        for (i = 0; i < 4; ++i) {
            if ((pokepicManager->bwTexLoadMask & (1 << i)) && pokepicManager->bw[i].data != NULL) {
                const BwSpriteHeader *header = pokepicManager->bw[i].data;
                void *bitmap = (u8 *)pokepicManager->bw[i].data + header->offsets[BW_BITMAP];
                u32 size = header->tileRows * 8 * (BW_BITMAP_WIDTH / 2);
                DC_FlushRange(bitmap, size);
                GX_LoadTex(bitmap, pokepicManager->bwTexBase + BW_TEXTURE_PER_PIC * i, size);
                pokepicManager->bwTexReady |= 1 << i;
            }
        }
        pokepicManager->bwTexLoadMask = 0;
        GX_EndLoadTex();
    }
}

// Gives the pics 16 KB each of texture VRAM at addr, after their own, to draw Black/White sprites part by part.
void PokepicManager_SetBwTexture(PokepicManager *pokepicManager, u32 addr) {
    pokepicManager->bwTexBase = addr;
}
