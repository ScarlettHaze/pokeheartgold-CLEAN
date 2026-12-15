"""The HTTP side: NAS (login and service locator), conntest, the gamestats2 host (GTS, Battle Tower,
Wi-Fi Plaza web pages, setProfile) and the DLS Mystery Gift download server.

One listener serves all of them; the Host header and path pick the handler, since the DS sends the real
hostnames. Mirrors: lib/NitroDWC/src/auth_request.c, src/game_stats_request.c, src/gts/gts_server.c,
src/nintendo_wfc_connect.c, src/stats_upload.c and src/lobby/ppw_lobby.cpp.
"""

import logging
import secrets
import time
import urllib.parse

from . import battle_tower, codecs, gts, plaza_web
from .db import now
from .httpd import Response

log = logging.getLogger("wfc.http")


def _decode_nas_fields(body: bytes) -> dict:
    """NAS and DLS POST bodies: urlencoded pairs whose values are base64 (NAS alphabet)."""
    out = {}
    for pair in body.split(b"&"):
        if not pair:
            continue
        k, _, v = pair.partition(b"=")
        key = k.decode("latin-1")
        v = urllib.parse.unquote_to_bytes(v)  # '%' is not in the NAS alphabet, so this is always safe
        try:
            out[key] = codecs.nas_b64decode(v)
        except Exception:
            out[key] = v
    return out


def _text(fields, key):
    v = fields.get(key, b"")
    return v.decode("latin-1", "replace") if isinstance(v, bytes) else str(v)


def _utf16(fields, key):
    v = fields.get(key, b"")
    try:
        return v.decode("utf-16-le").rstrip("\x00") if isinstance(v, bytes) else str(v)
    except UnicodeDecodeError:
        return ""


def _nas_response(fields: dict) -> Response:
    body = "&".join(f"{k}={codecs.nas_b64encode(v.encode('latin-1') if isinstance(v, str) else v)}"
                    for k, v in fields.items())
    return Response(body, headers={"NODE": "wifiappe1"})


class HttpService:
    def __init__(self, server):
        self.server = server
        self.db = server.db
        self.cfg = server.config
        self.gts = gts.GtsHandler(server)
        self.bt = battle_tower.BattleTowerHandler(server)
        self.plaza = plaza_web.PlazaWebHandler(server)
        self.challenges = {}   # (pid, kind) -> last challenge, to verify the hash of the second GET

    async def handle(self, req):
        host, path = req.host, req.path
        if path in ("/ac", "/pr"):
            return self.nas(req)
        if path == "/download":
            return self.dls(req)
        if "conntest" in host or (path == "/" and "gamestats" not in host):
            # auth_netcheck.c wants HTTP 200 with "HTML" in the body; any 302 reads as a hotspot page.
            return Response("<html><head><title>HTML Page</title></head><body bgcolor=\"#FFFFFF\">"
                            "This is test.html page</body></html>",
                            content_type="text/html", headers={"X-Organization": "Nintendo"})
        if path.startswith("/pokemondpds/") or "gamestats" in host:
            return self.gamestats(req)
        log.info("404 %s %s%s", req.method, host, path)
        return Response("not found", 404)

    # --- NAS ---------------------------------------------------------------------------------------
    def nas(self, req):
        fields = _decode_nas_fields(req.body)
        action = _text(fields, "action")
        self.server.stats["nas_" + (action or "none")] += 1
        if action in ("acctcreate", "login"):
            return self._nas_login(fields, action, req.remote)
        if action.upper() == "SVCLOC":
            return self._nas_svcloc(fields)
        # /pr profanity check and anything else: accept.
        return _nas_response({"returncd": "000", "prwords": "0", "datetime": time.strftime("%Y%m%d%H%M%S")})

    def _nas_login(self, fields, action, ip):
        userid = _text(fields, "userid")
        gsbrcd = _text(fields, "gsbrcd")
        macadr = _text(fields, "macadr")
        gamecd = _text(fields, "gamecd")
        ingamesn = _utf16(fields, "ingamesn")
        stamp = time.strftime("%Y%m%d%H%M%S", time.gmtime())

        self.db.run("INSERT OR IGNORE INTO consoles (macadr, userid, first_seen, last_seen) VALUES (?,?,?,?)",
                    macadr, userid, now(), now())
        self.db.run("UPDATE consoles SET last_seen = ?, userid = ? WHERE macadr = ?", now(), userid, macadr)
        if self.server.is_banned(macadr=macadr):
            log.info("NAS refused banned console %s", macadr)
            return _nas_response({"retry": "1", "returncd": "3914", "locator": "gamespy.com", "datetime": stamp})

        if action == "acctcreate":
            log.info("NAS acctcreate userid=%s gamecd=%s", userid, gamecd)
            return _nas_response({"retry": "0", "returncd": "002", "userid": userid, "datetime": stamp})

        user = self.db.get_or_create_user(userid, gsbrcd, gamecd=gamecd, macadr=macadr, ingamesn=ingamesn)
        if user["banned"]:
            return _nas_response({"retry": "1", "returncd": "3914", "locator": "gamespy.com", "datetime": stamp})
        self.db.run("UPDATE users SET last_login = ?, last_ip = ?, gamecd = ?, macadr = ?, ingamesn = ? "
                    "WHERE profileid = ?", now(), ip, gamecd, macadr, ingamesn or user["ingamesn"], user["profileid"])

        token = "NDS" + secrets.token_urlsafe(72)[:96]     # auth_request.c keeps up to 300 chars
        challenge = "".join(secrets.choice("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789") for _ in range(8))
        self.db.run("INSERT OR REPLACE INTO nas_tokens (token, challenge, userid, gsbrcd, gamecd, macadr, "
                    "ingamesn, created) VALUES (?,?,?,?,?,?,?,?)",
                    token, challenge, userid, gsbrcd, gamecd, macadr, ingamesn, now())
        log.info("NAS login %s (%s) gamecd=%s profileid=%d", ingamesn, gsbrcd, gamecd, user["profileid"])
        return _nas_response({
            "retry": "0", "returncd": "001", "locator": "gamespy.com",
            "challenge": challenge, "token": token, "datetime": stamp,
        })

    def _nas_svcloc(self, fields):
        svc = _text(fields, "svc")
        token = "NDS" + secrets.token_urlsafe(72)[:96]
        # 0000 = Global Terminal, 9000 = DLS. The DS connects to svchost; "https://%s/download" for DLS.
        svchost = "dls1.nintendowifi.net" if svc == "9000" else "n/a"
        return _nas_response({
            "retry": "0", "returncd": "007", "statusdata": "Y", "svchost": svchost,
            "servicetoken": token, "datetime": time.strftime("%Y%m%d%H%M%S", time.gmtime()),
        })

    # --- gamestats2 ----------------------------------------------------------------------------------
    def gamestats(self, req):
        path = req.path
        is_plaza = "/web/enc/lobby/" in path
        try:
            pid = int(req.query.get("pid", "0"))
        except ValueError:
            pid = 0
        kind = "plaza" if is_plaza else "stats"
        if "hash" not in req.query:
            # First GET: a 32-char challenge (both clients reject any other length).
            challenge = secrets.token_hex(16)
            self.challenges[(pid, kind)] = challenge
            return Response(challenge)

        hash_text = req.query.get("hash", "")
        data_text = req.query.get("data", "")
        challenge = self.challenges.get((pid, kind))
        if self.cfg.strict_gamestats and challenge is not None:
            expected = (codecs.PLAZA_KEY.challenge_hash(challenge.encode()) if is_plaza
                        else codecs.gamestats_hash(challenge.encode()))
            if hash_text != expected:
                log.warning("gamestats: bad hash from pid %d on %s", pid, path)
                return Response("error: incorrect hash ")

        if is_plaza:
            try:
                dpid, body, ok = codecs.PLAZA_KEY.decode(data_text)
            except Exception as e:
                log.warning("plaza decode failed: %s", e)
                return Response("error: data length")
            if self.cfg.strict_gamestats and not ok:
                return Response("error: check sum")
            reply = self.plaza.handle(path.rsplit("/", 1)[-1], dpid or pid, body)
            return Response(codecs.PLAZA_KEY.sign_response(reply), content_type="application/octet-stream")

        try:
            dpid, payload, ok = codecs.gamestats_decode(data_text)
        except Exception as e:
            log.warning("gamestats decode failed: %s", e)
            return Response("error: data length    ")
        if self.cfg.strict_gamestats and not ok:
            return Response("error: check sum      ")
        if dpid != pid and self.cfg.strict_gamestats:
            return Response("error: pid            ")

        page = path.rsplit("/", 1)[-1]
        self.server.stats["gamestats_" + page] += 1
        if "/worldexchange/" in path:
            reply = self.gts.handle(page, pid, payload)
        elif "/battletower/" in path:
            reply = self.bt.handle(page, pid, payload)
        elif path.endswith("/common/setProfile.asp"):
            self.db.run("INSERT OR REPLACE INTO wii_profiles (pid, data, updated) VALUES (?,?,?)",
                        pid, payload, now())
            reply = bytes(8)   # [0] 0 = accepted, [1] 0 = fine (src/gts/gts_connection.c)
        else:
            log.info("gamestats: unknown page %s", path)
            return Response("not found", 404)
        return Response(reply, content_type="application/octet-stream")

    # --- DLS (Mystery Gift over Nintendo WFC) ---------------------------------------------------------
    # The Nd engine is not decompiled; this follows the request/reply format open servers implement.
    def dls(self, req):
        fields = _decode_nas_fields(req.body)
        action = _text(fields, "action")
        gamecd = _text(fields, "gamecd")
        rows = self.db.q("SELECT * FROM dls_files WHERE enabled = 1 AND (gamecd = ? OR gamecd = '' "
                         "OR gamecd IS NULL) ORDER BY id", gamecd)
        headers = {"X-DLS-Host": f"http://{self.cfg.public_ip}/"}
        log.info("DLS %s gamecd=%s (%d files)", action, gamecd, len(rows))
        if action == "count":
            return Response(str(len(rows)), headers=headers)
        if action == "list":
            try:
                offset = int(_text(fields, "offset") or 0)
                num = int(_text(fields, "num") or len(rows))
            except ValueError:
                offset, num = 0, len(rows)
            lines = [f"{r['filename']}\t\t{r['attr1'] or ''}\t{r['attr2'] or ''}\t{r['attr3'] or ''}"
                     f"\t{len(r['data'] or b'')}\r\n" for r in rows[offset:offset + num]]
            return Response("".join(lines), headers=headers)
        if action == "contents":
            name = _text(fields, "contents")
            for r in rows:
                if r["filename"] == name:
                    self.server.stats["dls_download"] += 1
                    return Response(r["data"], content_type="application/x-dsdl",
                                    headers=dict(headers, **{
                                        "Content-Disposition": f"attachment; filename=\"{name}\""}))
            return Response("", 404, headers=headers)
        return Response("", 400, headers=headers)
