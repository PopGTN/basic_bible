#!/usr/bin/env python3
"""Builds assets/strongs/strongs_lexicon.json.gz from the OpenScriptures e-texts.

    git clone --depth 1 https://github.com/openscriptures/strongs /tmp/strongs
    python3 tool/strongs/build_strongs_lexicon.py /tmp/strongs

Only Strong's own text is kept (word, transliteration, pronunciation,
derivation, definition, KJV renderings); the BDB glosses in the Hebrew XML are
left out. Entries are keyed H1..H8674 / G1..G5624 (no zero padding), with
{H433}-style markers where the text refers to another entry.
Keys: w word, t transliteration, p pronunciation, m part of speech (Hebrew),
d derivation, x definition, k KJV renderings.
"""
import gzip
import html
import json
import re
import sys
from pathlib import Path

src = Path(sys.argv[1] if len(sys.argv) > 1 else '/tmp/strongs')
out_path = Path(__file__).resolve().parents[2] / 'assets/strongs/strongs_lexicon.json.gz'
out = {}


def hebrew_text(t):
    t = re.sub(r'<w\b[^>]*?\bsrc="(\d+)"[^>]*?/>', lambda m: '{H%d}' % int(m.group(1)), t)
    t = re.sub(r'<w\b[^>]*?>(.*?)</w>', r'\1', t)
    t = re.sub(r'<[^>]+>', '', t)
    return re.sub(r'\s+', ' ', html.unescape(t)).strip()


def greek_text(t):
    t = re.sub(r'<strongsref language="GREEK" strongs="(\d+)"/>', lambda m: '{G%d}' % int(m.group(1)), t)
    t = re.sub(r'<strongsref language="HEBREW" strongs="(\d+)"/>', lambda m: '{H%d}' % int(m.group(1)), t)
    t = re.sub(r'<greek [^>]*unicode="([^"]*)"[^>]*/>', r'\1', t)
    t = re.sub(r'<[^>]+>', '', t)
    return re.sub(r'\s+', ' ', html.unescape(t)).strip()


heb = (src / 'hebrew/StrongHebrewG.xml').read_text(encoding='utf-8-sig')
for m in re.finditer(r'<div type="entry" n="(\d+)">(.*?)</div>\s*(?=<div type="entry"|</div>)', heb, re.S):
    n, body = int(m.group(1)), m.group(2)
    w = re.search(r'<w ([^>]*\bID="H\d+[^"]*"[^>]*)>(.*?)</w>', body, re.S)
    if not w:
        continue
    a = dict(re.findall(r'([\w:]+)="([^"]*)"', w.group(1)))
    e = {'w': html.unescape(a.get('lemma') or w.group(2)), 't': html.unescape(a.get('xlit', '')), 'p': html.unescape(a.get('POS', ''))}
    if a.get('morph'):
        e['m'] = a['morph']
    for typ, key in (('exegesis', 'd'), ('explanation', 'x'), ('translation', 'k')):
        mm = re.search(r'<note type="%s">(.*?)</note>' % typ, body, re.S)
        if mm and (v := hebrew_text(mm.group(1))):
            e[key] = v
    out['H%d' % n] = e

grk = (src / 'greek/StrongsGreekDictionaryXML_1.4/strongsgreek.xml').read_text(encoding='utf-8')
for m in re.finditer(r'<entry strongs="(\d+)">(.*?)</entry>', grk, re.S):
    n, body = int(m.group(1)), m.group(2)
    u = re.search(r'<greek [^>]*unicode="([^"]*)"[^>]*translit="([^"]*)"', body)
    p = re.search(r'<pronunciation strongs="([^"]*)"', body)
    if not u:
        continue
    e = {'w': u.group(1), 't': u.group(2), 'p': p.group(1) if p else ''}
    for tag, key in (('strongs_derivation', 'd'), ('strongs_def', 'x'), ('kjv_def', 'k')):
        mm = re.search(r'<%s>(.*?)</%s>' % (tag, tag), body, re.S)
        if mm and (v := greek_text(mm.group(1))):
            e[key] = re.sub(r'^:--\s*', '', v) if key == 'k' else v
    out['G%d' % n] = e

raw = json.dumps(out, ensure_ascii=False, separators=(',', ':')).encode()
out_path.parent.mkdir(parents=True, exist_ok=True)
with gzip.GzipFile(out_path, 'wb', 9, mtime=0) as f:
    f.write(raw)
print(sum(k[0] == 'H' for k in out), 'Hebrew,', sum(k[0] == 'G' for k in out), 'Greek ->', out_path)
