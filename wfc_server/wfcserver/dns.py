"""A small DNS server: answers the WFC hosts with this server's address and forwards everything else.

Point the DS's primary DNS (Wi-Fi settings -> Connection -> Auto-obtain DNS: No) at this machine.
"""

import asyncio
import logging
import socket
import struct

log = logging.getLogger("wfc.dns")


def _read_name(data, pos):
    labels = []
    jumps = 0
    end = None
    while True:
        if pos >= len(data):
            raise ValueError("truncated name")
        n = data[pos]
        if n & 0xC0 == 0xC0:
            if end is None:
                end = pos + 2
            pos = ((n & 0x3F) << 8) | data[pos + 1]
            jumps += 1
            if jumps > 16:
                raise ValueError("pointer loop")
            continue
        pos += 1
        if n == 0:
            break
        labels.append(data[pos:pos + n].decode("ascii", "replace"))
        pos += n
    return ".".join(labels).lower(), end if end is not None else pos


class DnsProtocol(asyncio.DatagramProtocol):
    def __init__(self, server):
        self.server = server
        cfg = server.config
        self.answer_ip = socket.inet_aton(cfg.public_ip)
        self.suffixes = [s.lower().strip(".") for s in cfg.dns_redirect]
        self.upstream = (cfg.dns_upstream, 53)
        self.transport = None

    def connection_made(self, transport):
        self.transport = transport

    def redirected(self, name):
        return any(name == s or name.endswith("." + s) for s in self.suffixes)

    def datagram_received(self, data, addr):
        try:
            if len(data) < 12:
                return
            ident, flags, qdcount = struct.unpack_from(">HHH", data, 0)
            if flags & 0x8000 or qdcount < 1:
                return
            name, pos = _read_name(data, 12)
            qtype, qclass = struct.unpack_from(">HH", data, pos)
        except (ValueError, struct.error):
            return
        if self.redirected(name):
            self.server.stats["dns_redirect"] += 1
            log.debug("%s asks %s -> %s", addr[0], name, self.server.config.public_ip)
            question = data[12:pos + 4]
            rd = flags & 0x0100
            if qtype in (1, 255):  # A / ANY
                header = struct.pack(">HHHHHH", ident, 0x8400 | rd | 0x0080, 1, 1, 0, 0)
                answer = b"\xc0\x0c" + struct.pack(">HHIH", 1, 1, 60, 4) + self.answer_ip
            else:  # no AAAA etc.: answer empty so the DS falls back to A
                header = struct.pack(">HHHHHH", ident, 0x8400 | rd | 0x0080, 1, 0, 0, 0)
                answer = b""
            self.transport.sendto(header + question + answer, addr)
            return
        self.server.stats["dns_forward"] += 1
        asyncio.ensure_future(self.forward(data, addr))

    async def forward(self, data, addr):
        loop = asyncio.get_running_loop()
        fut = loop.create_future()

        class Fwd(asyncio.DatagramProtocol):
            def datagram_received(self, reply, _):
                if not fut.done():
                    fut.set_result(reply)

            def error_received(self, exc):
                if not fut.done():
                    fut.set_exception(exc)

        transport = None
        try:
            transport, _ = await loop.create_datagram_endpoint(Fwd, remote_addr=self.upstream)
            transport.sendto(data)
            reply = await asyncio.wait_for(fut, 4)
            self.transport.sendto(reply, addr)
        except (asyncio.TimeoutError, OSError) as e:
            log.debug("forward of query from %s failed: %s", addr[0], e)
        finally:
            if transport:
                transport.close()
