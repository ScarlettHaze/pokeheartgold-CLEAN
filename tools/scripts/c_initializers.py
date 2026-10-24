"""Read the data out of C array initializers, as hg-engine writes them:

    const struct X Table[] = {
        [SPECIES_FOO] = { .a = 1, .b = { TYPE_GRASS, TYPE_GRASS }, .name = "Foo" },
    };

read_table(text, name) returns the initializer of the array called name: a dict for designated entries
([KEY] = ... or .field = ...), a list for positional ones. Strings become str (adjacent literals joined), numbers
int, anything else (identifiers, expressions such as A | B) the stripped source text.
"""
import re

_TOKEN = re.compile(r'\s+|//[^\n]*|/\*.*?\*/|"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|[{}\[\],=]|[^\s{}\[\],="\']+', re.S)


def _tokens(text):
    for m in _TOKEN.finditer(text):
        tok = m.group(0)
        if tok.isspace() or tok.startswith('//') or tok.startswith('/*'):
            continue
        yield tok


class _Parser:
    def __init__(self, tokens):
        self.toks = list(tokens)
        self.i = 0

    def peek(self, k=0):
        return self.toks[self.i + k] if self.i + k < len(self.toks) else None

    def next(self):
        tok = self.toks[self.i]
        self.i += 1
        return tok

    def expect(self, tok):
        got = self.next()
        if got != tok:
            raise ValueError('expected %r, got %r near token %d' % (tok, got, self.i))

    def value(self):
        if self.peek() == '{':
            return self.braced()
        parts = []
        depth = 0
        while True:
            tok = self.peek()
            if tok is None or (depth == 0 and tok in (',', '}')):
                break
            depth += tok.count('(') - tok.count(')')
            parts.append(self.next())
        if parts and all(p.startswith('"') for p in parts):
            return ''.join(p[1:-1] for p in parts)
        text = ' '.join(parts)
        try:
            return int(text, 0)
        except ValueError:
            return text

    def braced(self):
        self.expect('{')
        named = {}
        positional = []
        while self.peek() != '}':
            if self.peek() == '[':
                self.next()
                key = []
                while self.peek() != ']':
                    key.append(self.next())
                self.next()
                self.expect('=')
                named[' '.join(key)] = self.value()
            elif self.peek() and self.peek().startswith('.') and self.peek(1) == '=':
                key = self.next()[1:]
                self.next()
                named[key] = self.value()
            else:
                positional.append(self.value())
            if self.peek() == ',':
                self.next()
        self.next()
        if named and positional:
            raise ValueError('mixed designated and positional initializers near token %d' % self.i)
        return named if named else positional


def read_table(text, name):
    m = re.search(r'\b%s\s*(\[[^\]]*\])*\s*=\s*' % re.escape(name), text)
    if not m:
        raise KeyError(name)
    parser = _Parser(_tokens(text[m.end():]))
    return parser.braced()
