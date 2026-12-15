"""Peerchat (peerchat.gs.nintendowifi.net:6667): the IRC server the Wi-Fi Plaza lobby runs on.

Client side: src/chat/*.c. After "CRYPT des 1 <game>" the server answers ":s 705 * <out> <in>" and both
directions are encrypted (codecs.PeerchatCipher): the first key decrypts what the client sends, the
second encrypts what we send. On top of plain IRC, the lobby uses GameSpy's key commands:
SETCKEY / GETCKEY (per-user channel keys, 702/703), SETCHANKEY / GETCHANKEY (channel keys, 704),
UTM / ATM (raw messages), and USRIP (302).
"""

import asyncio
import logging
import secrets

from . import codecs

log = logging.getLogger("wfc.peerchat")

SERVER = "s"


class Channel:
    def __init__(self, name):
        self.name = name
        self.members = {}        # nick -> ChatClient
        self.modes = set()
        self.limit = 0
        self.password = ""
        self.topic = ""
        self.ops = set()
        self.chankeys = {}       # key -> value
        self.userkeys = {}       # nick -> {key: value}


class ChatServer:
    def __init__(self, server):
        self.server = server
        self.clients = {}        # nick (lower) -> ChatClient
        self.channels = {}       # name (lower) -> Channel

    def channel(self, name, create=False):
        ch = self.channels.get(name.lower())
        if ch is None and create:
            ch = self.channels[name.lower()] = Channel(name)
        return ch


def _parse(line):
    prefix = ""
    if line.startswith(":"):
        prefix, _, line = line[1:].partition(" ")
    trailing = None
    if " :" in line:
        line, trailing = line.split(" :", 1)
    parts = line.split()
    if trailing is not None:
        parts.append(trailing)
    if not parts:
        return None, []
    return parts[0].upper(), parts[1:]


def _keys_from(text):
    """'\\k1\\k2' -> ['k1', 'k2']; '\\k\\v\\k2\\v2' -> pairs via _pairs_from."""
    return [k for k in text.split("\\") if k != ""] if text else []


def _pairs_from(text):
    parts = text.split("\\")[1:] if text.startswith("\\") else text.split("\\")
    return {parts[i]: parts[i + 1] if i + 1 < len(parts) else "" for i in range(0, len(parts), 2)}


class ChatClient:
    def __init__(self, chat, reader, writer):
        self.chat = chat
        self.reader = reader
        self.writer = writer
        self.ip = (writer.get_extra_info("peername") or ("0.0.0.0", 0))[0]
        self.nick = None
        self.user = "X"
        self.registered = False
        self.rx = None   # cipher for what the client sends
        self.tx = None   # cipher for what we send
        self.channels = set()
        self.buf = b""

    @property
    def mask(self):
        return f"{self.nick}!{self.user}@*"

    def send_raw(self, line):
        data = (line + "\r\n").encode("latin-1", "replace")
        if self.tx:
            data = self.tx.crypt(data)
        try:
            self.writer.write(data)
        except Exception:
            pass

    def reply(self, code, *params):
        target = self.nick or "*"
        body = " ".join(params[:-1] + (":" + params[-1],)) if params else ""
        self.send_raw(f":{SERVER} {code} {target} {body}".rstrip())

    async def run(self):
        try:
            while True:
                data = await self.reader.read(4096)
                if not data:
                    break
                if self.rx:
                    data = self.rx.crypt(data)
                self.buf += data
                while b"\n" in self.buf:
                    line, self.buf = self.buf.split(b"\n", 1)
                    self.handle(line.rstrip(b"\r").decode("latin-1"))
                await self.writer.drain()
        except (ConnectionError, asyncio.IncompleteReadError):
            pass
        finally:
            self.quit("Connection closed")
            try:
                self.writer.close()
            except Exception:
                pass

    def handle(self, line):
        cmd, args = _parse(line)
        if not cmd:
            return
        fn = getattr(self, "cmd_" + cmd, None)
        if fn:
            try:
                fn(args)
            except Exception:
                log.exception("peerchat: %s failed", cmd)

    # --- connection -------------------------------------------------------------------------------
    def cmd_CRYPT(self, args):
        game = args[2] if len(args) >= 3 else ""
        key = self.chat.server.config.games.get(game)
        if not key:
            self.send_raw(f":{SERVER} 704 * :Unknown game")
            return
        out_key = secrets.token_hex(8)   # 16 chars: client->server
        in_key = secrets.token_hex(8)    # 16 chars: server->client
        self.send_raw(f":{SERVER} 705 * {out_key} {in_key}")
        self.rx = codecs.PeerchatCipher(out_key.encode(), key.encode())
        self.tx = codecs.PeerchatCipher(in_key.encode(), key.encode())

    def cmd_USRIP(self, args):
        self.send_raw(f":{SERVER} 302  :=+@{self.ip}")

    def cmd_NICK(self, args):
        if not args:
            return
        nick = args[0]
        other = self.chat.clients.get(nick.lower())
        if other and other is not self:
            self.reply("433", nick, "Nickname is already in use")
            return
        if self.nick:
            self.chat.clients.pop(self.nick.lower(), None)
            for name in self.channels:
                ch = self.chat.channel(name)
                if ch:
                    ch.members[nick] = ch.members.pop(self.nick, self)
                    for m in ch.members.values():
                        m.send_raw(f":{self.mask} NICK :{nick}")
        self.nick = nick
        self.chat.clients[nick.lower()] = self
        self._maybe_welcome()

    def cmd_USER(self, args):
        if args:
            self.user = args[0]
        self._maybe_welcome()

    def _maybe_welcome(self):
        if self.nick and self.user and not self.registered:
            self.registered = True
            self.reply("001", f"Welcome to the Matrix {self.nick}")
            self.reply("002", "Your host is s")
            self.reply("003", "This server was created by the WFC replacement")
            self.reply("004", "s 1.0 iq biklmnopqustvhe")
            self.reply("375", "- (M) Message of the day -")
            self.reply("376", "End of /MOTD command")

    def cmd_PING(self, args):
        self.send_raw(f":{SERVER} PONG {SERVER} :{args[0] if args else ''}")

    def cmd_PONG(self, args):
        pass

    def cmd_QUIT(self, args):
        self.quit(args[0] if args else "Quit")
        try:
            self.writer.close()
        except Exception:
            pass

    def quit(self, reason):
        if not self.nick:
            return
        for name in list(self.channels):
            ch = self.chat.channel(name)
            if ch:
                ch.members.pop(self.nick, None)
                ch.userkeys.pop(self.nick, None)
                ch.ops.discard(self.nick)
                for m in ch.members.values():
                    m.send_raw(f":{self.mask} QUIT :{reason}")
                if not ch.members:
                    self.chat.channels.pop(name.lower(), None)
        self.channels.clear()
        if self.chat.clients.get(self.nick.lower()) is self:
            del self.chat.clients[self.nick.lower()]
        self.nick = None

    # --- channels ---------------------------------------------------------------------------------
    def cmd_JOIN(self, args):
        if not args:
            return
        names = args[0].split(",")
        passwords = args[1].split(",") if len(args) > 1 else []
        for i, name in enumerate(names):
            ch = self.chat.channel(name, create=True)
            if self.nick in ch.members:
                continue
            if ch.limit and len(ch.members) >= ch.limit:
                self.reply("471", name, "Cannot join channel (+l)")
                continue
            if ch.password and (i >= len(passwords) or passwords[i] != ch.password):
                self.reply("475", name, "Cannot join channel (+k)")
                continue
            first = not ch.members
            ch.members[self.nick] = self
            if first:
                ch.ops.add(self.nick)
            self.channels.add(ch.name)
            for m in ch.members.values():
                m.send_raw(f":{self.mask} JOIN :{ch.name}")
            if ch.topic:
                self.reply("332", ch.name, ch.topic)
            names_list = " ".join(("@" if n in ch.ops else "") + n for n in ch.members)
            self.reply("353", "=", ch.name, names_list)
            self.reply("366", ch.name, "End of NAMES list")

    def cmd_PART(self, args):
        if not args:
            return
        ch = self.chat.channel(args[0])
        if not ch or self.nick not in ch.members:
            return
        reason = args[1] if len(args) > 1 else ""
        for m in ch.members.values():
            m.send_raw(f":{self.mask} PART {ch.name} :{reason}")
        ch.members.pop(self.nick, None)
        ch.userkeys.pop(self.nick, None)
        ch.ops.discard(self.nick)
        self.channels.discard(ch.name)
        if not ch.members:
            self.chat.channels.pop(ch.name.lower(), None)

    def cmd_MODE(self, args):
        if not args:
            return
        ch = self.chat.channel(args[0])
        if not ch:
            if args[0].startswith("#"):
                self.reply("403", args[0], "No such channel")
            return
        if len(args) == 1:
            modes = "+" + "".join(sorted(ch.modes)) + ("l" if ch.limit else "")
            extra = [str(ch.limit)] if ch.limit else []
            self.reply("324", ch.name, modes, *extra) if extra else self.reply("324", ch.name, modes)
            return
        change = args[1]
        params = args[2:]
        adding = True
        for c in change:
            if c == "+":
                adding = True
            elif c == "-":
                adding = False
            elif c == "l":
                ch.limit = int(params.pop(0)) if adding and params else 0
            elif c == "k":
                ch.password = params.pop(0) if adding and params else ""
            elif c in "ov":
                if params:
                    target = params.pop(0)
                    (ch.ops.add if adding else ch.ops.discard)(target) if c == "o" else None
            else:
                (ch.modes.add if adding else ch.modes.discard)(c)
        for m in ch.members.values():
            m.send_raw(f":{self.mask} MODE {ch.name} {' '.join(args[1:])}")

    def cmd_TOPIC(self, args):
        if not args:
            return
        ch = self.chat.channel(args[0])
        if not ch:
            return
        if len(args) == 1:
            if ch.topic:
                self.reply("332", ch.name, ch.topic)
            else:
                self.reply("331", ch.name, "No topic is set")
            return
        ch.topic = args[1]
        for m in ch.members.values():
            m.send_raw(f":{self.mask} TOPIC {ch.name} :{ch.topic}")

    def cmd_NAMES(self, args):
        ch = self.chat.channel(args[0]) if args else None
        if ch:
            self.reply("353", "=", ch.name, " ".join(("@" if n in ch.ops else "") + n for n in ch.members))
        self.reply("366", args[0] if args else "*", "End of NAMES list")

    def cmd_WHO(self, args):
        target = args[0] if args else "*"
        ch = self.chat.channel(target)
        members = ch.members.values() if ch else ([self.chat.clients[target.lower()]]
                                                 if target.lower() in self.chat.clients else [])
        for m in members:
            self.reply("352", ch.name if ch else "*", m.user, "*", SERVER, m.nick, "H", "0 " + m.user)
        self.reply("315", target, "End of WHO list")

    def cmd_LIST(self, args):
        self.reply("321", "Channel", "Users Name")
        for ch in self.chat.channels.values():
            self.reply("322", ch.name, str(len(ch.members)), ch.topic)
        self.reply("323", "End of /LIST")

    # --- messages ---------------------------------------------------------------------------------
    def _deliver(self, verb, args):
        if len(args) < 2:
            return
        target, text = args[0], args[1]
        line = f":{self.mask} {verb} {target} :{text}"
        ch = self.chat.channel(target)
        if ch:
            for n, m in ch.members.items():
                if m is not self:
                    m.send_raw(line)
            return
        other = self.chat.clients.get(target.lower())
        if other:
            other.send_raw(line)
        else:
            self.reply("401", target, "No such nick/channel")

    def cmd_PRIVMSG(self, args):
        self._deliver("PRIVMSG", args)

    def cmd_NOTICE(self, args):
        self._deliver("NOTICE", args)

    def cmd_UTM(self, args):
        self._deliver("UTM", args)

    def cmd_ATM(self, args):
        self._deliver("ATM", args)

    # --- GameSpy key commands ---------------------------------------------------------------------
    def cmd_SETCKEY(self, args):
        # SETCKEY <channel> <nick> :\k\v\k\v
        if len(args) < 3:
            return
        ch = self.chat.channel(args[0])
        if not ch:
            return
        nick = args[1]
        pairs = _pairs_from(args[2])
        ch.userkeys.setdefault(nick, {}).update(pairs)
        bcast = {k: v for k, v in pairs.items() if k.startswith("b_")}
        if bcast:
            text = "".join(f"\\{k}\\{v}" for k, v in bcast.items())
            for m in ch.members.values():
                m.send_raw(f":{SERVER} 702 {m.nick} {ch.name} {nick} BCAST :{text}")

    def cmd_GETCKEY(self, args):
        # GETCKEY <channel> <nick|*> <cookie> 0 :\k1\k2
        if len(args) < 5:
            return
        ch = self.chat.channel(args[0])
        target, cookie, wanted = args[1], args[2], _keys_from(args[4])
        if ch:
            nicks = list(ch.members) if target == "*" else [target]
            for n in nicks:
                keys = ch.userkeys.get(n, {})
                text = "".join(f"\\{keys.get(k, '')}" for k in wanted)
                self.reply("702", ch.name, n, cookie, text)
        self.reply("703", args[0], cookie, "End of GETCKEY")

    def cmd_SETCHANKEY(self, args):
        # SETCHANKEY <channel> :\k\v
        if len(args) < 2:
            return
        ch = self.chat.channel(args[0])
        if not ch:
            return
        pairs = _pairs_from(args[1])
        ch.chankeys.update(pairs)
        bcast = {k: v for k, v in pairs.items() if k.startswith("b_")}
        if bcast:
            text = "".join(f"\\{k}\\{v}" for k, v in bcast.items())
            for m in ch.members.values():
                m.send_raw(f":{SERVER} 704 {m.nick} {ch.name} BCAST :{text}")

    def cmd_GETCHANKEY(self, args):
        # GETCHANKEY <channel> <cookie> 0 :\k1\k2
        if len(args) < 4:
            return
        ch = self.chat.channel(args[0])
        cookie = args[1]
        wanted = _keys_from(args[3])
        if not ch:
            self.reply("403", args[0], "No such channel")
            return
        if wanted:
            text = "".join(f"\\{k}\\{ch.chankeys.get(k, '')}" for k in wanted)
        else:
            text = "".join(f"\\{k}\\{v}" for k, v in ch.chankeys.items())
        self.reply("704", ch.name, cookie, text)
