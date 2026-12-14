#ifndef POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NNSYS_SND_H
#define POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NNSYS_SND_H

// HeartGold's nnsys/snd.h, plus the player functions BW2's move effects call that HeartGold's header keeps internal
// or never had (the track modulation setters are in src/battle_gen5/nnsys/nnsys_snd.c)
#include <nnsys/snd/heap.h>
#include <nnsys/snd/seqdata.h>
#include <nnsys/snd/sndarc.h>
#include <nnsys/snd/player.h>
#include <nnsys/snd/sndarc_loader.h>
#include <nnsys/snd/sndarc_player.h>
#include <nnsys/snd/main.h>
#include <nnsys/snd/waveout.h>

void NNS_SndPlayerSetVolume(NNSSndHandle *handle, int volume);
void NNS_SndPlayerSetTrackModDepth(NNSSndHandle *handle, u16 trackBitMask, int depth);
void NNS_SndPlayerSetTrackModSpeed(NNSSndHandle *handle, u16 trackBitMask, int speed);

#endif // POKEHEARTGOLD_BATTLE_GEN5_COMPAT_NNSYS_SND_H
