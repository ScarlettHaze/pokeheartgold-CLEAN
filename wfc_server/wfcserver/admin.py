"""The HTML admin panel: static files from panel/ plus a JSON API under /api/.

Log in with config.admin_password; the session is a random cookie kept in memory.
"""

import base64
import hmac
import json
import logging
import os
import secrets
import time
import urllib.parse

from . import gamedata
from .db import now
from .httpd import Response, json_response

log = logging.getLogger("wfc.admin")

PANEL_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), "panel"))
TYPES = {".html": "text/html; charset=utf-8", ".js": "application/javascript", ".css": "text/css",
         ".svg": "image/svg+xml", ".png": "image/png", ".ico": "image/x-icon"}
SESSION_TTL = 12 * 3600


def _row(r):
    d = dict(r)
    for k, v in list(d.items()):
        if isinstance(v, (bytes, bytearray)):
            d[k] = len(v)  # blobs are shown as their size
    return d


class AdminService:
    def __init__(self, server):
        self.server = server
        self.db = server.db
        self.sessions = {}   # token -> expiry

    # --- plumbing -------------------------------------------------------------------------------
    def _authed(self, req):
        cookies = {}
        for part in req.headers.get("cookie", "").split(";"):
            if "=" in part:
                k, v = part.strip().split("=", 1)
                cookies[k] = v
        token = cookies.get("wfc_session", "")
        exp = self.sessions.get(token)
        return bool(exp and exp > time.time())

    def _body(self, req):
        if not req.body:
            return {}
        try:
            return json.loads(req.body.decode("utf-8"))
        except ValueError:
            return {}

    async def handle(self, req):
        path = req.path
        if path == "/api/login" and req.method == "POST":
            return self.login(req)
        if path.startswith("/api/"):
            if not self._authed(req):
                return json_response({"error": "login required"}, 401)
            try:
                return self.api(req, path[5:].strip("/").split("/"))
            except (KeyError, ValueError, TypeError) as e:
                return json_response({"error": str(e)}, 400)
        return self.static(path)

    def static(self, path):
        name = "index.html" if path in ("/", "") else path.lstrip("/")
        full = os.path.normpath(os.path.join(PANEL_DIR, name))
        if not full.startswith(PANEL_DIR + os.sep) or not os.path.isfile(full):
            return Response("not found", 404)
        with open(full, "rb") as f:
            data = f.read()
        return Response(data, content_type=TYPES.get(os.path.splitext(full)[1], "application/octet-stream"),
                        headers={"Cache-Control": "no-cache"})

    def login(self, req):
        password = self._body(req).get("password", "")
        if not hmac.compare_digest(password.encode(), str(self.server.config.admin_password).encode()):
            log.warning("panel: failed login from %s", req.remote)
            return json_response({"error": "wrong password"}, 403)
        token = secrets.token_urlsafe(24)
        self.sessions[token] = time.time() + SESSION_TTL
        return Response(json.dumps({"ok": True}), content_type="application/json",
                        headers={"Set-Cookie": f"wfc_session={token}; HttpOnly; SameSite=Strict; Path=/"})

    # --- API ------------------------------------------------------------------------------------
    def api(self, req, parts):
        m = req.method
        name = parts[0]
        arg = parts[1] if len(parts) > 1 else None
        query = req.query

        if name == "logout":
            return json_response({"ok": True})
        if name == "status":
            return json_response(self.status())
        if name == "logs":
            after = int(query.get("after", "0") or 0)
            return json_response([l for l in self.server.logbuffer.lines if l["n"] > after])
        if name == "config":
            cfg = {k: v for k, v in self.server.config.items() if k not in ("admin_password",)}
            return json_response(cfg)

        if name == "users":
            if m == "POST" and arg:
                body = self._body(req)
                if "banned" in body:
                    self.db.run("UPDATE users SET banned = ? WHERE profileid = ?", int(bool(body["banned"])), int(arg))
                    if body["banned"] and int(arg) in self.server.gp_sessions:
                        self.server.gp_sessions[int(arg)].writer.close()
                return json_response({"ok": True})
            search = query.get("q", "")
            rows = self.db.q("SELECT * FROM users WHERE ? = '' OR ingamesn LIKE ? OR uniquenick LIKE ? "
                             "OR userid LIKE ? OR CAST(profileid AS TEXT) = ? ORDER BY last_login DESC LIMIT 500",
                             search, f"%{search}%", f"%{search}%", f"%{search}%", search)
            online = self.server.gp_sessions
            return json_response([dict(_row(r), online=r["profileid"] in online) for r in rows])

        if name == "consoles":
            if m == "POST" and arg:
                body = self._body(req)
                self.db.run("UPDATE consoles SET banned = ? WHERE macadr = ?", int(bool(body.get("banned"))), arg)
                return json_response({"ok": True})
            return json_response([_row(r) for r in self.db.q("SELECT * FROM consoles ORDER BY last_seen DESC LIMIT 500")])

        if name == "gts":
            if m == "DELETE" and arg:
                self.db.run("DELETE FROM gts_deposits WHERE pid = ?", int(arg))
                return json_response({"ok": True})
            rows = self.db.q("SELECT d.*, u.ingamesn FROM gts_deposits d LEFT JOIN users u ON u.profileid = d.pid "
                             "ORDER BY deposited DESC")
            return json_response([dict(_row(r), species_name=gamedata.species_name(r["species"]),
                                       want_name=gamedata.species_name(r["want_species"])) for r in rows])
        if name == "gts_history":
            rows = self.db.q("SELECT * FROM gts_history ORDER BY id DESC LIMIT 200")
            return json_response([dict(_row(r), gave=gamedata.species_name(r["gave_species"]),
                                       got=gamedata.species_name(r["got_species"])) for r in rows])

        if name == "battle_tower":
            if m == "DELETE" and arg:
                self.db.run("DELETE FROM bt_uploads WHERE id = ?", int(arg))
                return json_response({"ok": True})
            return json_response([_row(r) for r in self.db.q(
                "SELECT b.*, u.ingamesn FROM bt_uploads b LEFT JOIN users u ON u.profileid = b.pid "
                "ORDER BY rank, room, id DESC LIMIT 500")])

        if name in ("gt_videos", "gt_dressups", "gt_boxes"):
            key = {"gt_videos": "number", "gt_dressups": "id", "gt_boxes": "id"}[name]
            if m == "DELETE" and arg:
                self.db.run(f"DELETE FROM {name} WHERE {key} = ?", int(arg))
                return json_response({"ok": True})
            rows = self.db.q(f"SELECT t.*, u.ingamesn FROM {name} t LEFT JOIN users u ON u.profileid = t.pid "
                             f"ORDER BY {key} DESC LIMIT 500")
            out = []
            for r in rows:
                d = _row(r)
                if name == "gt_dressups":
                    d["species_name"] = gamedata.species_name(r["species"])
                if name == "gt_videos":
                    d["code"] = _video_code(10000000000 + r["number"])
                out.append(d)
            return json_response(out)

        if name == "rankings":
            from .global_terminal import week_number
            week = week_number()
            rows = self.db.q("SELECT week, record_id, COUNT(*) AS entries, SUM(value) AS total FROM gt_rank_entries "
                             "WHERE week >= ? GROUP BY week, record_id ORDER BY week DESC, record_id", week - 4)
            return json_response({"week": week, "rows": [dict(r) for r in rows]})

        if name == "dls":
            if m == "POST" and not arg:
                body = self._body(req)
                data = base64.b64decode(body["data"])
                filename = os.path.basename(body.get("filename") or "gift.myg")
                fid = self.db.run("INSERT INTO dls_files (gamecd, filename, attr1, attr2, attr3, data, enabled, created) "
                                  "VALUES (?,?,?,?,?,?,1,?)", body.get("gamecd", ""), filename,
                                  body.get("attr1", ""), body.get("attr2", ""), body.get("attr3", ""), data, now())
                log.info("panel: added Mystery Gift file %s (%d bytes)", filename, len(data))
                return json_response({"ok": True, "id": fid})
            if m == "POST" and arg:
                body = self._body(req)
                self.db.run("UPDATE dls_files SET enabled = ? WHERE id = ?", int(bool(body.get("enabled"))), int(arg))
                return json_response({"ok": True})
            if m == "DELETE" and arg:
                self.db.run("DELETE FROM dls_files WHERE id = ?", int(arg))
                return json_response({"ok": True})
            return json_response([_row(r) for r in self.db.q("SELECT * FROM dls_files ORDER BY id DESC")])

        if name == "settings":
            keys = ("motd", "gt_rank_records", "plaza_session_minutes", "plaza_questionnaire_blob")
            if m == "POST":
                body = self._body(req)
                for k in keys:
                    if k in body:
                        self.db.set_setting(k, body[k])
                return json_response({"ok": True})
            return json_response({k: self.db.get_setting(k) for k in keys})

        if name == "online":
            return json_response(self.online())

        if name == "kick" and arg and m == "POST":
            s = self.server.gp_sessions.get(int(arg))
            if s:
                s.writer.close()
            return json_response({"ok": bool(s)})

        return json_response({"error": "unknown endpoint"}, 404)

    # --- views ----------------------------------------------------------------------------------
    def status(self):
        s = self.server
        count = lambda t: self.db.one(f"SELECT COUNT(*) AS n FROM {t}")["n"]
        return {
            "uptime": int(time.time() - s.started),
            "public_ip": s.config.public_ip,
            "online": len(s.gp_sessions),
            "hosted": len(s.qr2_servers),
            "natneg": len(s.natneg),
            "peerchat_users": len(s.peerchat.clients) if s.peerchat else 0,
            "peerchat_channels": len(s.peerchat.channels) if s.peerchat else 0,
            "users": count("users"),
            "consoles": count("consoles"),
            "gts": count("gts_deposits"),
            "gts_trades": count("gts_history"),
            "bt": count("bt_uploads"),
            "videos": count("gt_videos"),
            "dressups": count("gt_dressups"),
            "boxes": count("gt_boxes"),
            "dls": count("dls_files"),
            "listeners": s.listeners,
            "stats": dict(s.stats),
        }

    def online(self):
        s = self.server
        players = []
        for pid, sess in list(s.gp_sessions.items()):
            u = self.db.user(pid)
            players.append({"profileid": pid, "ingamesn": u["ingamesn"] if u else "",
                            "uniquenick": u["uniquenick"] if u else "", "ip": (sess.peer or ("",))[0],
                            "gamecd": u["gamecd"] if u else ""})
        hosted = [{"addr": f"{h.addr[0]}:{h.addr[1]}", "game": h.gamename, "registered": h.registered,
                   "age": int(time.time() - h.last_seen),
                   "keys": {k: v for k, v in h.keys.items() if k in ("gamename", "numplayers", "maxplayers",
                                                                    "dwc_pid", "dwc_mtype", "dwc_mresv",
                                                                    "localip0", "publicip")}}
                  for h in list(s.qr2_servers.values())]
        channels = []
        if s.peerchat:
            channels = [{"name": c.name, "users": list(c.members), "topic": c.topic}
                        for c in list(s.peerchat.channels.values())]
        return {"players": players, "hosted": hosted, "channels": channels}


def _video_code(number):
    t = str(number).zfill(12)
    return f"{t[0:2]}-{t[2:7]}-{t[7:12]}"
