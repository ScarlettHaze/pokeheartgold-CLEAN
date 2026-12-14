#ifndef POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NNSYS_GFD_H
#define POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NNSYS_GFD_H

// HeartGold's NitroSystem gfd headers, with the VRAM managers' functions it declares only internally
#include <nnsys/gfd/VramManager/gfd_TexVramMan_Types.h>
#include <nnsys/gfd/VramManager/gfd_PlttVramMan_Types.h>
#include <nnsys/gfd/VramManager/gfd_LinkedListTexVramMan.h>
#include <nnsys/gfd/VramManager/gfd_FrameTexVramMan.h>
#include <nnsys/gfd/VramManager/gfd_LinkedListPlttVramMan.h>
#include <nnsys/gfd/VramManager/gfd_FramePlttVramMan.h>
#include <nnsys/gfd/VramTransferMan/gfd_VramTransferManager.h>
#include <nnsys/gfd_internal.h>

// Black 2's SDK wraps the frame managers' saved positions in structs; HeartGold's passes the same words as u32 *
// (5 texture regions as head and tail, then the palette manager's 2). The calls below unwrap them.
typedef struct {
    u32 address[10];
} NNSGfdFrmTexVramState;

typedef struct {
    u32 address[2];
} NNSGfdFrmPlttVramState;

#define NNS_GfdGetFrmTexVramState(state)  NNS_GfdGetFrmTexVramState((state)->address)
#define NNS_GfdSetFrmTexVramState(state)  NNS_GfdSetFrmTexVramState((state)->address)
#define NNS_GfdGetFrmPlttVramState(state) NNS_GfdGetFrmPlttVramState((state)->address)
#define NNS_GfdSetFrmPlttVramState(state) NNS_GfdSetFrmPlttVramState((state)->address)

#endif // POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NNSYS_GFD_H
