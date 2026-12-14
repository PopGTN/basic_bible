#!/usr/bin/env python3
"""Builds strongs/meanings_<lang>.json.gz in bible-data from translated STEPBible glosses.

    python3 tool/strongs/build_translated_glosses.py de [../bible-data]

Reads tool/strongs/stepbible_glosses_<lang>.tsv: one line per English gloss of
assets/strongs/stepbible_brief_lexicon.json.gz, "English<TAB>translation".
Lines starting with "#" are comments. The translations were made by machine
(the app says so) and can be corrected here: edit the line, rebuild, and
publish the file from the bible-data checkout (next to this repository by
default; see strongs/README.md there).

Glosses keep STEPBible's form "word: sense" ("to give: allow" is
"geben: erlauben"), so the app can name an entry by the word before the
colon.

Output: {"source": "stepbible-glosses", "language": "de",
         "glosses": {"first: beginning": "erster: Anfang", ...}}
A gloss missing from the TSV stays in English in the app; the build lists
how many are missing, and fails on lines for glosses STEPBible does not have
(left over after its data changed) or on a translation that is empty.
"""
import gzip
import json
import sys
from pathlib import Path

root = Path(__file__).resolve().parents[2]
if len(sys.argv) not in (2, 3):
    sys.exit(__doc__)
language = sys.argv[1]
bible_data = Path(sys.argv[2]) if len(sys.argv) > 2 else root.parent / 'bible-data'
tsv = root / ('tool/strongs/stepbible_glosses_%s.tsv' % language)
out_path = bible_data / ('strongs/meanings_%s.json.gz' % language)

stepbible = json.loads(gzip.open(root / 'assets/strongs/stepbible_brief_lexicon.json.gz').read())
english = {sense[0] for senses in stepbible.values() for sense in senses}

glosses = {}
problems = []
for number, line in enumerate(tsv.read_text(encoding='utf-8').splitlines(), 1):
    if not line.strip() or line.startswith('#'):
        continue
    parts = line.split('\t')
    if len(parts) != 2 or not parts[1].strip():
        problems.append('line %d: expected "English<TAB>translation": %r' % (number, line))
        continue
    source, translation = parts[0], parts[1].strip()
    if source not in english:
        problems.append('line %d: not a STEPBible gloss: %r' % (number, source))
    elif source in glosses and glosses[source] != translation:
        problems.append('line %d: translated twice: %r' % (number, source))
    glosses[source] = translation
if problems:
    sys.exit('\n'.join(problems[:20]) + ('\n...' if len(problems) > 20 else ''))

missing = sorted(english - glosses.keys())
data = {'source': 'stepbible-glosses', 'language': language, 'glosses': glosses}
raw = json.dumps(data, ensure_ascii=False, separators=(',', ':'), sort_keys=True).encode()
out_path.parent.mkdir(parents=True, exist_ok=True)
with gzip.GzipFile(out_path, 'wb', 9, mtime=0) as f:
    f.write(raw)
print('%s: %d of %d glosses translated (%d stay English) -> %s, %d KB' % (
    language, len(glosses), len(english), len(missing), out_path, out_path.stat().st_size // 1024))
if missing:
    print('untranslated, e.g.:', ', '.join(repr(g) for g in missing[:10]))
