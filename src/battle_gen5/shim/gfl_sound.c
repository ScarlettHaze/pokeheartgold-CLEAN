// Black 2's sound (system/sound/sound_system.h). Its music and sound effect IDs are Black 2's: the table to
// HeartGold's, or Black 2's own sequences, is stage 3 (docs/bw2_battle_port, Decisions). Until then nothing plays.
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
