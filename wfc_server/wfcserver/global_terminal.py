"""Global Terminal server (pkgdsprod.nintendo.co.jp:12400): dress-up photos, boxes, rankings, battle videos.

Wire format (src/global_terminal/global_terminal_socket.c): one request per TCP connection.

  request : u32 size | u16 command | u16 0 | login (u32 profileId, u8 version, u8 2, token[0x132]) | payload @0x140
  response: u32 size | u16 command | u16 result | body

Everything after the size word is run through codecs.gt_xor (its first byte is left in the clear and keys
the rest). result 0 is success; every other value is an error number the game shows.
Integers are little-endian and u64 fields are 4-byte aligned (ARM APCS), which is why the sizes in
GlobalTerminalSocket_GetResponseBufferSize add up the way they do.
"""

import asyncio
import logging
import struct
import time

from . import codecs
from .db import now

log = logging.getLogger("wfc.gterminal")

HEADER_SIZE = 0x140

DRESS_UP_UPLOAD, DRESS_UP_DOWNLOAD = 20000, 20001
BOX_UPLOAD, BOX_DOWNLOAD = 21000, 21001
RANKINGS_HEADER, RANKINGS = 22000, 22001
VIDEO_UPLOAD, VIDEO_SEARCH, VIDEO_DOWNLOAD, VIDEO_SAVED = 23000, 23001, 23002, 23003

# Request payload sizes (GlobalTerminalSocket_GetRequestSize, minus the 0x140 header)
DRESS_UP_SIZE = 0x80 + 0x60      # GlobalTerminalNetDressUpUpload
BOX_SIZE = 0x80 + 0x19C          # GlobalTerminalNetBoxUpload
VIDEO_SIZE = 1875 * 4            # GlobalTerminalServerVideoUpload
VIDEO_HEADER_SIZE = 0xE4         # GlobalTerminalNetVideoHeader (start of the upload)
VIDEO_NUMBER_OFFSET = 0xD8       # GlobalTerminalNetVideoHeader.number

MAX_DRESS_UPS = 10               # (0x93C - 4) / 0xEC
MAX_BOXES = 20                   # (0x2B74 - 4) / 0x22C
MAX_VIDEOS = 30                  # (0x1C24 - 4) / 0xF0

# offsets inside the uploads
DRESS_UP_SPECIES = 0x80 + 0x0C   # form.species
BOX_CATEGORY = 4 + 0x80 + 0x179  # tray word, header, form.category

RECORD_TRAINER_TYPES, RECORD_BIRTH_MONTHS, RECORD_SPECIES = 16, 12, 20


def week_number(t=None):
    return int((t or time.time()) // (7 * 86400))


class GlobalTerminal:
    def __init__(self, server):
        self.server = server
        self.db = server.db

    async def handle(self, reader, writer):
        peer = writer.get_extra_info("peername")
        try:
            head = await asyncio.wait_for(reader.readexactly(4), 30)
            size = struct.unpack("<I", head)[0]
            if size < 8 or size > 0x10000:
                return
            rest = await asyncio.wait_for(reader.readexactly(size - 4), 30)
            data = codecs.gt_xor(rest)
            command = struct.unpack_from("<H", data, 0)[0]
            login = data[4:HEADER_SIZE - 4]
            pid = struct.unpack_from("<I", login, 0)[0] if len(login) >= 4 else 0
            version = login[4] if len(login) > 4 else 0
            payload = data[HEADER_SIZE - 4:]
            self.server.stats["gt." + str(command)] += 1
            if self.server.is_banned(profileid=pid):
                result, body = 1, b""
            else:
                result, body = self.dispatch(command, pid, version, payload)
            log.info("pid %d cmd %d -> result %d (%d bytes) from %s", pid, command, result, len(body), peer)
            reply = struct.pack("<HH", command, result) + body
            writer.write(struct.pack("<I", len(reply) + 4) + codecs.gt_xor(reply))
            await writer.drain()
        except (asyncio.IncompleteReadError, asyncio.TimeoutError, ConnectionError):
            pass
        except Exception:
            log.exception("global terminal request from %s failed", peer)
        finally:
            try:
                writer.close()
            except Exception:
                pass

    def dispatch(self, command, pid, version, p):
        handlers = {
            DRESS_UP_UPLOAD: self.dress_up_upload,
            DRESS_UP_DOWNLOAD: self.dress_up_download,
            BOX_UPLOAD: self.box_upload,
            BOX_DOWNLOAD: self.box_download,
            RANKINGS_HEADER: self.rankings_header,
            RANKINGS: self.rankings,
            VIDEO_UPLOAD: self.video_upload,
            VIDEO_SEARCH: self.video_search,
            VIDEO_DOWNLOAD: self.video_download,
            VIDEO_SAVED: self.video_saved,
        }
        fn = handlers.get(command)
        if not fn:
            return 1, b""
        return fn(pid, version, p)

    # --- dress-up photos ------------------------------------------------------------------------
    def dress_up_upload(self, pid, version, p):
        if len(p) < DRESS_UP_SIZE:
            return 2, b"\0" * 4
        blob = bytes(p[:DRESS_UP_SIZE])
        species = struct.unpack_from("<H", blob, DRESS_UP_SPECIES)[0]
        self.db.run("INSERT INTO gt_dressups (pid, species, blob, created) VALUES (?,?,?,?)",
                    pid, species, blob, now())
        return 0, b"\0" * 4

    def dress_up_download(self, pid, version, p):
        species = struct.unpack_from("<i", p, 4)[0] & 0xFFFF if len(p) >= 8 else 0
        rows = self.db.q("SELECT id, blob FROM gt_dressups WHERE species = ? AND pid != ? "
                         "ORDER BY id DESC LIMIT ?", species, pid, MAX_DRESS_UPS)
        if not rows:  # fall back to any photos of that Pokémon, including the player's own
            rows = self.db.q("SELECT id, blob FROM gt_dressups WHERE species = ? ORDER BY id DESC LIMIT ?",
                             species, MAX_DRESS_UPS)
        body = struct.pack("<i", len(rows))
        for r in rows:
            body += struct.pack("<QI", r["id"], 0) + r["blob"]
        return 0, body

    # --- boxes ----------------------------------------------------------------------------------
    def box_upload(self, pid, version, p):
        if len(p) < 4 + BOX_SIZE:
            return 2, b"\0" * 4
        blob = bytes(p[4:4 + BOX_SIZE])
        category = p[BOX_CATEGORY]
        self.db.run("INSERT INTO gt_boxes (pid, category, blob, created) VALUES (?,?,?,?)",
                    pid, category, blob, now())
        return 0, b"\0" * 4

    def box_download(self, pid, version, p):
        category = struct.unpack_from("<i", p, 4)[0] & 0xFF if len(p) >= 8 else 0
        rows = self.db.q("SELECT id, blob FROM gt_boxes WHERE category = ? ORDER BY id DESC LIMIT ?",
                         category, MAX_BOXES)
        body = struct.pack("<i", len(rows))
        for r in rows:
            body += struct.pack("<QII", r["id"], 0, 0) + r["blob"]
        return 0, body

    # --- rankings -------------------------------------------------------------------------------
    def record_ids(self, week=None):
        """The three records ranked this week (msg_0026 message + 1); set from the panel."""
        text = str(self.db.get_setting("gt_rank_records", "1,2,3"))
        ids = [int(x) for x in text.split(",") if x.strip().isdigit()][:3]
        while len(ids) < 3:
            ids.append(len(ids) + 1)
        return ids

    def rankings_header(self, pid, version, p):
        return 0, bytes(self.record_ids()) + b"\0"

    def rankings(self, pid, version, p):
        if len(p) >= 36:
            ver, _, birth_month, avatar, species = struct.unpack_from("<BBBBH", p, 0)
            pairs = [struct.unpack_from("<II", p, 12 + 8 * i) for i in range(3)]
            week = week_number()
            self.db.run("DELETE FROM gt_rank_entries WHERE week = ? AND pid = ?", week, pid)
            for record_id, value in pairs:
                if record_id:
                    self.db.run("INSERT INTO gt_rank_entries (week, pid, record_id, value, trainer_type, "
                                "birth_month, species) VALUES (?,?,?,?,?,?,?)",
                                week, pid, record_id, value, avatar, birth_month, species)
        week = week_number()
        last_ids = self._record_ids_for(week - 1)
        body = b"".join(self._results(week - 1, rid) for rid in last_ids)
        body += b"".join(self._standings(week, rid) for rid in self.record_ids())
        return 0, body

    def _record_ids_for(self, week):
        rows = self.db.q("SELECT DISTINCT record_id FROM gt_rank_entries WHERE week = ? LIMIT 3", week)
        ids = [r["record_id"] for r in rows]
        return (ids + self.record_ids())[:3] if ids else self.record_ids()

    def _ranked(self, week, record_id, column, count):
        rows = self.db.q(f"SELECT {column} AS k, SUM(value) AS total FROM gt_rank_entries "
                         f"WHERE week = ? AND record_id = ? GROUP BY {column} ORDER BY total DESC LIMIT ?",
                         week, record_id, count)
        return [(r["k"], r["total"] or 0) for r in rows]

    def _results(self, week, record_id):
        # GlobalTerminalNetRankingResults, 456 bytes
        out = struct.pack("<B3x", record_id & 0xFF)
        for column, count, fmt in (("trainer_type", RECORD_TRAINER_TYPES, "B"),
                                   ("birth_month", RECORD_BIRTH_MONTHS, "B"),
                                   ("species", RECORD_SPECIES, "H")):
            ranked = self._ranked(week, record_id, column, count)
            keys = [k for k, _ in ranked] + [0] * (count - len(ranked))
            scores = [s for _, s in ranked] + [0] * (count - len(ranked))
            out += struct.pack(f"<{count}{fmt}", *keys) + struct.pack(f"<{count}Q", *scores)
        assert len(out) == 456
        return out

    def _standings(self, week, record_id):
        # GlobalTerminalNetRankingStandings, 72 bytes
        out = struct.pack("<B3x", record_id & 0xFF)
        for column, count, fmt in (("trainer_type", RECORD_TRAINER_TYPES, "B"),
                                   ("birth_month", RECORD_BIRTH_MONTHS, "B"),
                                   ("species", RECORD_SPECIES, "H")):
            keys = [k for k, _ in self._ranked(week, record_id, column, count)]
            out += struct.pack(f"<{count}{fmt}", *(keys + [0] * (count - len(keys))))
        assert len(out) == 72
        return out

    # --- battle videos --------------------------------------------------------------------------
    def video_upload(self, pid, version, p):
        if len(p) < VIDEO_SIZE:
            return 2, b"\0" * 8
        rowid = self.db.run("INSERT INTO gt_videos (pid, blob, created) VALUES (?,?,?)", pid, bytes(p[:VIDEO_SIZE]), now())
        number = self._video_number(rowid)
        return 0, struct.pack("<Q", number)

    @staticmethod
    def _video_number(rowid):
        # Shown to players as a 12-digit code (xx-xxxxx-xxxxx); keep it in that range and non-trivial.
        return 10000000000 + rowid

    @staticmethod
    def _rowid(number):
        return number - 10000000000

    def _with_number(self, row):
        blob = bytearray(row["blob"])
        struct.pack_into("<Q", blob, VIDEO_NUMBER_OFFSET, self._video_number(row["number"]))
        return bytes(blob)

    def video_search(self, pid, version, p):
        kind = struct.unpack_from("<H", p, 0)[0] if len(p) >= 2 else 0
        if kind == 0:
            rows = self.db.q("SELECT number, blob FROM gt_videos ORDER BY number DESC LIMIT ?", MAX_VIDEOS)
        else:  # 1: top Colosseum videos, 2: top Frontier videos (ranked by how often they were saved)
            rows = self.db.q("SELECT number, blob FROM gt_videos ORDER BY downloads DESC, number DESC LIMIT ?",
                             MAX_VIDEOS)
        body = struct.pack("<i", len(rows))
        for r in rows:
            number = self._video_number(r["number"])
            body += struct.pack("<IQ", 0, number) + self._with_number(r)[:VIDEO_HEADER_SIZE]
        return 0, body

    def video_download(self, pid, version, p):
        if len(p) < 8:
            return 1, b""
        number = struct.unpack_from("<Q", p, 0)[0]
        row = self.db.one("SELECT number, blob FROM gt_videos WHERE number = ?", self._rowid(number))
        if not row:
            return 1, b""
        return 0, struct.pack("<IQ", 0, number) + self._with_number(row)

    def video_saved(self, pid, version, p):
        if len(p) >= 8:
            number = struct.unpack_from("<Q", p, 0)[0]
            self.db.run("UPDATE gt_videos SET downloads = downloads + 1 WHERE number = ?", self._rowid(number))
        return 0, b""
