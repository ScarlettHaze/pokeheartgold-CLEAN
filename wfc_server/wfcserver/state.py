"""Process-wide state shared between the services and the panel."""

import collections
import logging
import time

log = logging.getLogger("wfc")


class LogBuffer(logging.Handler):
    """Keeps the last log lines for the panel."""

    def __init__(self, size=2000):
        super().__init__()
        self.lines = collections.deque(maxlen=size)
        self.counter = 0

    def emit(self, record):
        self.counter += 1
        self.lines.append({
            "n": self.counter,
            "time": record.created,
            "level": record.levelname,
            "service": record.name.split(".", 1)[-1],
            "msg": record.getMessage(),
        })


class Server:
    """Holds everything the services share: config, database and who is online."""

    def __init__(self, config, db):
        self.config = config
        self.db = db
        self.started = time.time()
        self.logbuffer = LogBuffer()
        self.gp_sessions = {}     # profileid -> gpcm.Session
        self.qr2_servers = {}     # (ip, port) -> qr2.HostedServer
        self.natneg = {}          # cookie -> natneg.Negotiation
        self.peerchat = None      # peerchat.ChatServer
        self.sb_connections = set()
        self.stats = collections.Counter()
        self.handles = []         # listening servers / transports, closed on shutdown
        self.listeners = {}       # service -> "ip:port" or error text, for the panel

    def is_banned(self, profileid=None, macadr=None):
        if profileid is not None:
            row = self.db.one("SELECT banned FROM users WHERE profileid = ?", profileid)
            if row and row["banned"]:
                return True
        if macadr:
            row = self.db.one("SELECT banned FROM consoles WHERE macadr = ?", macadr)
            if row and row["banned"]:
                return True
        return False
