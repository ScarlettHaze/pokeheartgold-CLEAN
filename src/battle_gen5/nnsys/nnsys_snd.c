// NitroSystem's sound player functions that BW2's move effects call and HeartGold's ROM never linked, from pokebw2's
// lib/nnsys/src/snd/snd_player.c and lib/nitro/src/snd/snd_interface.c: they set a field of the ARM7 driver's tracks,
// whose layout both games' SDKs share (pan at 9 and pitch at 12, as HeartGold's own setters use, and the modulation
// speed and depth at 0x19 and 0x1A).
#include <nitro.h>
#include <nnsys/snd_internal.h>
#include "battle_gen5/nnsys_extra.h"

// NitroSDK's snd_interface.c, which HeartGold's headers don't declare
void SNDi_SetTrackParam(s32 player, u32 trackBitMask, u32 offset, u32 data, s32 size);

#define SND_TRACK_PARAM_MOD_SPEED 0x19
#define SND_TRACK_PARAM_MOD_DEPTH 0x1a

void NNS_SndPlayerSetTrackModDepth(NNSSndHandle *handle, u16 trackBitMask, int depth) {
    if (SND_HANDLE_PLAYER(handle) != NULL) {
        SNDi_SetTrackParam(SND_HANDLE_PLAYER(handle)->playerNo, trackBitMask, SND_TRACK_PARAM_MOD_DEPTH, (u32)depth, 1);
    }
}

void NNS_SndPlayerSetTrackModSpeed(NNSSndHandle *handle, u16 trackBitMask, int speed) {
    if (SND_HANDLE_PLAYER(handle) != NULL) {
        SNDi_SetTrackParam(SND_HANDLE_PLAYER(handle)->playerNo, trackBitMask, SND_TRACK_PARAM_MOD_SPEED, (u32)speed, 1);
    }
}
