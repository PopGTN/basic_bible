#!/usr/bin/env python3
"""Builds assets/strongs/stepbible_brief_lexicon.json.gz from STEPBible Data.

    GIT_LFS_SKIP_SMUDGE=1 git clone --depth 1 --filter=blob:none --no-checkout \\
        https://github.com/STEPBible/STEPBible-Data /tmp/step
    git -C /tmp/step sparse-checkout set --no-cone 'Lexicons/TBES*'
    git -C /tmp/step checkout
    python3 tool/strongs/build_stepbible_lexicon.py /tmp/step

Sources (CC BY 4.0, STEPBible.org, based on work at Tyndale House Cambridge):
  TBESH, Translators Brief lexicon of Extended Strongs for Hebrew
  TBESG, Translators Brief lexicon of Extended Strongs for Greek

What is kept, and why:
  Greek: the gloss (by Tyndale scholars) and the meaning (Abbott-Smith's
    Manual Greek Lexicon, edited by STEPBible).
  Hebrew: the gloss only. TBESH's meaning column is Online Bible's Abridged
    BDB (c) Larry Pierce, and its header asks for Online Bible's permission
    before the definitions are used. Leave INCLUDE_HEBREW_MEANINGS False
    unless that permission has been given.

Only numbers in Strong's own range are kept (H1-H8674, G1-G5624); the
extended numbers (letters such as H1121a, and Tyndale's H9000+/G6000+) are
folded into their Strong's number, because Bibles tag words with plain
Strong's numbers. Rows that only name a word inside a compound name
("a Part of", e.g. "(Huram)-abi" under H1) are left out, and duplicate rows
(the same gloss and meaning) are kept once.

Output: {"H7225": [["first: beginning"], ["first: best"]],
         "G26": [["love", "<b>ἀγάπη</b>, -ης, ἡ\\n..."]]}
Each sense is [gloss] or [gloss, meaning]. A meaning is plain text with
<b>, <i> and newlines only; see clean_meaning for the changes made to it.
"""
import gzip
import html
import json
import re
import subprocess
import sys
from pathlib import Path

INCLUDE_HEBREW_MEANINGS = False

src = Path(sys.argv[1] if len(sys.argv) > 1 else '/tmp/step')
lexicons = src / 'Lexicons'
out_path = Path(__file__).resolve().parents[2] / 'assets/strongs/stepbible_brief_lexicon.json.gz'


def source_file(prefix):
    matches = sorted(lexicons.glob(prefix + ' - *.txt'))
    if len(matches) != 1:
        sys.exit('expected one %s file in %s, found %d' % (prefix, lexicons, len(matches)))
    return matches[0]


# STEPBible's references read "Jhn.13:35"; shown as "Jhn 13:35".
_book_dot = re.compile(r'\b([1-4]?[A-Z][a-z]{1,3})\.(?=\d)')


def clean_meaning(text):
    """STEPBible's HTML-like markup to plain text with <b>, <i> and newlines.

    Changes from the source: Bible references lose their links (the text is
    kept, "Jhn.13:35" written "Jhn 13:35"); editorial notes are put in
    [brackets]; other tags (author, date, def, corr, greek, a) are removed
    and their text kept; the outline markers "__" and the closing source
    marker "(AS)"/"(ML)" are removed; whitespace is tidied.
    """
    t = text
    t = re.sub(r'<br\s*/?>|<lb\s*/?>', '\n', t, flags=re.I)
    t = re.sub(r'<re>', '\n', t, flags=re.I)
    t = re.sub(r'</re>', '\n', t, flags=re.I)
    t = re.sub(r'<note>(.*?)</note>', r'[\1]', t, flags=re.I | re.S)
    # Keep bold and italic; drop every other tag but keep its text.
    t = re.sub(r'<(/?)(b|i)>', lambda m: '\0%s%s\0' % (m.group(1), m.group(2).lower()), t, flags=re.I)
    t = re.sub(r'<[^>]*>', '', t)
    t = re.sub(r'\0(/?[bi])\0', r'<\1>', t)
    t = html.unescape(t)
    t = _book_dot.sub(r'\1 ', t)
    t = re.sub(r'\((?:AS|ML|MD)\)\s*$', '', t.strip())
    lines = []
    for line in t.split('\n'):
        line = re.sub(r'^\s*_+\s*', '', line)
        line = re.sub(r'[ \t ]+', ' ', line).strip()
        if line:
            lines.append(line)
    t = '\n'.join(lines)
    t = re.sub(r'<(b|i)>\s*</\1>', '', t)
    return t.strip()


def read(path, prefix, top, keep_meanings):
    entries = {}
    row = re.compile(r'^%s(\d{4,5})([a-z]?)\t' % prefix)
    for line in path.read_text(encoding='utf-8-sig').splitlines():
        m = row.match(line)
        if not m:
            continue
        number = int(m.group(1))
        if not 1 <= number <= top:
            continue
        fields = line.split('\t')
        if len(fields) < 8:
            continue
        relation, gloss, meaning = fields[1], fields[6].strip(), fields[7]
        if 'a Part of' in relation or not gloss:
            continue
        sense = [gloss]
        if keep_meanings and (meaning := clean_meaning(meaning)):
            sense.append(meaning)
        senses = entries.setdefault('%s%d' % (prefix, number), [])
        if sense not in senses:
            senses.append(sense)
    return entries


out = {}
out.update(read(source_file('TBESH'), 'H', 8674, INCLUDE_HEBREW_MEANINGS))
out.update(read(source_file('TBESG'), 'G', 5624, True))

try:
    revision = subprocess.run(['git', '-C', str(src), 'log', '-1', '--format=%h %cs'],
                              capture_output=True, text=True, check=True).stdout.strip()
except (OSError, subprocess.CalledProcessError):
    revision = 'unknown revision'

raw = json.dumps(out, ensure_ascii=False, separators=(',', ':')).encode()
out_path.parent.mkdir(parents=True, exist_ok=True)
with gzip.GzipFile(out_path, 'wb', 9, mtime=0) as f:
    f.write(raw)
print(sum(k[0] == 'H' for k in out), 'Hebrew,', sum(k[0] == 'G' for k in out), 'Greek',
      '(STEPBible-Data %s) ->' % revision, out_path, '%d KB' % (out_path.stat().st_size // 1024))
