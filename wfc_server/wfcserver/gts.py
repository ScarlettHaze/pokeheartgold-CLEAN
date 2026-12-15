"""Global Trade Station: /pokemondpds/worldexchange/*.asp (src/gts/gts_server.c, include/gts/gts_internal.h).

A deposit is one 0x124-byte GtsRecord per player (keyed by profile id). The short answers are 2 bytes,
[code, 0]; GtsServer_Update maps the codes the game understands.
"""

import logging
import struct

from .db import now

log = logging.getLogger("wfc.gts")

RECORD_SIZE = 0x124
# GtsRecord field offsets
OFF_SPECIES, OFF_GENDER, OFF_LEVEL = 0xEC, 0xEE, 0xEF
OFF_WANT = 0xF0           # species s16, gender, minLevel, maxLevel, unk
OFF_EXCHANGE_ID = 0x108
OFF_NAME = 0x10C
OFF_TRAINER_ID = 0x11C
OFF_COUNTRY = 0x11E
OFF_IS_TRADED = 0x121

OK, ALREADY, NO_DATA, WAITING = b"\x01\x00", b"\x02\x00", b"\x05\x00", b"\x04\x00"


def summary(record: bytes):
    species, gender, level = struct.unpack_from("<hbb", record, OFF_SPECIES)
    w_species, w_gender, w_min, w_max = struct.unpack_from("<hbbb", record, OFF_WANT)
    return {
        "species": species, "gender": gender, "level": level,
        "want_species": w_species, "want_gender": w_gender, "want_min": w_min, "want_max": w_max,
        "country": record[OFF_COUNTRY],
    }


def _gender_ok(wanted, actual):
    return wanted not in (1, 2) or wanted == actual


def _level_ok(level, lo, hi):
    return (lo <= 0 or level >= lo) and (hi <= 0 or level <= hi)


class GtsHandler:
    def __init__(self, server):
        self.server = server
        self.db = server.db

    def handle(self, page, pid, payload):
        fn = getattr(self, "do_" + page.replace(".asp", ""), None)
        if fn is None:
            log.info("GTS: unknown page %s", page)
            return b"\x0e\x00"
        return fn(pid, payload)

    def do_info(self, pid, payload):
        return OK

    def do_setProfile(self, pid, payload):
        return bytes(8)

    def do_post(self, pid, payload):
        if len(payload) != RECORD_SIZE:
            return b"\x0e\x00"
        rec = bytearray(payload)
        struct.pack_into("<I", rec, OFF_EXCHANGE_ID, pid)  # exchange.asp sends this back to pick the deposit
        rec[OFF_IS_TRADED] = 0
        s = summary(rec)
        self.db.run(
            "INSERT OR REPLACE INTO gts_deposits (pid, record, species, gender, level, want_species, want_gender,"
            " want_min, want_max, country, deposited, traded, result, traded_with, traded_at)"
            " VALUES (?,?,?,?,?,?,?,?,?,?,?,0,NULL,NULL,NULL)",
            pid, bytes(rec), s["species"], s["gender"], s["level"], s["want_species"], s["want_gender"],
            s["want_min"], s["want_max"], s["country"], now())
        log.info("GTS: %d deposited species %d lv%d, wants %d", pid, s["species"], s["level"], s["want_species"])
        return OK

    def do_post_finish(self, pid, payload):
        return OK

    def do_get(self, pid, payload):
        row = self.db.one("SELECT record, traded FROM gts_deposits WHERE pid = ?", pid)
        if row is None:
            return NO_DATA
        rec = bytearray(row["record"])
        rec[OFF_IS_TRADED] = 1 if row["traded"] else 0
        return bytes(rec)

    def do_result(self, pid, payload):
        row = self.db.one("SELECT traded, result FROM gts_deposits WHERE pid = ?", pid)
        if row is None:
            return NO_DATA
        if not row["traded"]:
            return WAITING
        return row["result"]

    def do_delete(self, pid, payload):
        row = self.db.one("SELECT traded FROM gts_deposits WHERE pid = ?", pid)
        if row is None:
            return NO_DATA
        self.db.run("DELETE FROM gts_deposits WHERE pid = ?", pid)
        return OK

    def do_return(self, pid, payload):
        row = self.db.one("SELECT traded FROM gts_deposits WHERE pid = ?", pid)
        if row is None:
            return NO_DATA
        if row["traded"]:
            return ALREADY
        self.db.run("DELETE FROM gts_deposits WHERE pid = ?", pid)
        log.info("GTS: %d took back their Pokemon", pid)
        return OK

    def do_search(self, pid, payload):
        if len(payload) < 7:
            return b""
        species, gender, lo, hi = struct.unpack_from("<hbbb", payload, 0)
        count = payload[6]
        country = payload[7] if len(payload) >= 8 else 0
        rows = self.db.q("SELECT record, gender, level, country FROM gts_deposits WHERE species = ? AND traded = 0"
                         " AND pid != ? ORDER BY deposited DESC LIMIT 200", species, pid)
        out = []
        for r in rows:
            if not _gender_ok(gender, r["gender"]) or not _level_ok(r["level"], lo, hi):
                continue
            if country and r["country"] != country:
                continue
            out.append(r["record"])
            if len(out) >= max(count, 0):
                break
        return b"".join(out)

    def do_exchange(self, pid, payload):
        if len(payload) < RECORD_SIZE + 4:
            return b"\x0e\x00"
        offered = bytearray(payload[:RECORD_SIZE])
        target = struct.unpack_from("<I", payload, RECORD_SIZE)[0]
        row = self.db.one("SELECT * FROM gts_deposits WHERE pid = ?", target)
        if row is None or row["traded"]:
            return ALREADY  # someone else got it first
        s = summary(offered)
        if (s["species"] != row["want_species"] or not _gender_ok(row["want_gender"], s["gender"])
                or not _level_ok(s["level"], row["want_min"], row["want_max"])):
            log.info("GTS: %d offered species %d which deposit %d does not want", pid, s["species"], target)
            return ALREADY
        offered[OFF_IS_TRADED] = 1
        self.db.run("UPDATE gts_deposits SET traded = 1, result = ?, traded_with = ?, traded_at = ? WHERE pid = ?",
                    bytes(offered), pid, now(), target)
        self.db.run("INSERT INTO gts_history (time, depositor, trader, gave_species, got_species) VALUES (?,?,?,?,?)",
                    now(), target, pid, row["species"], s["species"])
        self.server.stats["gts_trades"] += 1
        log.info("GTS: %d traded species %d for %d's species %d", pid, s["species"], target, row["species"])
        rec = bytearray(row["record"])
        rec[OFF_IS_TRADED] = 1
        return bytes(rec)

    def do_exchange_finish(self, pid, payload):
        return OK
