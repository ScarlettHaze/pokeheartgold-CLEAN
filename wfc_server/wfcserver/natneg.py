"""NAT negotiation (natneg1/natneg2.gs.nintendowifi.net, UDP 27901). Client side: lib/NitroDWC/src/nat_negotiate.c.

Both peers send INIT packets (portType 0 = game socket, 1 = natneg1, 2 = natneg2) with the same cookie and
clientIndex 0 / 1. The server acks each INIT; once it has both peers, it sends each a CONNECT packet with the
other's public address. They then ping each other directly.
"""

import asyncio
import logging
import socket
import struct
import time

log = logging.getLogger("wfc.natneg")

MAGIC = b"\xfd\xfc\x1e\x66\x6a\xb2"
NN_INIT, NN_INITACK, NN_ERTTEST, NN_ERTACK = 0, 1, 2, 3
NN_CONNECT, NN_CONNECT_ACK, NN_CONNECT_PING = 5, 6, 7
NN_ADDRESS_CHECK, NN_ADDRESS_REPLY = 10, 11
NN_REPORT, NN_REPORT_ACK = 13, 14


class Negotiation:
    def __init__(self, cookie):
        self.cookie = cookie
        self.clients = {}        # clientIndex -> {portType: addr, "use_game": bool}
        self.connected = False
        self.created = time.time()


class NatNegProtocol(asyncio.DatagramProtocol):
    def __init__(self, server):
        self.server = server
        self.transport = None

    def connection_made(self, transport):
        self.transport = transport

    def datagram_received(self, data, addr):
        if len(data) < 12 or data[:6] != MAGIC:
            return
        version, ptype = data[6], data[7]
        cookie = struct.unpack(">I", data[8:12])[0]
        if ptype == NN_INIT and len(data) >= 21:
            self.on_init(data, addr, version, cookie)
        elif ptype == NN_ADDRESS_CHECK:
            reply = bytearray(data[:21].ljust(21, b"\x00"))
            reply[7] = NN_ADDRESS_REPLY
            reply[15:19] = socket.inet_aton(addr[0])
            reply[19:21] = struct.pack(">H", addr[1])
            self.transport.sendto(bytes(reply), addr)
        elif ptype == NN_REPORT:
            reply = bytearray(data[:21].ljust(21, b"\x00"))
            reply[7] = NN_REPORT_ACK
            self.transport.sendto(bytes(reply), addr)
        elif ptype == NN_CONNECT_ACK:
            pass

    def on_init(self, data, addr, version, cookie):
        port_type, client_index, use_game = data[12], data[13], data[14]
        # INITACK: magic, version, type, cookie, portType, clientIndex (21 bytes; NatAckPacket)
        ack = bytearray(MAGIC + bytes([version, NN_INITACK]) + data[8:12] + bytes([port_type, client_index]))
        ack = bytes(ack.ljust(21, b"\x00"))
        self.transport.sendto(ack, addr)

        neg = self.server.natneg.get(cookie)
        if neg is None:
            neg = self.server.natneg[cookie] = Negotiation(cookie)
        client = neg.clients.setdefault(client_index, {"use_game": bool(use_game)})
        client[port_type] = addr
        client["version"] = version

        if neg.connected or len(neg.clients) < 2:
            return
        a, b = neg.clients.get(0), neg.clients.get(1)
        if not a or not b:
            return
        # Need the address each peer will talk from: the game socket (0) if used, else natneg1 (1).
        a_pub = a.get(0) if a["use_game"] else a.get(1)
        b_pub = b.get(0) if b["use_game"] else b.get(1)
        a_dst, b_dst = a.get(1), b.get(1)
        if not (a_pub and b_pub and a_dst and b_dst):
            return
        neg.connected = True
        self._send_connect(a_dst, version, cookie, b_pub)
        self._send_connect(b_dst, version, cookie, a_pub)
        log.info("natneg: cookie %08x connected %s:%d <-> %s:%d", cookie, *a_pub, *b_pub)

    def _send_connect(self, dst, version, cookie, remote):
        pkt = (MAGIC + bytes([version, NN_CONNECT]) + struct.pack(">I", cookie)
               + socket.inet_aton(remote[0]) + struct.pack(">H", remote[1]) + b"\x42\x00")
        self.transport.sendto(pkt, dst)


async def prune_loop(server):
    while True:
        await asyncio.sleep(30)
        cutoff = time.time() - 60
        for c in [c for c, n in server.natneg.items() if n.created < cutoff]:
            server.natneg.pop(c, None)
