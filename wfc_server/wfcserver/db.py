"""SQLite storage. One connection, used from the asyncio thread only."""

import json
import sqlite3
import time

SCHEMA = """
CREATE TABLE IF NOT EXISTS users (
    profileid   INTEGER PRIMARY KEY AUTOINCREMENT,
    userid      TEXT NOT NULL,
    gsbrcd      TEXT NOT NULL,
    gamecd      TEXT,
    macadr      TEXT,
    ingamesn    TEXT,
    uniquenick  TEXT,
    created     INTEGER,
    last_login  INTEGER,
    last_ip     TEXT,
    banned      INTEGER DEFAULT 0,
    UNIQUE (userid, gsbrcd)
);
CREATE TABLE IF NOT EXISTS consoles (
    macadr      TEXT PRIMARY KEY,
    userid      TEXT,
    first_seen  INTEGER,
    last_seen   INTEGER,
    banned      INTEGER DEFAULT 0
);
CREATE TABLE IF NOT EXISTS nas_tokens (
    token       TEXT PRIMARY KEY,
    challenge   TEXT,
    userid      TEXT,
    gsbrcd      TEXT,
    gamecd      TEXT,
    macadr      TEXT,
    ingamesn    TEXT,
    created     INTEGER
);
CREATE TABLE IF NOT EXISTS buddies (
    owner       INTEGER,
    buddy       INTEGER,
    status      TEXT,          -- 'requested' (owner asked buddy) or 'accepted'
    reason      TEXT,
    PRIMARY KEY (owner, buddy)
);
CREATE TABLE IF NOT EXISTS gts_deposits (
    pid         INTEGER PRIMARY KEY,
    record      BLOB,
    species     INTEGER, gender INTEGER, level INTEGER,
    want_species INTEGER, want_gender INTEGER, want_min INTEGER, want_max INTEGER,
    country     INTEGER,
    deposited   INTEGER,
    traded      INTEGER DEFAULT 0,
    result      BLOB,          -- the Pokemon received in exchange
    traded_with INTEGER,
    traded_at   INTEGER
);
CREATE TABLE IF NOT EXISTS gts_history (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    time INTEGER, depositor INTEGER, trader INTEGER, gave_species INTEGER, got_species INTEGER
);
CREATE TABLE IF NOT EXISTS bt_uploads (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    pid INTEGER, rank INTEGER, room INTEGER, wins INTEGER, record BLOB, created INTEGER
);
CREATE TABLE IF NOT EXISTS gt_videos (
    number INTEGER PRIMARY KEY AUTOINCREMENT,
    pid INTEGER, blob BLOB, created INTEGER, downloads INTEGER DEFAULT 0
);
CREATE TABLE IF NOT EXISTS gt_dressups (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    pid INTEGER, species INTEGER, blob BLOB, created INTEGER
);
CREATE TABLE IF NOT EXISTS gt_boxes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    pid INTEGER, category INTEGER, blob BLOB, created INTEGER
);
CREATE TABLE IF NOT EXISTS gt_rank_entries (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    week INTEGER, pid INTEGER, record_id INTEGER, value INTEGER,
    trainer_type INTEGER, birth_month INTEGER, species INTEGER
);
CREATE TABLE IF NOT EXISTS dls_files (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    gamecd TEXT, filename TEXT, attr1 TEXT, attr2 TEXT, attr3 TEXT,
    data BLOB, enabled INTEGER DEFAULT 1, created INTEGER
);
CREATE TABLE IF NOT EXISTS settings (
    key TEXT PRIMARY KEY, value TEXT
);
CREATE TABLE IF NOT EXISTS wii_profiles (
    pid INTEGER PRIMARY KEY, data BLOB, updated INTEGER
);
CREATE TABLE IF NOT EXISTS plaza_questionnaire (
    id INTEGER PRIMARY KEY AUTOINCREMENT, pid INTEGER, data BLOB, created INTEGER
);
"""


class Database:
    def __init__(self, path):
        self.conn = sqlite3.connect(path, isolation_level=None, check_same_thread=False)
        self.conn.row_factory = sqlite3.Row
        self.conn.execute("PRAGMA journal_mode=WAL")
        self.conn.executescript(SCHEMA)

    def q(self, sql, *args):
        return self.conn.execute(sql, args).fetchall()

    def one(self, sql, *args):
        return self.conn.execute(sql, args).fetchone()

    def run(self, sql, *args):
        cur = self.conn.execute(sql, args)
        return cur.lastrowid

    # settings -------------------------------------------------------------------------------------
    def get_setting(self, key, default=None):
        row = self.one("SELECT value FROM settings WHERE key = ?", key)
        return json.loads(row["value"]) if row else default

    def set_setting(self, key, value):
        self.run("INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)", key, json.dumps(value))

    # users ----------------------------------------------------------------------------------------
    def get_or_create_user(self, userid, gsbrcd, **fields):
        row = self.one("SELECT * FROM users WHERE userid = ? AND gsbrcd = ?", userid, gsbrcd)
        now = int(time.time())
        if row is None:
            self.run(
                "INSERT INTO users (userid, gsbrcd, gamecd, macadr, ingamesn, created, last_login) VALUES (?,?,?,?,?,?,?)",
                userid, gsbrcd, fields.get("gamecd"), fields.get("macadr"), fields.get("ingamesn"), now, now)
            row = self.one("SELECT * FROM users WHERE userid = ? AND gsbrcd = ?", userid, gsbrcd)
        return row

    def user(self, profileid):
        return self.one("SELECT * FROM users WHERE profileid = ?", profileid)


def now():
    return int(time.time())
