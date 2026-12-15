"""A small asyncio HTTP/1.0-1.1 server (standard library only).

The DS's HTTP client (lib/NitroDWC/src/http_*.c, GHTTP) sends simple requests and reads until the
connection closes or Content-Length is reached, so one request per connection is enough.
"""

import asyncio
import email.utils
import logging
import urllib.parse

log = logging.getLogger("wfc.httpd")

REASONS = {200: "OK", 204: "No Content", 301: "Moved Permanently", 302: "Found", 400: "Bad Request",
           401: "Unauthorized", 403: "Forbidden", 404: "Not Found", 405: "Method Not Allowed",
           413: "Payload Too Large", 500: "Internal Server Error"}


class Request:
    def __init__(self, method, target, version, headers, body, remote):
        self.method = method
        self.target = target
        self.version = version
        self.headers = headers          # lower-case names
        self.body = body
        self.remote = remote
        parsed = urllib.parse.urlsplit(target)
        self.path = parsed.path or "/"
        self.query_string = parsed.query
        # keep_blank_values: "?pid=1&hash=&data=" must keep data
        self.query = dict(urllib.parse.parse_qsl(parsed.query, keep_blank_values=True))

    @property
    def host(self):
        return self.headers.get("host", "").split(":")[0].lower()

    def form(self):
        return dict(urllib.parse.parse_qsl(self.body.decode("latin-1"), keep_blank_values=True))


class Response:
    def __init__(self, body=b"", status=200, headers=None, content_type="text/plain"):
        if isinstance(body, str):
            body = body.encode("utf-8")
        self.body = body
        self.status = status
        self.headers = {"Content-Type": content_type}
        if headers:
            self.headers.update(headers)

    def encode(self):
        lines = [f"HTTP/1.1 {self.status} {REASONS.get(self.status, 'OK')}"]
        headers = dict(self.headers)
        headers.setdefault("Date", email.utils.formatdate(usegmt=True))
        headers["Content-Length"] = str(len(self.body))
        headers["Connection"] = "close"
        for k, v in headers.items():
            lines.append(f"{k}: {v}")
        return ("\r\n".join(lines) + "\r\n\r\n").encode("latin-1") + self.body


def json_response(obj, status=200):
    import json
    return Response(json.dumps(obj, default=str), status=status, content_type="application/json")


async def _read_request(reader, max_body):
    head = await reader.readuntil(b"\r\n\r\n")
    text = head.decode("latin-1")
    request_line, *header_lines = text.split("\r\n")
    parts = request_line.split(" ")
    if len(parts) < 2:
        raise ValueError("bad request line")
    method, target = parts[0], parts[1]
    version = parts[2] if len(parts) > 2 else "HTTP/1.0"
    headers = {}
    for line in header_lines:
        if ":" in line:
            k, v = line.split(":", 1)
            headers[k.strip().lower()] = v.strip()
    length = int(headers.get("content-length", "0") or 0)
    if length > max_body:
        raise OverflowError
    body = await reader.readexactly(length) if length else b""
    return method, target, version, headers, body


async def serve(handler, host, port, ssl=None, max_body=4 << 20, name="http"):
    async def on_client(reader, writer):
        peer = writer.get_extra_info("peername") or ("?", 0)
        try:
            try:
                method, target, version, headers, body = await asyncio.wait_for(
                    _read_request(reader, max_body), timeout=30)
            except OverflowError:
                writer.write(Response("too large", 413).encode())
                return
            req = Request(method, target, version, headers, body, peer[0])
            try:
                resp = await handler(req)
            except Exception:
                log.exception("%s: handler error for %s %s", name, method, target)
                resp = Response("internal error", 500)
            writer.write(resp.encode())
            await writer.drain()
        except (asyncio.IncompleteReadError, asyncio.TimeoutError, ConnectionError, asyncio.LimitOverrunError):
            pass
        except ValueError:
            writer.write(Response("bad request", 400).encode())
        finally:
            try:
                writer.close()
            except Exception:
                pass

    return await asyncio.start_server(on_client, host, port, ssl=ssl, limit=1 << 16)
