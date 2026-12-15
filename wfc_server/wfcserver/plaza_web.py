"""Wi-Fi Plaza web pages: /pokemondpds/web/enc/lobby/*.asp (src/lobby/ppw_lobby.cpp).

These go through the stats-upload client, so the HTTP layer has already decoded the request body and will
sign the reply. Every reply here is: 1 result byte (0 ok, 6 server error) + 3 pad + the body
(PPWLobby_ParseWebResponse strips the first 4 bytes). Body sizes are fixed and checked by the client:
- checkProfile  -> UserProfileRecord (echoed back)
- getSchedule   -> PPWLobbyScheduleRecord (header + events), size validated by PPWLobbySchedule_IsSizeValid
- getVIP        -> whole number of {u32 id, u32 value} records (may be empty)
- getQuestionnaire -> exactly 0x2D8 bytes (WiFiPlazaLobbySurveyData)
- submitQuestionnaire -> any success
"""

import logging
import struct
import time

from .db import now

log = logging.getLogger("wfc.plaza")

QUESTIONNAIRE_SIZE = 0x2D8


def _ok(body=b""):
    return b"\x00\x00\x00\x00" + body


def _server_error():
    return b"\x06\x00\x00\x00"


# Wi-Fi Plaza lobby events (include/constants/wifi_plaza.h), as (seconds-from-start, event id).
EVENT_LOCK = 0
EVENT_MINIGAME_END = 15
EVENT_FIREWORKS_START = 16
EVENT_FIREWORKS_END = 17
EVENT_PARADE = 18
EVENT_CLOSE = 19


def default_schedule(duration=1800):
    """A simple hour-less schedule: open now, fireworks and parade partway, close at `duration`."""
    events = [
        (0, EVENT_MINIGAME_END + 0),           # keep lights on; placeholder neon handled by client
        (duration - 600, EVENT_FIREWORKS_START),
        (duration - 540, EVENT_FIREWORKS_END),
        (duration - 300, EVENT_PARADE),
        (duration, EVENT_CLOSE),
    ]
    return events


class PlazaWebHandler:
    def __init__(self, server):
        self.server = server
        self.db = server.db

    def handle(self, page, pid, body):
        fn = getattr(self, "do_" + page.replace(".asp", ""), None)
        if fn is None:
            log.info("plaza: unknown page %s", page)
            return _server_error()
        try:
            return fn(pid, body)
        except Exception:
            log.exception("plaza: error on %s", page)
            return _server_error()

    def do_checkProfile(self, pid, body):
        # The game expects its own UserProfileRecord back unchanged; store it and echo it.
        self.db.run("INSERT OR REPLACE INTO wii_profiles (pid, data, updated) VALUES (?,?,?)",
                    pid, body, now())
        log.info("plaza: checkProfile pid=%d (%d bytes)", pid, len(body))
        return _ok(body)

    def do_getSchedule(self, pid, body):
        minutes = int(self.db.get_setting("plaza_session_minutes", 30) or 30)
        events = default_schedule(max(minutes, 12) * 60)
        # PPWLobbyScheduleRecord: lockTime u32, unk u32, roomFlag u32, roomType u8, season u8,
        # eventCount u16, then eventCount * {s32 time, u32 type}.
        record = struct.pack("<IIIBBH", 0, 0, 0, 0, _season(), len(events))
        for t, kind in events:
            record += struct.pack("<iI", t, kind)
        return _ok(record)

    def do_getVIP(self, pid, body):
        rows = self.db.q("SELECT buddy FROM buddies WHERE owner = ? AND status = 'accepted' LIMIT 100", pid)
        data = b"".join(struct.pack("<II", r["buddy"], 1) for r in rows)
        return _ok(data)

    def do_getQuestionnaire(self, pid, body):
        data = self.db.get_setting("plaza_questionnaire_blob")
        blob = bytes.fromhex(data) if isinstance(data, str) else None
        if not blob or len(blob) != QUESTIONNAIRE_SIZE:
            blob = bytes(QUESTIONNAIRE_SIZE)   # all-zero = no survey running
        return _ok(blob)

    def do_submitQuestionnaire(self, pid, body):
        self.db.run("INSERT INTO plaza_questionnaire (pid, data, created) VALUES (?,?,?)", pid, body, now())
        return _ok()


def _season():
    # 0 spring, 1 summer, 2 autumn, 3 winter — by month, as a reasonable default.
    return {12: 3, 1: 3, 2: 3, 3: 0, 4: 0, 5: 0, 6: 1, 7: 1, 8: 1, 9: 2, 10: 2, 11: 2}[time.gmtime().tm_mon]
