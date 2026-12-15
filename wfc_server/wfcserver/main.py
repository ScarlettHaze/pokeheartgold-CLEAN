"""Starts every service on one asyncio loop."""

import argparse
import asyncio
import logging

from . import config as config_module
from . import gamedata
from . import tls
from .admin import AdminService
from .db import Database
from .dns import DnsProtocol
from .gamespy import GpcmSession, GpspSession
from .global_terminal import GlobalTerminal
from .http_service import HttpService
from .httpd import serve as serve_http
from .master import QR2Protocol, ServerBrowserSession, prune_loop as qr2_prune
from .natneg import NatNegProtocol, prune_loop as natneg_prune
from .peerchat import ChatClient, ChatServer
from .state import Server

log = logging.getLogger("wfc")


async def _tcp(server, name, port, factory):
    """factory(reader, writer) -> coroutine that serves one connection."""
    async def on_client(reader, writer):
        try:
            await factory(reader, writer)
        except Exception:
            log.exception("%s: connection failed", name)
            writer.close()
    return await _listen(server, name, port, lambda: asyncio.start_server(on_client, server.config.bind, port))


async def _udp(server, name, port, protocol_factory, bind=None):
    loop = asyncio.get_running_loop()
    bind = bind or server.config.bind
    return await _listen(server, name, port, lambda: loop.create_datagram_endpoint(
        protocol_factory, local_addr=(bind, port)), bind=bind)


async def _listen(server, name, port, start, bind=None):
    if not port:
        server.listeners[name] = "off"
        return None
    try:
        result = await start()
    except OSError as e:
        server.listeners[name] = f"error: {e.strerror or e}"
        log.error("%s: cannot listen on port %d: %s", name, port, e.strerror or e)
        if name == "dns" and port == 53:
            log.error("dns: something else owns port 53 (often systemd-resolved). Either free it, or set "
                      "\"dns_bind\" to this machine's LAN IP in config.json. See the README.")
        return None
    server.listeners[name] = f"{bind or server.config.bind}:{port}"
    server.handles.append(result[0] if isinstance(result, tuple) else result)
    log.info("%s listening on port %d", name, port)
    return result


async def run(cfg):
    db = Database(cfg.database)
    server = Server(cfg, db)
    logging.getLogger().addHandler(server.logbuffer)
    gamedata.load()

    http = HttpService(server)
    admin = AdminService(server)
    gterm = GlobalTerminal(server)
    server.peerchat = ChatServer(server)

    await _listen(server, "http", cfg.http_port, lambda: serve_http(http.handle, cfg.bind, cfg.http_port, name="http"))
    try:
        ctx = tls.build_context(cfg)
    except Exception as e:
        ctx = None
        server.listeners["https"] = f"error: {e}"
        log.error("HTTPS disabled: %s", e)
    if ctx is not None:
        await _listen(server, "https", cfg.https_port,
                      lambda: serve_http(http.handle, cfg.bind, cfg.https_port, ssl=ctx, name="https"))
    await _listen(server, "admin", cfg.admin_port, lambda: serve_http(admin.handle, cfg.bind, cfg.admin_port,
                                                                     max_body=32 << 20, name="admin"))

    await _tcp(server, "gpcm", cfg.gpcm_port, lambda r, w: GpcmSession(server, r, w).run())
    await _tcp(server, "gpsp", cfg.gpsp_port, lambda r, w: GpspSession(server, r, w).run())
    await _tcp(server, "serverbrowser", cfg.sb_port, lambda r, w: ServerBrowserSession(server, r, w).run())
    await _tcp(server, "peerchat", cfg.peerchat_port, lambda r, w: ChatClient(server.peerchat, r, w).run())
    await _tcp(server, "global_terminal", cfg.global_terminal_port, gterm.handle)

    await _udp(server, "qr2", cfg.qr2_port, lambda: QR2Protocol(server))
    await _udp(server, "natneg", cfg.natneg_port, lambda: NatNegProtocol(server))
    await _udp(server, "dns", cfg.dns_port, lambda: DnsProtocol(server), bind=cfg.get("dns_bind") or None)

    log.info("WFC server ready at %s (panel: http://%s:%d/)", cfg.public_ip, cfg.public_ip, cfg.admin_port)
    try:
        await asyncio.gather(qr2_prune(server), natneg_prune(server))
    finally:
        for h in server.handles:
            h.close()
        logging.getLogger().removeHandler(server.logbuffer)
        db.conn.close()


def main(argv=None):
    parser = argparse.ArgumentParser(prog="wfcserver", description="Nintendo WFC replacement server")
    parser.add_argument("-c", "--config", default="config.json", help="JSON config file (default: config.json)")
    parser.add_argument("--public-ip", help="address the DS should connect to (overrides config)")
    parser.add_argument("--no-dns", action="store_true", help="don't run the DNS server")
    parser.add_argument("--debug", action="store_true")
    args = parser.parse_args(argv)

    cfg = config_module.load(args.config)
    if args.public_ip:
        cfg["public_ip"] = args.public_ip
    if args.no_dns:
        cfg["dns_port"] = 0
    logging.basicConfig(level=logging.DEBUG if args.debug else getattr(logging, str(cfg.log_level).upper(), logging.INFO),
                        format="%(asctime)s %(levelname)-7s %(name)-14s %(message)s")
    if cfg.admin_password == "change-me":
        log.warning("admin_password is still 'change-me': set it in %s", args.config)
    try:
        asyncio.run(run(cfg))
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
