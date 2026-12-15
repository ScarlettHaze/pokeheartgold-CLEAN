"""Wi-Fi Battle Tower: /pokemondpds/battletower/*.asp (src/nintendo_wfc_connect.c).

Rooms hold uploaded teams. download.asp returns a fixed 0xA38 block of 7 trainers + 30 leaders
(BattleRoomDownloadData); info/roomnum/upload answer with a 2-byte status.
"""

import logging
import struct

from .db import now

log = logging.getLogger("wfc.bt")

DOWNLOAD_SIZE = 0xA38
TRAINER_SIZE = 0xE2        # BattleRoomTrainer (save_frontier.h): 0xA8 team + name[16] + flags + 24 msg + score
LEADER_SIZE = 0x22
UPLOAD_RECORD_SIZE = 0xE4  # FrontierWifiUploadRecord

STATUS_OK = b"\x01\x00"
STATUS_BAD_ROOM = b"\x02\x00"
STATUS_ERROR = b"\x05\x00"


class BattleTowerHandler:
    def __init__(self, server):
        self.server = server
        self.db = server.db
        self.rooms = server.config.battle_tower_rooms_per_rank

    def handle(self, page, pid, payload):
        fn = getattr(self, "do_" + page.replace(".asp", ""), None)
        if fn is None:
            log.info("BT: unknown page %s", page)
            return STATUS_ERROR
        return fn(pid, payload)

    def do_info(self, pid, payload):
        return STATUS_OK

    def do_roomnum(self, pid, payload):
        # payload[0] = rank-1; reply is the room count as a single byte + status pad.
        return bytes([self.rooms, 0])

    def do_download(self, pid, payload):
        if len(payload) < 2:
            return STATUS_BAD_ROOM
        rank, room = payload[0], payload[1]
        rows = self.db.q("SELECT record FROM bt_uploads WHERE rank = ? AND room = ? ORDER BY created DESC LIMIT 7",
                         rank, room)
        block = bytearray(DOWNLOAD_SIZE)
        for i, r in enumerate(rows[:7]):
            rec = r["record"]
            # FrontierWifiUploadRecord -> BattleRoomTrainer: team (0xA8) then name/flags/messages/score.
            struct.pack_into(f"{min(len(rec), TRAINER_SIZE)}s", block, i * TRAINER_SIZE,
                             rec[:TRAINER_SIZE])
        log.info("BT: download rank %d room %d (%d trainers)", rank, room, len(rows))
        return bytes(block)

    def do_upload(self, pid, payload):
        if len(payload) < UPLOAD_RECORD_SIZE + 3:
            return STATUS_ERROR
        record = payload[:UPLOAD_RECORD_SIZE]
        rank, room, wins = payload[UPLOAD_RECORD_SIZE], payload[UPLOAD_RECORD_SIZE + 1], payload[UPLOAD_RECORD_SIZE + 2]
        self.db.run("INSERT INTO bt_uploads (pid, rank, room, wins, record, created) VALUES (?,?,?,?,?,?)",
                    pid, rank, room, wins, record, now())
        # keep the newest ~7 per room
        self.db.run("DELETE FROM bt_uploads WHERE id NOT IN "
                    "(SELECT id FROM bt_uploads WHERE rank = ? AND room = ? ORDER BY created DESC LIMIT 7) "
                    "AND rank = ? AND room = ?", rank, room, rank, room)
        self.server.stats["bt_uploads"] += 1
        log.info("BT: %d uploaded to rank %d room %d (%d wins)", pid, rank, room, wins)
        return STATUS_OK
