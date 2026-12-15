"""GameSpy presence servers.

gpcm (gpcm.gs.nintendowifi.net:29900): login and the buddy ("\\bm\\") traffic that friend matchmaking uses.
gpsp (gpsp.gs.nintendowifi.net:29901): profile lookup by uniquenick.

Protocol: messages are "\\key\\value\\key\\value..." ending with "\\final\\". Client side in
lib/NitroDWC/src/gp_connect.c, gp_main.c, gp_search.c. The login proof uses the NAS password/challenge
(codecs.gp_login_*).
"""

import asyncio
import logging
import secrets

from . import codecs
from .db import now

log = logging.getLogger("wfc.gpcm")
logsp = logging.getLogger("wfc.gpsp")

FINAL = "\\final\\"


def parse_msg(text: str) -> dict:
    """Parse one '\\k\\v\\k\\v' message into a dict (first value wins)."""
    parts = text.split("\\")
    out = {}
    # parts[0] is '' before the first backslash
    it = iter(parts[1:])
    for key in it:
        val = next(it, "")
        if key not in out:
            out[key] = val
    return out


def build_msg(pairs) -> str:
    s = ""
    for k, v in pairs:
        s += f"\\{k}\\{v}"
    return s


class GpcmSession:
    def __init__(self, server, reader, writer):
        self.server = server
        self.db = server.db
        self.reader = reader
        self.writer = writer
        self.peer = writer.get_extra_info("peername")
        self.buf = ""
        self.profileid = None
        self.sesskey = secrets.randbelow(0x7FFFFFFF)
        self.server_challenge = "".join(secrets.choice("ABCDEFGHIJKLMNOPQRSTUVWXYZ") for _ in range(10))
        self.logged_in = False

    def send(self, pairs):
        msg = build_msg(pairs) + FINAL
        self.writer.write(msg.encode("latin-1"))

    async def run(self):
        # The server speaks first: it sends the login challenge.
        self.send([("lc", "1"), ("challenge", self.server_challenge), ("id", "1")])
        await self.writer.drain()
        try:
            while True:
                data = await self.reader.read(4096)
                if not data:
                    break
                self.buf += data.decode("latin-1", "replace")
                while FINAL in self.buf:
                    msg, self.buf = self.buf.split(FINAL, 1)
                    await self.dispatch(msg)
                    await self.writer.drain()
        except (ConnectionError, asyncio.IncompleteReadError):
            pass
        finally:
            if self.profileid and self.server.gp_sessions.get(self.profileid) is self:
                del self.server.gp_sessions[self.profileid]
            try:
                self.writer.close()
            except Exception:
                pass

    async def dispatch(self, msg):
        fields = parse_msg(msg)
        if "login" in fields:
            self.handle_login(fields)
        elif "logout" in fields:
            self.writer.close()
        elif "status" in fields:
            pass  # presence status; nothing required
        elif "ka" in fields:
            self.send([("ka", "")])
        elif "bm" in fields:
            self.handle_bm(fields)
        elif "addbuddy" in fields:
            self.handle_addbuddy(fields)
        elif "delbuddy" in fields:
            self.handle_delbuddy(fields)
        elif "authadd" in fields:
            self.handle_authadd(fields)
        # getprofile etc. are optional for matchmaking; ignore quietly.

    def handle_login(self, fields):
        authtoken = fields.get("authtoken", "")
        client_challenge = fields.get("challenge", "")
        response = fields.get("response", "")

        row = self.db.one("SELECT * FROM nas_tokens WHERE token = ?", authtoken)
        if row is None:
            # token unknown (server restarted); still allow if not strict
            if self.server.config.strict_gp_login:
                self.send([("error", ""), ("err", "256"), ("fatal", ""),
                           ("errmsg", "Login failed.")])
                return
            userid, gsbrcd = authtoken[:13] or "0", authtoken
            password = "0000000000000"
        else:
            userid, gsbrcd = row["userid"], row["gsbrcd"]
            # gp_connect.c:382: with an authtoken, the hash "password" is the NAS partner challenge
            password = row["challenge"]

        user = self.db.get_or_create_user(userid, gsbrcd,
                                          gamecd=row["gamecd"] if row else None,
                                          macadr=row["macadr"] if row else None,
                                          ingamesn=row["ingamesn"] if row else None)
        self.profileid = user["profileid"]
        uniquenick = _make_uniquenick(gsbrcd, user["profileid"])
        if not user["uniquenick"]:
            self.db.run("UPDATE users SET uniquenick = ? WHERE profileid = ?", uniquenick, user["profileid"])

        # Verify the client's response if we can; always send a correct proof back.
        expected = codecs.gp_login_response(password, authtoken or uniquenick, client_challenge, self.server_challenge)
        proof = codecs.gp_login_proof(password, authtoken or uniquenick, client_challenge, self.server_challenge)
        if self.server.config.strict_gp_login and row is not None and response and response != expected:
            log.info("gpcm: bad login response for profile %d", self.profileid)
            self.send([("error", ""), ("err", "256"), ("fatal", ""), ("errmsg", "Login failed.")])
            return

        self.logged_in = True
        self.server.gp_sessions[self.profileid] = self
        self.send([("lc", "2"), ("sesskey", str(self.sesskey)), ("proof", proof),
                   ("userid", userid), ("profileid", str(self.profileid)),
                   ("uniquenick", uniquenick), ("lt", secrets.token_hex(11)[:22]), ("id", "1")])
        log.info("gpcm: profile %d (%s) logged in", self.profileid, uniquenick)
        self.deliver_pending_requests()

    def handle_addbuddy(self, fields):
        target = int(fields.get("newprofileid", "0") or 0)
        if not target or target == self.profileid:
            return
        self.db.run("INSERT OR REPLACE INTO buddies (owner, buddy, status, reason) VALUES (?,?,?,?)",
                    self.profileid, target, "requested", fields.get("reason", ""))
        # Notify the target if online, so it can auth back (friend-code exchange).
        sig = secrets.token_hex(16)
        self._bm_to(target, 2, f"\r\n\r\n|signed|{sig}", from_profile=self.profileid)
        log.info("gpcm: %d added buddy %d", self.profileid, target)

    def handle_authadd(self, fields):
        target = int(fields.get("fromprofileid", "0") or 0)
        self.db.run("INSERT OR REPLACE INTO buddies (owner, buddy, status, reason) VALUES (?,?,?,?)",
                    self.profileid, target, "accepted", "")
        self.db.run("UPDATE buddies SET status = 'accepted' WHERE owner = ? AND buddy = ?", target, self.profileid)

    def handle_delbuddy(self, fields):
        target = int(fields.get("delprofileid", "0") or 0)
        self.db.run("DELETE FROM buddies WHERE owner = ? AND buddy = ?", self.profileid, target)

    def handle_bm(self, fields):
        target = int(fields.get("t", "0") or 0)
        bm_type = int(fields.get("bm", "1") or 1)
        msg = fields.get("msg", "")
        self._bm_to(target, bm_type, msg, from_profile=self.profileid)

    def _bm_to(self, target, bm_type, msg, from_profile):
        session = self.server.gp_sessions.get(target)
        payload = build_msg([("bm", str(bm_type)), ("f", str(from_profile)),
                             ("date", str(now())), ("msg", msg)]) + FINAL
        if session and session.logged_in:
            session.writer.write(payload.encode("latin-1"))
        # offline delivery is not kept; GPCM messages are best-effort in retail too.

    def handle_authadd_pending(self):
        pass

    def deliver_pending_requests(self):
        # Replay buddy requests others made while this profile was offline.
        rows = self.db.q("SELECT owner, reason FROM buddies WHERE buddy = ? AND status = 'requested'", self.profileid)
        for r in rows:
            sig = secrets.token_hex(16)
            self.send([("bm", "2"), ("f", str(r["owner"])), ("date", str(now())),
                       ("msg", f"{r['reason'] or ''}\r\n\r\n|signed|{sig}")])


def _make_uniquenick(gsbrcd, profileid):
    # Retail used a per-game encoding; a stable unique string is all the client needs.
    return (gsbrcd[:16] or f"p{profileid}")


class GpspSession:
    """gpsp: answers \\search\\ and \\otherslist\\ with profile ids."""

    def __init__(self, server, reader, writer):
        self.server = server
        self.db = server.db
        self.reader = reader
        self.writer = writer
        self.buf = ""

    async def run(self):
        try:
            while True:
                data = await self.reader.read(4096)
                if not data:
                    break
                self.buf += data.decode("latin-1", "replace")
                while FINAL in self.buf:
                    msg, self.buf = self.buf.split(FINAL, 1)
                    self.dispatch(msg)
                    await self.writer.drain()
        except (ConnectionError, asyncio.IncompleteReadError):
            pass
        finally:
            try:
                self.writer.close()
            except Exception:
                pass

    def dispatch(self, msg):
        fields = parse_msg(msg)
        if "otherslist" in fields:
            self.handle_otherslist(fields)
        elif "search" in fields or "valid" in fields:
            nick = fields.get("uniquenick", "")
            row = self.db.one("SELECT profileid FROM users WHERE uniquenick = ?", nick)
            if row:
                self.writer.write((build_msg([("bsr", str(row["profileid"]))]) + FINAL).encode("latin-1"))
            self.writer.write((build_msg([("bsrdone", "")]) + FINAL).encode("latin-1"))

    def handle_otherslist(self, fields):
        # The client sends \\otherslist\\\\o\\<pid>\\o\\<pid>...\\final\\; echo back each with its uniquenick.
        out = [("otherslist", "")]
        for key, val in _iter_pairs(fields):
            if key == "o":
                row = self.db.one("SELECT uniquenick FROM users WHERE profileid = ?", int(val or 0))
                out.append(("o", val))
                out.append(("uniquenick", row["uniquenick"] if row else ""))
        out.append(("oldone", ""))
        self.writer.write((build_msg(out) + FINAL).encode("latin-1"))


def _iter_pairs(fields):
    return list(fields.items())
