"""Evaluates the SQL-like filter strings DWC sends to the server browser, e.g.
    dwc_mver = 90 and dwc_pid != 12345 and maxplayers = 2 and numplayers < 2 and (dwc_mtype = 0)
Supports: and/or/not, parentheses, = == != <> < > <= >=, 'like' with % wildcards, numbers, quoted strings,
and identifiers (looked up in the host's QR2 keys; unknown keys are empty strings).
"""

import re

_TOKEN = re.compile(r"""\s*(?:
    (?P<num>-?\d+)
  | (?P<str>'[^']*'|"[^"]*")
  | (?P<op><>|!=|==|<=|>=|=|<|>|\(|\))
  | (?P<word>[A-Za-z_][A-Za-z0-9_]*)
)""", re.X)


def _tokenize(text):
    pos, out = 0, []
    text = text.strip()
    while pos < len(text):
        m = _TOKEN.match(text, pos)
        if not m or m.end() == pos:
            raise ValueError(f"bad filter near {text[pos:pos + 10]!r}")
        pos = m.end()
        kind = m.lastgroup
        val = m.group(kind)
        if kind == "word" and val.lower() in ("and", "or", "not", "like"):
            out.append(("kw", val.lower()))
        else:
            out.append((kind, val))
    return out


class _Parser:
    def __init__(self, tokens, keys):
        self.t, self.i, self.keys = tokens, 0, keys

    def peek(self):
        return self.t[self.i] if self.i < len(self.t) else (None, None)

    def take(self):
        tok = self.peek()
        self.i += 1
        return tok

    def parse(self):
        v = self.or_()
        if self.i != len(self.t):
            raise ValueError("trailing tokens in filter")
        return v

    def or_(self):
        v = self.and_()
        while self.peek() == ("kw", "or"):
            self.take()
            r = self.and_()
            v = v or r
        return v

    def and_(self):
        v = self.not_()
        while self.peek() == ("kw", "and"):
            self.take()
            r = self.not_()
            v = v and r
        return v

    def not_(self):
        if self.peek() == ("kw", "not"):
            self.take()
            return not self.not_()
        return self.cmp()

    def value(self):
        kind, val = self.take()
        if kind == "num":
            return int(val)
        if kind == "str":
            return val[1:-1]
        if kind == "word":
            return self.keys.get(val, "")
        if (kind, val) == ("op", "("):
            v = self.or_()
            if self.take() != ("op", ")"):
                raise ValueError("missing )")
            return v
        raise ValueError(f"unexpected {val!r}")

    def cmp(self):
        left = self.value()
        kind, op = self.peek()
        if kind == "op" and op in ("=", "==", "!=", "<>", "<", ">", "<=", ">="):
            self.take()
            right = self.value()
            return _compare(left, op, right)
        if (kind, op) == ("kw", "like"):
            self.take()
            pattern = str(self.value())
            rx = "^" + re.escape(pattern).replace("%", ".*").replace("_", ".") + "$"
            return re.match(rx, str(left)) is not None
        return bool(left) and left not in ("0", 0)


def _compare(a, op, b):
    # Compare numerically when both sides look like integers (QR2 values are strings).
    def num(x):
        try:
            return int(x)
        except (TypeError, ValueError):
            return None
    na, nb = num(a), num(b)
    if na is not None and nb is not None:
        a, b = na, nb
    else:
        a, b = str(a), str(b)
    return {"=": a == b, "==": a == b, "!=": a != b, "<>": a != b,
            "<": a < b, ">": a > b, "<=": a <= b, ">=": a >= b}[op]


def evaluate(text, keys):
    if not text or not text.strip():
        return True
    return bool(_Parser(_tokenize(text), keys).parse())
