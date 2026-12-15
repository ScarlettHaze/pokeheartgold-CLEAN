"""Server settings: defaults, overridden by a JSON file (see config.example.json)."""

import json
import os

DEFAULTS = {
    # The address the DS should reach this server at (the DNS server answers every redirected host with it).
    # "auto" picks this machine's LAN address.
    "public_ip": "auto",
    "bind": "0.0.0.0",
    "database": "wfc.sqlite3",

    "http_port": 80,            # NAS, conntest, gamestats2 (GTS / Battle Tower / Plaza web), DLS
    "https_port": 0,            # 0 = off. See README: the DS's SSL needs a legacy SSL front end
    "https_cert": "",
    "https_key": "",
    "https_p12_password": "",   # for a .p12/.pfx bundle in https_cert
    "admin_port": 9009,         # HTML panel
    "admin_password": "change-me",

    "dns_port": 53,             # 0 = off
    # Address the DNS server binds to; empty = "bind". Set it to this machine's LAN IP when something
    # else (e.g. systemd-resolved on 127.0.0.53) already owns port 53 on all addresses.
    "dns_bind": "",
    "dns_upstream": "1.1.1.1",
    # Host suffixes the DNS server answers with public_ip. Everything else is forwarded upstream.
    "dns_redirect": [
        "nintendowifi.net",
        "gamespy.com",
        "pkgdsprod.nintendo.co.jp",
        "conntest.nintendowifi.net",
    ],

    "gpcm_port": 29900,
    "gpsp_port": 29901,
    "qr2_port": 27900,          # master server + availability check (UDP)
    "sb_port": 28910,           # server browser (TCP)
    "natneg_port": 27901,       # UDP
    "peerchat_port": 6667,
    "global_terminal_port": 12400,

    # GameSpy games this server accepts: game name -> secret key.
    "games": {
        "pokemondpds": "1vTlwb",
        "pokemonplatds": "IIup73",
    },

    # Checks the gamestats hash and payload checksum (turn off to debug a client).
    "strict_gamestats": True,
    # Accepts any GPCM login response (useful if NAS tokens were lost across a restart).
    "strict_gp_login": True,

    "battle_tower_rooms_per_rank": 10,
    "log_level": "INFO",
}


class Config(dict):
    def __getattr__(self, name):
        try:
            return self[name]
        except KeyError as e:
            raise AttributeError(name) from e


def load(path=None):
    cfg = Config(DEFAULTS)
    if path and os.path.exists(path):
        with open(path, encoding="utf-8") as f:
            cfg.update(json.load(f))
    if cfg["public_ip"] == "auto":
        cfg["public_ip"] = _guess_lan_ip()
    return cfg


def _guess_lan_ip():
    import socket
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        s.connect(("10.255.255.255", 1))  # no packet is sent
        return s.getsockname()[0]
    except OSError:
        return "127.0.0.1"
    finally:
        s.close()
