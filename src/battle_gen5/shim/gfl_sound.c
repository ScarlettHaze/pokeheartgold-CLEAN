// Black 2's sound (system/sound/sound_system.h). Its music and sound effect IDs are Black 2's: the table to
// HeartGold's, or Black 2's own sequences, is stage 3d (docs/bw2_battle_port, Decisions). Until then nothing plays.
#include "types.h"
#include "system/sound/sound_system.h"

void GFL_SoundBGMPlay(u32 bgm, u32 channelMask) {
}

BOOL GFL_SoundBGMIsFading(void) {
    return FALSE;
}

BOOL GFL_SoundBGMIsPlaying(void) {
    return FALSE;
}

BOOL GFL_SoundIsPlaying(u32 seq) {
    return FALSE;
}

BOOL GFL_SoundIsVolumeControlCallbackSet(void) {
    return TRUE;
}

BOOL GFL_SoundPlayerIsActiveAny(void) {
    return FALSE;
}

void GFL_SoundBGMFadeIn(u16 frames) {
}

void GFL_SoundBGMFadeOut(u16 frames) {
}

void GFL_SoundBGMPop(void) {
}

void GFL_SoundBGMPush(void) {
}

void GFL_SoundBGMSetPaused(BOOL paused) {
}

void GFL_SoundBGMStopImmediate(void) {
}

void GFL_SoundPlayerSetMuteStateEx(BOOL on, u32 playerMask) {
}

void GFL_SoundSEPlay(u32 se) {
}

void GFL_SoundSetVolumeControlCallbacks(void) {
}

void PokemonVoice_ResetMasterVolume(void) {
}

void PokemonVoice_SetMasterVolume(u32 volume) {
}

// The rest of what the view and move effects call (stage 3c), silent too: no sequence plays, so every player is idle
// and its handle has no player, which NitroSystem's setters pass over
static NNSSndHandle sIdleHandle;

u32 GFL_SoundBGMGetID(void) {
    return 0;
}

s32 GFL_SoundSequenceGetPlayerIndex(u32 seq) {
    return 0;
}

NNSSndHandle *GFL_SoundPlayerGetHandle(s32 player) {
    return &sIdleHandle;
}

BOOL GFL_SoundPlayerIsActive(s32 player) {
    return FALSE;
}

void GFL_SoundPlayerStop(s32 player) {
}

void GFL_SoundPlayerSetParams(s32 player, s32 tempoRatio, s32 pitch, s32 pan) {
}

void GFL_SEPlayKeepVol(u32 se, s32 player) {
}

void GFL_SoundStop(void) {
}

// Cries: none plays, so none is ever playing
void PokemonVoice_AllocMulti(int count, HeapID heapId) {
}

void PokemonVoice_FreeMulti(void) {
}

u32 PokemonVoice_Play(u32 species, u32 form, u32 pan, u32 chorus, u32 chorusVolume, u32 chorusSpeed, u32 reverse,
                      const PokemonVoiceChatterInfo *chatterInfo) {
    return 0;
}

void PokemonVoice_AdjustVolume(u32 handle, s8 volume) {
}

void PokemonVoice_AdjustSpeed(u32 handle, s32 speed) {
}

BOOL PokemonVoice_IsPlaying(u32 handle) {
    return FALSE;
}

void PokemonVoice_Release(u32 handle) {
}
