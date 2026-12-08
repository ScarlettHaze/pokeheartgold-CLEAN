#!/usr/bin/env python3
"""Write a copy of a data file with the changes that settings in include/expansion_config.h make to it.

    expansion_overrides.py gmm|csv CPP SETTINGS_DIR IN OVERRIDES_JSON OUT

OVERRIDES_JSON (files/expansion_overrides.json) maps a file's name without its extension (as "msg_0040" or
"item_data") to a list of entries, each with "if": a setting. An entry applies when that setting, read from
expansion_config.h with the C preprocessor CPP, isn't 0. With every setting at its retail value no entry applies,
and OUT is IN unchanged.

gmm entries have "id" and "text": the row's English text is replaced and the row marked used. A row that doesn't
exist yet is added, if it's the next one.
csv entries have "row" (the first column) and "set": a map from column names to new values, or "add": the cells of a
row to add at the end.
"""
import csv
import io
import json
import os
import re
import subprocess
import sys
from xml.sax.saxutils import escape


def read_setting(cpp, settings_dir, name):
    src = '#include "expansion_config.h"\n%s\n' % name
    out = subprocess.run([cpp, '-P', '-I', settings_dir, '-'], input=src, capture_output=True, text=True, check=True)
    value = out.stdout.strip()
    try:
        return int(eval(value.replace('&&', ' and ').replace('||', ' or ').replace('!', ' not '), {}, {}))
    except Exception:
        sys.exit('expansion_overrides.py: %s is not a number: %r' % (name, value))


def apply_gmm(gmm, entry, path):
    row = re.search(r'<row id="%s"[^>]*>.*?</row>' % re.escape(entry['id']), gmm, re.S)
    if row:
        new = re.sub(r'(<attribute name="window_context_name">)[^<]*(</attribute>)', r'\g<1>used\g<2>', row.group(0))
        new = re.sub(r'(<language name="English">).*?(</language>)',
                     lambda m: m.group(1) + escape(entry['text']) + m.group(2), new, flags=re.S)
        return gmm[:row.start()] + new + gmm[row.end():]
    # A new row must come right after the last one.
    last = list(re.finditer(r'<row id="[^"]*" index="(\d+)">.*?</row>', gmm, re.S))[-1]
    index = int(entry['id'].rsplit('_', 1)[1])
    if index != int(last.group(1)) + 1:
        sys.exit('expansion_overrides.py: %s is neither in %s nor the next row' % (entry['id'], path))
    indent = gmm[gmm.rfind('\n', 0, last.start()) + 1:last.start()]
    eol = '\r\n' if '\r\n' in last.group(0) else '\n'
    new = (eol + indent + '<row id="%s" index="%d">' % (entry['id'], index) + eol
           + indent + '\t<attribute name="window_context_name">used</attribute>' + eol
           + indent + '\t<language name="English">%s</language>' % escape(entry['text']) + eol
           + indent + '</row>')
    return gmm[:last.end()] + new + gmm[last.end():]


def apply_csv(text, entry, path):
    lines = text.splitlines(keepends=True)
    if 'add' in entry:
        eol = lines[0][len(lines[0].rstrip('\r\n')):]
        if not text.endswith(eol):
            text += eol
        out = io.StringIO()
        csv.writer(out, lineterminator=eol).writerow(entry['add'])
        return text + out.getvalue()
    header = next(csv.reader([lines[0]]))
    for i, line in enumerate(lines):
        cells = next(csv.reader([line]))
        if cells and cells[0] == entry['row']:
            for column, value in entry['set'].items():
                if column not in header:
                    sys.exit('expansion_overrides.py: no column %s in %s' % (column, path))
                cells[header.index(column)] = value
            out = io.StringIO()
            csv.writer(out, lineterminator=line[len(line.rstrip('\r\n')):]).writerow(cells)
            lines[i] = out.getvalue()
            return ''.join(lines)
    sys.exit('expansion_overrides.py: no row %s in %s' % (entry['row'], path))


def main():
    mode, cpp, settings_dir, path_in, overrides_json, path_out = sys.argv[1:]
    name = os.path.basename(path_in).split('.')[0]
    text = open(path_in, encoding='utf-8', newline='').read()
    for entry in json.load(open(overrides_json, encoding='utf-8')).get(name, []):
        if read_setting(cpp, settings_dir, entry['if']):
            text = (apply_gmm if mode == 'gmm' else apply_csv)(text, entry, path_in)
    os.makedirs(os.path.dirname(path_out) or '.', exist_ok=True)
    open(path_out, 'w', encoding='utf-8', newline='').write(text)


if __name__ == '__main__':
    main()
