"""End-to-end smoke test: starts the whole server on free ports and talks to each service like a DS would.

Run from wfc_server/:  python -m unittest discover -s tests -v
"""

import asyncio
import json
import os
import shutil
import socket
import ssl
import struct
import subprocess
import sys
import tempfile
import unittest
import urllib.parse

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

from wfcserver import codecs, config, main  # noqa: E402
from wfcserver.gamespy import parse_msg  # noqa: E402


def free_port(kind=socket.SOCK_STREAM):
    s = socket.socket(socket.AF_INET, kind)
    s.bind(("127.0.0.1", 0))
    port = s.getsockname()[1]
    s.close()
    return port


async def http(port, method, path, host, body=b"", headers=None):
    reader, writer = await asyncio.open_connection("127.0.0.1", port)
    head = f"{method} {path} HTTP/1.1\r\nHost: {host}\r\nContent-Length: {len(body)}\r\n"
    for k, v in (headers or {}).items():
        head += f"{k}: {v}\r\n"
    writer.write(head.encode() + b"\r\n" + body)
    await writer.drain()
    data = await reader.read()
    writer.close()
    head, _, payload = data.partition(b"\r\n\r\n")
    lines = head.decode("latin-1").split("\r\n")
    status = int(lines[0].split()[1])
    hdrs = {l.split(":", 1)[0].lower(): l.split(":", 1)[1].strip() for l in lines[1:] if ":" in l}
    return status, hdrs, payload


def make_throwaway_p12(dirpath):
    """Create a self-signed 1024-bit/SHA-1 cert and bundle it as a .p12. Returns its path, or None."""
    if not shutil.which("openssl"):
        return None
    cert = os.path.join(dirpath, "c.pem")
    key = os.path.join(dirpath, "k.pem")
    p12 = os.path.join(dirpath, "server.p12")
    try:
        subprocess.run(["openssl", "req", "-x509", "-newkey", "rsa:1024", "-keyout", key, "-out", cert,
                        "-days", "1", "-nodes", "-sha1", "-subj", "/CN=nas.nintendowifi.net"],
                       check=True, capture_output=True, timeout=30)
        subprocess.run(["openssl", "pkcs12", "-export", "-inkey", key, "-in", cert, "-out", p12,
                        "-passout", "pass:test", "-name", "test"],
                       check=True, capture_output=True, timeout=30)
    except (subprocess.CalledProcessError, subprocess.TimeoutExpired):
        return None
    return p12 if os.path.exists(p12) else None


def ds_like_ssl_context():
    ctx = ssl.create_default_context()
    ctx.check_hostname = False
    ctx.verify_mode = ssl.CERT_NONE
    try:
        ctx.minimum_version = ssl.TLSVersion.MINIMUM_SUPPORTED
    except (ValueError, AttributeError):
        pass
    try:
        ctx.set_ciphers("ALL:@SECLEVEL=0")
    except ssl.SSLError:
        pass
    return ctx


class SmokeTest(unittest.IsolatedAsyncioTestCase):
    async def asyncSetUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        cfg = config.load(None)
        cfg.update({
            "public_ip": "127.0.0.1", "bind": "127.0.0.1",
            "database": os.path.join(self.tmp.name, "test.sqlite3"),
            "admin_password": "secret", "dns_upstream": "127.0.0.1", "https_port": 0,
        })
        for key in ("http_port", "admin_port", "gpcm_port", "gpsp_port", "sb_port", "peerchat_port",
                    "global_terminal_port"):
            cfg[key] = free_port()
        for key in ("qr2_port", "natneg_port", "dns_port"):
            cfg[key] = free_port(socket.SOCK_DGRAM)
        # A throwaway, self-signed PKCS#12 (weak 1024-bit/SHA-1 like the DS needs) to exercise the
        # HTTPS + .p12 path. Generated at test time, so no real certificate is shipped in the repo.
        self.https = make_throwaway_p12(self.tmp.name)
        if self.https:
            cfg.update({"https_port": free_port(), "https_cert": self.https, "https_p12_password": "test"})
        self.cfg = cfg
        self.task = asyncio.create_task(main.run(cfg))
        await asyncio.sleep(0.3)

    async def asyncTearDown(self):
        self.task.cancel()
        try:
            await self.task
        except (asyncio.CancelledError, Exception):
            pass
        self.tmp.cleanup()

    async def nas_login(self):
        fields = {"action": "login", "userid": "1234567890123", "gsbrcd": "IPKEabcd1234", "gamecd": "IPKE",
                  "macadr": "0009bf112233", "sdkver": "001000", "makercd": "01"}
        body = "&".join(f"{k}={codecs.nas_b64encode(v.encode())}" for k, v in fields.items()).encode()
        status, _, payload = await http(self.cfg.http_port, "POST", "/ac", "nas.nintendowifi.net", body)
        self.assertEqual(status, 200)
        reply = {k: codecs.nas_b64decode(v).decode() for k, v in urllib.parse.parse_qsl(payload.decode())}
        self.assertEqual(reply["returncd"], "001")
        return reply

    async def test_nas_and_gpcm_login(self):
        reply = await self.nas_login()
        reader, writer = await asyncio.open_connection("127.0.0.1", self.cfg.gpcm_port)
        first = parse_msg((await reader.readuntil(b"\\final\\")).decode()[:-7])
        server_challenge = first["challenge"]
        client_challenge = "ABCDEFGHIJKLMNOPQRSTUVWXYZ012345"
        response = codecs.gp_login_response(reply["challenge"], reply["token"], client_challenge, server_challenge)
        writer.write((f"\\login\\\\challenge\\{client_challenge}\\authtoken\\{reply['token']}"
                      f"\\partnerid\\11\\response\\{response}\\firewall\\1\\port\\0\\productid\\10727"
                      f"\\gamename\\pokemondpds\\namespaceid\\16\\sdkrevision\\3\\quiet\\0\\id\\1\\final\\").encode())
        await writer.drain()
        msg = parse_msg((await asyncio.wait_for(reader.readuntil(b"\\final\\"), 3)).decode()[:-7])
        writer.close()
        self.assertEqual(msg.get("lc"), "2", msg)
        self.assertEqual(msg["proof"], codecs.gp_login_proof(reply["challenge"], reply["token"], client_challenge,
                                                             server_challenge))

    async def test_https_nas_login(self):
        if not self.https:
            self.skipTest("openssl not available to make a throwaway certificate")
        fields = {"action": "login", "userid": "1234567890123", "gsbrcd": "IPKEabcd1234", "gamecd": "IPKE",
                  "macadr": "0009bf112233", "sdkver": "001000", "makercd": "01"}
        body = "&".join(f"{k}={codecs.nas_b64encode(v.encode())}" for k, v in fields.items()).encode()
        reader, writer = await asyncio.open_connection(
            "127.0.0.1", self.cfg.https_port, ssl=ds_like_ssl_context(), server_hostname="nas.nintendowifi.net")
        writer.write(b"POST /ac HTTP/1.1\r\nHost: nas.nintendowifi.net\r\nContent-Length: %d\r\n\r\n" % len(body)
                     + body)
        await writer.drain()
        data = await asyncio.wait_for(reader.read(), 5)
        writer.close()
        head, _, payload = data.partition(b"\r\n\r\n")
        self.assertIn(b"200", head.split(b"\r\n")[0])
        reply = {k: codecs.nas_b64decode(v).decode() for k, v in urllib.parse.parse_qsl(payload.decode())}
        self.assertEqual(reply["returncd"], "001")
        self.assertIn("token", reply)

    async def test_gamestats_challenge_and_gts_info(self):
        pid = 4321
        path = f"/pokemondpds/worldexchange/info.asp?pid={pid}"
        status, _, challenge = await http(self.cfg.http_port, "GET", path, "gamestats2.gs.nintendowifi.net")
        self.assertEqual(len(challenge), 32)
        data = codecs.gamestats_encode(pid, b"")
        h = codecs.gamestats_hash(challenge)
        status, _, payload = await http(self.cfg.http_port, "GET", f"{path}&hash={h}&data={data}",
                                        "gamestats2.gs.nintendowifi.net")
        self.assertEqual(status, 200)
        self.assertFalse(payload.startswith(b"error"), payload)

    async def gt_request(self, command, payload=b"", pid=1):
        login = struct.pack("<IBB", pid, 7, 2) + bytes(0x132)
        body = struct.pack("<HH", command, 0) + login + payload
        reader, writer = await asyncio.open_connection("127.0.0.1", self.cfg.global_terminal_port)
        writer.write(struct.pack("<I", len(body) + 4) + codecs.gt_xor(body))
        await writer.drain()
        data = await asyncio.wait_for(reader.read(), 3)
        writer.close()
        self.assertEqual(struct.unpack_from("<I", data)[0], len(data))
        dec = codecs.gt_xor(data[4:])
        cmd, result = struct.unpack_from("<HH", dec)
        self.assertEqual(cmd, command)
        return result, dec[4:]

    async def test_global_terminal(self):
        result, body = await self.gt_request(22000)
        self.assertEqual((result, body[:3]), (0, bytes([1, 2, 3])))
        result, body = await self.gt_request(22001, bytes(36))
        self.assertEqual((result, len(body)), (0, 0x630))
        video = bytearray(7500)
        video[0x80:0x84] = b"TEST"
        result, body = await self.gt_request(23000, bytes(video))
        self.assertEqual(result, 0)
        number = struct.unpack("<Q", body)[0]
        result, body = await self.gt_request(23001, bytes(28))
        self.assertEqual(result, 0)
        self.assertEqual(struct.unpack_from("<i", body)[0], 1)
        result, body = await self.gt_request(23002, struct.pack("<QI", number, 0x140))
        self.assertEqual(result, 0)
        self.assertEqual(struct.unpack_from("<Q", body, 4)[0], number)
        self.assertEqual(body[12 + 0x80:12 + 0x84], b"TEST")
        self.assertEqual(struct.unpack_from("<Q", body, 12 + 0xD8)[0], number)
        result, _ = await self.gt_request(23003, struct.pack("<Q", number))
        self.assertEqual(result, 0)

    async def test_dns(self):
        loop = asyncio.get_running_loop()
        sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        sock.setblocking(False)
        q = struct.pack(">HHHHHH", 0x1234, 0x0100, 1, 0, 0, 0)
        for label in "gamestats2.gs.nintendowifi.net".split("."):
            q += bytes([len(label)]) + label.encode()
        q += b"\0" + struct.pack(">HH", 1, 1)
        await loop.sock_sendto(sock, q, ("127.0.0.1", self.cfg.dns_port))
        data = await asyncio.wait_for(loop.sock_recv(sock, 512), 3)
        sock.close()
        self.assertEqual(struct.unpack_from(">H", data)[0], 0x1234)
        self.assertEqual(struct.unpack_from(">H", data, 6)[0], 1)
        self.assertEqual(data[-4:], socket.inet_aton("127.0.0.1"))

    async def test_qr2_available(self):
        loop = asyncio.get_running_loop()
        sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        sock.setblocking(False)
        await loop.sock_sendto(sock, b"\x09\0\0\0\0pokemondpds\0", ("127.0.0.1", self.cfg.qr2_port))
        data = await asyncio.wait_for(loop.sock_recv(sock, 512), 3)
        sock.close()
        self.assertTrue(data.startswith(b"\xfe\xfd\x09"), data)

    async def test_peerchat(self):
        reader, writer = await asyncio.open_connection("127.0.0.1", self.cfg.peerchat_port)
        writer.write(b"CRYPT des 1 pokemonplatds\r\n")
        line = (await asyncio.wait_for(reader.readline(), 3)).decode().split()
        self.assertEqual(line[1], "705")
        server_in, server_out = line[3], line[4]
        key = b"IIup73"
        tx = codecs.PeerchatCipher(server_in.encode(), key)
        rx = codecs.PeerchatCipher(server_out.encode(), key)
        writer.write(tx.crypt(b"USER X 127.0.0.1 s :X\r\nNICK tester\r\n"))
        await writer.drain()
        data = rx.crypt(await asyncio.wait_for(reader.read(4096), 3))
        writer.close()
        self.assertIn(b" 001 tester ", data)

    async def test_admin_panel(self):
        port = self.cfg.admin_port
        status, _, page = await http(port, "GET", "/", "localhost")
        self.assertEqual(status, 200)
        self.assertIn(b"WFC Server", page)
        status, _, _ = await http(port, "GET", "/api/status", "localhost")
        self.assertEqual(status, 401)
        status, hdrs, _ = await http(port, "POST", "/api/login", "localhost", json.dumps({"password": "secret"}).encode())
        self.assertEqual(status, 200)
        cookie = hdrs["set-cookie"].split(";")[0]
        await self.nas_login()
        status, _, body = await http(port, "GET", "/api/status", "localhost", headers={"Cookie": cookie})
        self.assertEqual(status, 200)
        st = json.loads(body)
        self.assertEqual(st["users"], 1)
        self.assertTrue(all(not str(v).startswith("error") for v in st["listeners"].values()), st["listeners"])
        for endpoint in ("users", "consoles", "gts", "gts_history", "battle_tower", "gt_videos", "gt_dressups",
                         "gt_boxes", "rankings", "dls", "settings", "online", "logs", "config"):
            status, _, body = await http(port, "GET", "/api/" + endpoint, "localhost", headers={"Cookie": cookie})
            self.assertEqual(status, 200, endpoint + ": " + body.decode())
        gift = {"filename": "gift.myg", "data": "AAECAw==", "gamecd": "IPKE"}
        status, _, _ = await http(port, "POST", "/api/dls", "localhost", json.dumps(gift).encode(),
                                  headers={"Cookie": cookie, "Content-Type": "application/json"})
        self.assertEqual(status, 200)
        body = urllib.parse.urlencode({"action": codecs.nas_b64encode(b"count"),
                                       "gamecd": codecs.nas_b64encode(b"IPKE")}).encode()
        status, _, count = await http(self.cfg.http_port, "POST", "/download", "dls1.nintendowifi.net", body)
        self.assertEqual(count, b"1")


if __name__ == "__main__":
    unittest.main()
