"""Matchmaking: QR2 master (UDP 27900, hosts report themselves) + server browser (TCP 28910, clients list hosts).

QR2 client side: lib/NitroDWC/src/server_report.c. Server-browser client side: lib/NitroDWC/src/sb_serverlist.c,
encryption in sb_query_engine.c (codecs.GOACipher).
"""

import asyncio
import logging
import secrets
import socket
import struct
import time

from . import codecs
from .sbfilter import evaluate as filter_eval

log = logging.getLogger("wfc.master")
logsb = logging.getLogger("wfc.sb")

QR_MAGIC = b"\xfe\xfd"
# QR2 packet types (server_report.c)
QR_QUERY, QR_CHALLENGE, QR_ECHO, QR_HEARTBEAT, QR_ADDERROR = 0, 1, 2, 3, 4
QR_ECHO_RESPONSE, QR_CLIENT_MESSAGE, QR_CLIENT_MESSAGE_ACK, QR_KEEPALIVE = 5, 6, 7, 8
QR_AVAILABLE, QR_CLIENT_REGISTERED = 9, 10

# server list flags (sb_internal.h)
UNSOLICITED_UDP_FLAG = 1
PRIVATE_IP_FLAG = 2
CONNECT_NEGOTIATE_FLAG = 4
ICMP_IP_FLAG = 8
NONSTANDARD_PORT_FLAG = 16
NONSTANDARD_PRIVATE_PORT_FLAG = 32
HAS_KEYS_FLAG = 64
HAS_FULL_RULES_FLAG = 128


class HostedServer:
    def __init__(self, addr, instance_key):
        self.addr = addr                    # (ip, port) as the master sees it
        self.instance_key = instance_key
        self.keys = {}
        self.last_seen = time.time()
        self.registered = False
        self.challenge = None

    @property
    def gamename(self):
        return self.keys.get("gamename", "")


class QR2Protocol(asyncio.DatagramProtocol):
    def __init__(self, server):
        self.server = server
        self.transport = None

    def connection_made(self, transport):
        self.transport = transport
        self.server.qr2_transport = transport

    def datagram_received(self, data, addr):
        if len(data) < 5:
            return
        ptype = data[0]
        key = data[1:5]
        body = data[5:]
        if ptype == QR_AVAILABLE:
            # gsiAvailableCheck (ap_connect.c): 0xFE 0xFD 0x09 + 4 zero bytes, status 0 = available
            self.transport.sendto(QR_MAGIC + bytes([QR_AVAILABLE]) + b"\x00\x00\x00\x00", addr)
            return
        if ptype == QR_HEARTBEAT:
            self.on_heartbeat(addr, key, body)
        elif ptype == QR_CHALLENGE:
            self.on_challenge_response(addr, key, body)
        elif ptype == QR_KEEPALIVE:
            hs = self.server.qr2_servers.get(addr)
            if hs:
                hs.last_seen = time.time()
        elif ptype == QR_CLIENT_MESSAGE_ACK:
            pass

    def on_heartbeat(self, addr, key, body):
        # body: key\0value\0 ... \0 (then player/team sections we don't need)
        parts = body.split(b"\x00")
        keys = {}
        i = 0
        while i + 1 < len(parts) and parts[i]:
            keys[parts[i].decode("latin-1")] = parts[i + 1].decode("latin-1")
            i += 2
        hs = self.server.qr2_servers.get(addr)
        if hs is None or hs.instance_key != key:
            hs = HostedServer(addr, key)
            self.server.qr2_servers[addr] = hs
        hs.keys.update(keys)
        hs.last_seen = time.time()
        if keys.get("statechanged") == "2":
            # host is shutting down
            self.server.qr2_servers.pop(addr, None)
            return
        if not hs.registered:
            # Challenge: random text + "%08X%04X" of the public address (handle_public_address reads the
            # last 12 chars), NUL-terminated.
            ip = struct.unpack(">I", socket.inet_aton(addr[0]))[0]
            hs.challenge = secrets.token_hex(3).upper() + "00" + f"{ip:08X}{addr[1]:04X}"
            self.transport.sendto(QR_MAGIC + bytes([QR_CHALLENGE]) + key + hs.challenge.encode() + b"\x00", addr)

    def on_challenge_response(self, addr, key, body):
        hs = self.server.qr2_servers.get(addr)
        if hs is None:
            return
        hs.registered = True
        self.transport.sendto(QR_MAGIC + bytes([QR_CLIENT_REGISTERED]) + key, addr)
        log.info("QR2: %s:%d hosting %s", addr[0], addr[1], hs.gamename)

    def send_client_message(self, target_addr, message: bytes):
        hs = self.server.qr2_servers.get(target_addr)
        if hs is None:
            return False
        msg_key = secrets.token_bytes(4)
        self.transport.sendto(QR_MAGIC + bytes([QR_CLIENT_MESSAGE]) + hs.instance_key + msg_key + message,
                              target_addr)
        return True


async def prune_loop(server):
    while True:
        await asyncio.sleep(30)
        cutoff = time.time() - 180
        for addr in [a for a, s in server.qr2_servers.items() if s.last_seen < cutoff]:
            server.qr2_servers.pop(addr, None)


# ---------------------------------------------------------------------------------------------------------
# Server browser
# ---------------------------------------------------------------------------------------------------------

def _read_nts(data, pos):
    end = data.index(b"\x00", pos)
    return data[pos:end].decode("latin-1"), end + 1


class ServerBrowserSession:
    def __init__(self, server, reader, writer):
        self.server = server
        self.reader = reader
        self.writer = writer
        self.peer = writer.get_extra_info("peername")
        self.cipher = None

    async def run(self):
        try:
            while True:
                head = await self.reader.readexactly(2)
                size = struct.unpack(">H", head)[0]
                if size < 3:
                    break
                body = await self.reader.readexactly(size - 2)
                await self.dispatch(body)
        except (asyncio.IncompleteReadError, ConnectionError):
            pass
        except Exception:
            logsb.exception("server browser error")
        finally:
            try:
                self.writer.close()
            except Exception:
                pass

    async def dispatch(self, body):
        mtype = body[0]
        if mtype == 0:
            await self.on_list_request(body)
        elif mtype == 2:
            self.on_send_message(body)

    async def on_list_request(self, body):
        # [0][protocol=1][encoding=3][u32 version][target game\0][game\0][challenge 8][filter\0][keys\0][u32 options BE]
        pos = 3 + 4
        target_game, pos = _read_nts(body, pos)
        game, pos = _read_nts(body, pos)
        challenge = body[pos:pos + 8]
        pos += 8
        flt, pos = _read_nts(body, pos)
        fields, pos = _read_nts(body, pos)
        options = struct.unpack(">I", body[pos:pos + 4])[0] if len(body) >= pos + 4 else 0
        key_list = [k for k in fields.split("\\") if k]

        secret = self.server.config.games.get(game) or self.server.config.games.get(target_game)
        if not secret:
            logsb.info("SB: unknown game %r", game)
            return
        secret = secret.encode()

        # Crypt header: [len ^ 0xEC][random...][size ^ 0xEA][server random], then encrypted payload.
        prefix = secrets.token_bytes(2)
        server_random = secrets.token_bytes(14)
        header = bytes([len(prefix) ^ 0xEC]) + prefix + bytes([len(server_random) ^ 0xEA]) + server_random
        self.cipher = codecs.GOACipher(codecs.sb_mix_challenge(challenge, secret, server_random))

        client_ip = socket.inet_aton(self.peer[0])
        out = bytearray(client_ip + struct.pack(">H", 6500))
        if not (options & 2):  # NO_SERVER_LIST
            out.append(len(key_list))
            for k in key_list:
                out += b"\x00" + k.encode("latin-1") + b"\x00"   # keytype 0 = string
            out.append(0)  # no popular values
            for hs in self._matching(target_game, flt):
                out += self._encode_server(hs, key_list)
            out += b"\x00\xff\xff\xff\xff"                     # end marker (sbInvalidServerIp)
        self.writer.write(header + self.cipher.encrypt(bytes(out)))
        await self.writer.drain()

    def _matching(self, game, flt):
        out = []
        for hs in list(self.server.qr2_servers.values()):
            if hs.gamename != game or not hs.registered:
                continue
            try:
                if flt and not filter_eval(flt, hs.keys):
                    continue
            except Exception as e:
                logsb.debug("SB filter %r failed: %s", flt, e)
                continue
            out.append(hs)
        return out

    def _encode_server(self, hs, key_list):
        ip, port = hs.addr
        flags = HAS_KEYS_FLAG | NONSTANDARD_PORT_FLAG
        local_ip = hs.keys.get("localip0")
        local_port = hs.keys.get("localport")
        if local_ip:
            flags |= PRIVATE_IP_FLAG
        if local_port:
            flags |= NONSTANDARD_PRIVATE_PORT_FLAG
        flags |= CONNECT_NEGOTIATE_FLAG if hs.keys.get("natneg") == "1" else UNSOLICITED_UDP_FLAG
        out = bytearray([flags]) + socket.inet_aton(ip) + struct.pack(">H", port)
        if local_ip:
            out += socket.inet_aton(local_ip)
        if local_port:
            out += struct.pack(">H", int(local_port))
        for k in key_list:
            out += b"\xff" + hs.keys.get(k, "").encode("latin-1") + b"\x00"
        return bytes(out)

    def on_send_message(self, body):
        # [2][ip 4][port 2 BE][data...] -> forward to the host as a QR2 client message
        ip = socket.inet_ntoa(body[1:5])
        port = struct.unpack(">H", body[5:7])[0]
        data = body[7:]
        proto = getattr(self.server, "qr2_protocol", None)
        if proto and not proto.send_client_message((ip, port), data):
            logsb.debug("SB: message for unknown host %s:%d", ip, port)
