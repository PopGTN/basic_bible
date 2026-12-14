#!/usr/bin/env python3
"""Builds strongs/meanings_{es,fr,zh}.json.gz in bible-data from the UBS dictionaries.

    GIT_LFS_SKIP_SMUDGE=1 git clone --depth 1 --filter=blob:none --no-checkout \\
        https://github.com/ubsicap/ubs-open-license /tmp/ubs
    git -C /tmp/ubs sparse-checkout set --no-cone \\
        '/dictionaries/*/JSON/UBS*Dic-v*-es.JSON' \\
        '/dictionaries/*/JSON/UBS*Dic-v*-fr.JSON' \\
        '/dictionaries/*/JSON/UBS*Dic-v*-zh-hans.JSON'
    git -C /tmp/ubs checkout
    python3 tool/strongs/build_ubs_meanings.py /tmp/ubs [../bible-data]

The files are written to the bible-data checkout (next to this repository
by default) and published from there: see strongs/README.md in bible-data.

Sources (CC BY-SA 4.0, United Bible Societies):
  UBS Dictionary of the Greek New Testament (from SDGNT, after Louw-Nida)
  UBS Dictionary of Biblical Hebrew (from SDBH)

The app downloads these files (they are not bundled): the reader's language
only, the first time a word is looked up in it. Spanish, French and Chinese
(simplified) are built, the app's languages UBS covers.

What is kept: for every Strong's number, each meaning UBS gives for the words
it lists under that number, as its glosses and its short definition, in the
dictionary's order. Everything else (long comments, Scripture references,
domains, footnotes, links to other entries) is left out; a link keeps the
word it links. Hebrew definitions lose their leading "=" and the "◄ ►"
markers around encyclopedic notes, and "padre > fundador" (a meaning
extended from another) is written with an arrow. UBS gives Aramaic words "A" numbers; they
are Strong's Hebrew numbers (Strong numbered the Aramaic words with the
Hebrew ones).

Output: {"source": "ubs", "revision": "b5ec693 2026-12-02",
         "senses": {"H7225": [["primer, primero", "estado en el que ..."]]}}
Each sense is [glosses] or [glosses, definition], plain text.
"""
import gzip
import json
import re
import subprocess
import sys
from pathlib import Path

LANGUAGES = {'es': 'es', 'fr': 'fr', 'zh': 'zh-hans'}
GLOSS_SEPARATOR = {'zh': '、'}

src = Path(sys.argv[1] if len(sys.argv) > 1 else '/tmp/ubs')
app_root = Path(__file__).resolve().parents[2]
bible_data = Path(sys.argv[2]) if len(sys.argv) > 2 else app_root.parent / 'bible-data'
out_dir = bible_data / 'strongs'


def source_file(testament, prefix, language):
    folder = src / 'dictionaries' / testament / 'JSON'
    matches = sorted(folder.glob('%s-v*-%s.JSON' % (prefix, language)))
    if len(matches) != 1:
        sys.exit('expected one %s %s file in %s, found %d' % (prefix, language, folder, len(matches)))
    return matches[0]


_code = re.compile(r'^([HGA])0*(\d+)[a-z]?$')
_top = {'H': 8674, 'G': 5624}


def strongs_key(code):
    m = _code.match(code.strip())
    if not m:
        return None
    prefix = 'H' if m.group(1) == 'A' else m.group(1)
    number = int(m.group(2))
    return '%s%d' % (prefix, number) if 1 <= number <= _top[prefix] else None


def _stray_braces(text):
    """Drops braces left over from broken markup. A "}" closing a parenthesis
    ("（说话}") becomes that parenthesis' closing one."""
    closing = {'(': ')', '（': '）'}
    opened = []
    out = []
    for ch in text:
        if ch in closing:
            opened.append(ch)
        elif ch in (')', '）') and opened:
            opened.pop()
        elif ch == '}':
            if opened:
                ch = closing[opened.pop()]
            else:
                continue
        elif ch == '{':
            continue
        out.append(ch)
    return ''.join(out)


def clean(text):
    t = text or ''
    # {L:word<SDBG:...>} links to another entry: keep the word.
    # (A few lack the closing ">", and one is nested in another.)
    while True:
        unlinked = re.sub(r'\{L:([^<{}]*)<[^{}]*\}', r'\1', t)
        if unlinked == t:
            break
        t = unlinked
    # HTML such as "Xerxès I<sup>er</sup>": keep the text.
    t = re.sub(r'</?[a-z]+>', '', t)
    # Footnotes, Scripture references, domains, sources: left out.
    t = re.sub(r'\{[NSDA]:[^{}]*\}', '', t)
    # A few words are only braced ("{Mar de Juncos }"): keep them.
    t = re.sub(r'\{([^{}:<>]+)\}', lambda m: ' %s ' % m.group(1).strip(), t)
    # Sense letters after a link ("ἀγαπάω[a]").
    t = re.sub(r'\[[a-z]\]', '', t)
    # Broken markup (mostly in the Chinese text): "{L:A:ABD}", link targets
    # left without their braces, stray "{L:" and braces.
    t = re.sub(r'\{L:[A-Z]:[^{}]*\}', '', t)
    t = re.sub(r'<SDB[A-Z]*:[^<>{}]*>?\}?', '', t)
    t = t.replace('{L:', '')
    t = _stray_braces(t)
    t = t.replace('◄', ' ').replace('►', ' ')
    t = re.sub(r'\s+', ' ', t)
    # Parentheses emptied by the removals, and the spaces left behind.
    for _ in range(2):
        t = re.sub(r'[(（]\s*[,;，；]?\s*[)）]', '', t)
        t = re.sub(r'\s+([,;.:)，；。：）])', r'\1', t)
        t = re.sub(r'([(（])\s+', r'\1', t)
    t = re.sub(r'^\s*[=＝]\s*', '', t)
    # "padre > fundador": a meaning extended from another, shown as an arrow.
    t = re.sub(r'\s*>\s*', ' → ', t)
    t = re.sub(r'\s+', ' ', t).strip()
    # Chinese full-width punctuation takes no space around it.
    t = re.sub(r'\s*([，；。：、（）《》])\s*', r'\1', t)
    return re.sub(r'[,;，；]\s*$', '', t).strip()


def read(path, separator):
    senses = {}
    for entry in json.loads(path.read_text(encoding='utf-8-sig')):
        keys = [k for k in map(strongs_key, entry.get('StrongCodes') or []) if k]
        if not keys:
            continue
        found = []
        for base_form in entry.get('BaseForms') or []:
            for meaning in base_form.get('LEXMeanings') or []:
                for sense in meaning.get('LEXSenses') or []:
                    glosses = [g for g in map(clean, sense.get('Glosses') or []) if g]
                    if not glosses:
                        continue
                    gloss = separator.join(dict.fromkeys(glosses))
                    definition = clean(sense.get('DefinitionShort'))
                    item = [gloss, definition] if definition and definition != gloss else [gloss]
                    if item not in found:
                        found.append(item)
        for key in keys:
            listed = senses.setdefault(key, [])
            listed.extend(item for item in found if item not in listed)
    return {k: v for k, v in senses.items() if v}


try:
    revision = subprocess.run(['git', '-C', str(src), 'log', '-1', '--format=%h %cs'],
                              capture_output=True, text=True, check=True).stdout.strip()
except (OSError, subprocess.CalledProcessError):
    revision = 'unknown revision'

out_dir.mkdir(parents=True, exist_ok=True)
for language, ubs_language in LANGUAGES.items():
    separator = GLOSS_SEPARATOR.get(language, ', ')
    senses = {}
    senses.update(read(source_file('hebrew', 'UBSHebrewDic', ubs_language), separator))
    senses.update(read(source_file('greek', 'UBSGreekNTDic', ubs_language), separator))
    leftovers = [k for k, v in senses.items() if re.search(r'[{}<>]', json.dumps(v, ensure_ascii=False))]
    if leftovers:
        sys.exit('%s: markup left in %s' % (language, ', '.join(leftovers[:10])))
    data = {'source': 'ubs', 'revision': revision, 'senses': senses}
    raw = json.dumps(data, ensure_ascii=False, separators=(',', ':'), sort_keys=True).encode()
    out_path = out_dir / ('meanings_%s.json.gz' % language)
    with gzip.GzipFile(out_path, 'wb', 9, mtime=0) as f:
        f.write(raw)
    print('%s: %d Hebrew, %d Greek (UBS %s) -> %s, %d KB' % (
        language, sum(k[0] == 'H' for k in senses), sum(k[0] == 'G' for k in senses),
        revision, out_path, out_path.stat().st_size // 1024))
