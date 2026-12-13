// Black 2's features that HeartGold doesn't have: as if the player never used them.
#include "types.h"
#include "system/join_avenue/join_avenue_data.h"
#include "system/net/net_comm_player_support.h"
#include "system/net/net_game_beacon.h"
#include "system/player/player_shooter_item.h"
#include "system/save_data/save_data_high_link.h"

// The Wonder Launcher's items: none is one
u32 ShooterItem_GetIndex(u16 item) {
    return 0;
}

// Black 2's Pass Powers, Join Avenue, Entralink beacons and support from other players: none of them in HeartGold,
// so they change nothing.

u32 PassPower_ApplyEXP(u32 exp) {
    return exp;
}

u32 PassPower_ApplyCapture(s32 rate) {
    return rate;
}

void JoinAvenue_RecordActivity(u32 id) {
}

void GameBeaconSystem_SendCapture(u16 species, BOOL effectEncounter, BOOL disguised) {
}

void GameBeaconSystem_SendDefeatMission(u16 species, BOOL effectEncounter, BOOL disguised) {
}

void GameBeaconSystem_SendNickname(const StringBuf *nickname) {
}

u32 CommPlayerSupport_GetType(CommPlayerSupport *support) {
    return COMM_PLAYER_SUPPORT_NONE;
}

void CommPlayerSupport_SetUsed(CommPlayerSupport *support) {
}
