"""Encodings and ciphers used by HG/SS's online code.

Every function here is a port of the client code in this decomp, so each one names the file it mirrors.
The server-side functions are the inverse of what the DS does.
"""

import base64
import hashlib
import struct

# --------------------------------------------------------------------------------------------------
# Base64 variants
# --------------------------------------------------------------------------------------------------

# NAS (nas.nintendowifi.net/ac) values: alphabet ends with "." and "-", "*" pads
# (lib/NitroDWC/asm/dwc_lib_data.s, "ABC...0123456789.-").
_STD = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
_NAS = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789.-"
_NAS_TO_STD = bytes.maketrans(_NAS + b"*", _STD + b"=")
_STD_TO_NAS = bytes.maketrans(_STD + b"=", _NAS + b"*")


def nas_b64encode(data: bytes) -> str:
    return base64.b64encode(data).translate(_STD_TO_NAS).decode("ascii")


def nas_b64decode(text) -> bytes:
    if isinstance(text, str):
        text = text.encode("latin-1")
    text = text.strip().translate(_NAS_TO_STD)
    text += b"=" * (-len(text) % 4)
    return base64.b64decode(text)


# GameSpy B64Encode type 2 (gpB64ExtraChars2 = "-", "_", "="), lib/NitroDWC/src/gp_api.c.
def gs_b64encode(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).decode("ascii")


def gs_b64decode(text) -> bytes:
    if isinstance(text, bytes):
        text = text.decode("latin-1")
    text = text.strip()
    text += "=" * (-len(text) % 4)
    return base64.urlsafe_b64decode(text)


# --------------------------------------------------------------------------------------------------
# Game stats (GTS, Battle Tower, setProfile): src/game_stats_request.c
# --------------------------------------------------------------------------------------------------

GAMESTATS_SALT = b"sAdeqWo3voLeC5r16DYv"
GAMESTATS_CHECKSUM_XOR = 0x4A3B2C1D


class _GameStatsRng:
    def __init__(self, seed):
        self.state = (seed | (seed << 16)) & 0xFFFFFFFF

    def next(self):
        self.state = (self.state * 0x45 + 0x1111) & 0x7FFFFFFF
        return (self.state >> 16) & 0xFF


def gamestats_hash(challenge: bytes) -> str:
    """The hash the DS sends: SHA1(salt + 32-char challenge), lowercase hex."""
    return hashlib.sha1(GAMESTATS_SALT + challenge).hexdigest()


def gamestats_encode(pid: int, payload: bytes) -> str:
    """Client side (GameStats_EncodePayload), used by the tests and the panel's simulator."""
    key = struct.pack("<I", pid & 0xFFFFFFFF)
    checksum = sum(key) + sum(payload)
    rng = _GameStatsRng(checksum)
    body = bytes(b ^ rng.next() for b in key + payload)
    header = struct.pack(">I", (checksum ^ GAMESTATS_CHECKSUM_XOR) & 0xFFFFFFFF)
    return gs_b64encode(header + body)


def gamestats_decode(data_text) -> tuple:
    """Server side: returns (pid, payload, checksum_ok)."""
    raw = gs_b64decode(data_text)
    if len(raw) < 8:
        raise ValueError("game stats data too short")
    checksum = struct.unpack(">I", raw[:4])[0] ^ GAMESTATS_CHECKSUM_XOR
    rng = _GameStatsRng(checksum)
    plain = bytes(b ^ rng.next() for b in raw[4:])
    pid = struct.unpack("<I", plain[:4])[0]
    payload = plain[4:]
    ok = (sum(plain) & 0xFFFFFFFF) == checksum
    return pid, payload, ok


# --------------------------------------------------------------------------------------------------
# Stats upload (Wi-Fi Plaza web pages): src/stats_upload.c
# --------------------------------------------------------------------------------------------------

class StatsUploadKey:
    """Parses the key string given to StatsUpload_Start."""

    def __init__(self, key: str):
        self.secret = key[:20].encode("ascii")
        self.multiplier = int(key[20:28], 16)
        self.increment = int(key[28:36], 16)
        self.modulus = int(key[36:44], 16)
        self.checksum_key = int(key[44:52], 16)
        self.game_name = key[52:]

    def _rng(self, seed):
        state = (seed | (seed << 16)) & 0xFFFFFFFF
        while True:
            state = (self.multiplier * state + self.increment) % self.modulus
            yield (state >> 16) & 0xFF

    def encode(self, pid: int, body: bytes) -> str:
        """Client side (StatsUpload_EncodeData with the {pid, size} header)."""
        plain = struct.pack("<ii", pid, len(body)) + body
        total = sum(plain) & 0xFFFFFFFF
        rng = self._rng(total)
        enc = bytes(b ^ next(rng) for b in plain)
        return gs_b64encode(struct.pack(">I", total ^ self.checksum_key) + enc)

    def decode(self, data_text) -> tuple:
        """Server side: returns (pid, body, checksum_ok)."""
        raw = gs_b64decode(data_text)
        if len(raw) < 12:
            raise ValueError("stats upload data too short")
        total = struct.unpack(">I", raw[:4])[0] ^ self.checksum_key
        rng = self._rng(total)
        plain = bytes(b ^ next(rng) for b in raw[4:])
        pid, size = struct.unpack("<ii", plain[:8])
        body = plain[8:8 + max(size, 0)]
        return pid, body, (sum(plain) & 0xFFFFFFFF) == total

    def challenge_hash(self, challenge: bytes) -> str:
        return hashlib.sha1(self.secret + challenge).hexdigest()

    def sign_response(self, body: bytes) -> bytes:
        """The reply the DS accepts: body + hex SHA1(secret + b64(body) + secret) (StatsUpload_CheckResponseHash)."""
        digest = hashlib.sha1(self.secret + gs_b64encode(body).encode("ascii") + self.secret).hexdigest()
        return body + digest.encode("ascii")


PLAZA_KEY = StatsUploadKey("uLMOGEiiJogofchScpXb000244fd00006015100000005b440e7epokemondpds")


# --------------------------------------------------------------------------------------------------
# GameSpy server browser list encryption: lib/NitroDWC/src/sb_query_engine.c (GOACryptInit / GOADecryptByte)
# --------------------------------------------------------------------------------------------------

def _keyrand(state, maximum, key, value_pos):
    if not maximum:
        return 0
    mask = 1
    while mask < maximum:
        mask = (mask << 1) + 1
    count = 0
    while True:
        value, pos = value_pos
        value = (state[value] + key[pos]) & 0xFF
        pos += 1
        if pos >= len(key):
            pos = 0
            value = (value + len(key)) & 0xFF
        value_pos[0], value_pos[1] = value, pos
        r = mask & value
        count += 1
        if count > 11:
            r %= maximum
        if r <= maximum:
            return r


class GOACipher:
    def __init__(self, key: bytes):
        state = list(range(256)) + [0] * 5
        value_pos = [0, 0]
        for i in range(255, -1, -1):
            index = _keyrand(state, i, key, value_pos)
            state[i], state[index] = state[index], state[i]
        state[256] = state[1]
        state[257] = state[3]
        state[258] = state[5]
        state[259] = state[7]
        state[260] = state[value_pos[0]]
        self.s = state

    def _step(self):
        s = self.s
        old = s[256]
        s[256] = (s[256] + 1) & 0xFF
        s[257] = (s[257] + s[old]) & 0xFF
        tmp = s[s[260]]
        s[s[260]] = s[s[257]]
        s[s[257]] = s[s[259]]
        s[s[259]] = s[s[256]]
        s[s[256]] = tmp
        s[258] = (s[258] + s[tmp]) & 0xFF
        return (s[(s[s[258]] + s[s[256]]) & 0xFF]
                ^ s[s[(s[s[257]] + s[s[259]] + s[s[260]]) & 0xFF]])

    def decrypt(self, data: bytes) -> bytes:
        out = bytearray()
        for c in data:
            p = c ^ self._step()
            self.s[259] = p
            self.s[260] = c
            out.append(p)
        return bytes(out)

    def encrypt(self, data: bytes) -> bytes:
        out = bytearray()
        for p in data:
            c = p ^ self._step()
            self.s[259] = p
            self.s[260] = c
            out.append(c)
        return bytes(out)


def sb_mix_challenge(client_challenge: bytes, secret_key: bytes, server_random: bytes) -> bytes:
    """InitCryptKey (sb_serverlist.c): mixes the server's random bytes into the 8-byte list challenge."""
    ch = bytearray(client_challenge[:8])
    for i, d in enumerate(server_random):
        first = i % 8
        second = (i * secret_key[i % len(secret_key)]) % 8
        ch[second] ^= ch[first] ^ d
    return bytes(ch)


# --------------------------------------------------------------------------------------------------
# Peerchat (Wi-Fi Plaza): src/chat/chat_cipher.c
# --------------------------------------------------------------------------------------------------

class PeerchatCipher:
    def __init__(self, challenge: bytes, game_key: bytes):
        key = bytes(c ^ game_key[i % len(game_key)] for i, c in enumerate(challenge))  # gs_xcode_buf
        state = [255 - i for i in range(256)]  # gs_prepare_key
        j = k = 0
        for i in range(256):
            t = state[i]
            j = (j + key[k] + t) & 0xFF
            state[i] = state[j]
            state[j] = t
            k = (k + 1) % len(key)
        self.state, self.x, self.y = state, 0, 0

    def crypt(self, data: bytes) -> bytes:  # gs_crypt (symmetric)
        s, x, y = self.state, self.x, self.y
        out = bytearray(data)
        for n in range(len(out)):
            x = (x + 1) & 0xFF
            t = s[x]
            y = (y + t) & 0xFF
            s[x] = s[y]
            s[y] = t
            out[n] ^= s[(s[x] + t) & 0xFF]
        self.x, self.y = x, y
        return bytes(out)


# --------------------------------------------------------------------------------------------------
# Global Terminal socket (pkgdsprod.nintendo.co.jp:12400): src/global_terminal/global_terminal_socket.c
# --------------------------------------------------------------------------------------------------

GT_CIPHER = bytes.fromhex(
    "931833280b07038202438a86db383419d6f959b2ad6a7dbceee03a3fca4c2568f4a95bf722605a6ffa1b79e917b1009caa5e9d"
    "ffeaa00d4b75f661855dbbdcfb642e7aabf1e8440cb88fa80a8ebde13bfc3c9f1a56c5e2f547d9d78ccd97f07b8bc34f4504908"
    "11e6bc9d373c6e724ba32f3c0ec57ccc4b6c1aeaf88f284ce4a0f9441b4742ad1701cd4b0c20908169bb58d2bd289b799a13065"
    "54409671febf3106e514e6da4826ac879ad8a6eb92cffd771d219e3635533ed0d562585f637c7e5229122c78059155e3a2b9f85"
    "09513807f1127cb374e5115efa7724d8349a469de20a367df1042396c2dc723e4ddedbe66b32f016e6dc81f98a546765c3d0e"
)
assert len(GT_CIPHER) == 256


def gt_xor(data: bytes) -> bytes:
    """GlobalTerminalSocket_Encode / _Decode (they are the same operation)."""
    if not data:
        return b""
    size = len(data)
    seed = data[0]
    out = bytearray(data)
    for i in range(1, size):
        out[i] ^= GT_CIPHER[(seed + i + size) & 0xFF]
    return bytes(out)


# --------------------------------------------------------------------------------------------------
# GameSpy presence (gpcm) login proof: lib/NitroDWC/src/gp_connect.c
# --------------------------------------------------------------------------------------------------

def _md5hex(text: str) -> str:
    return hashlib.md5(text.encode("latin-1")).hexdigest()


def gp_login_response(password: str, user: str, user_challenge: str, server_challenge: str) -> str:
    pw = _md5hex(password)
    return _md5hex(pw + " " * 48 + user + user_challenge + server_challenge + pw)


def gp_login_proof(password: str, user: str, user_challenge: str, server_challenge: str) -> str:
    pw = _md5hex(password)
    return _md5hex(pw + " " * 48 + user + server_challenge + user_challenge + pw)


# --------------------------------------------------------------------------------------------------
# QR2 challenge response: lib/NitroDWC/src/server_report.c (gs_encrypt + gs_encode)
# --------------------------------------------------------------------------------------------------

def _gs_encrypt(key: bytes, data: bytearray):
    state = list(range(256))
    j = 0
    for i in range(256):
        j = (j + state[i] + key[i % len(key)]) & 0xFF
        state[i], state[j] = state[j], state[i]
    i = j = 0
    for n in range(len(data)):
        i = (i + data[n] + 1) & 0xFF
        j = (j + state[i]) & 0xFF
        state[i], state[j] = state[j], state[i]
        data[n] ^= state[(state[i] + state[j]) & 0xFF]


def _encode_ct(c):
    if c < 26:
        return c + ord("A")
    if c < 52:
        return c + ord("a") - 26
    if c < 62:
        return c + ord("0") - 52
    if c == 62:
        return ord("+")
    if c == 63:
        return ord("/")
    return 0


def qr2_challenge_response(secret_key: bytes, challenge: bytes) -> bytes:
    """What a correct client answers to a heartbeat challenge (used to validate, when enabled)."""
    data = bytearray(challenge)
    _gs_encrypt(secret_key, data)
    out = bytearray()
    for i in range(0, len(data), 3):
        chunk = data[i:i + 3]
        chunk += bytes(3 - len(chunk))
        out += bytes([
            _encode_ct(chunk[0] >> 2),
            _encode_ct(((chunk[0] & 3) << 4) | (chunk[1] >> 4)),
            _encode_ct(((chunk[1] & 0xF) << 2) | (chunk[2] >> 6)),
            _encode_ct(chunk[2] & 0x3F),
        ])
    return bytes(out)
