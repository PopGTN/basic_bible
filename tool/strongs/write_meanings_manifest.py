#!/usr/bin/env python3
"""Writes lib/src/features/strongs/data/strongs_meanings_manifest.dart: where
the app downloads each language's meanings file and how it checks it.

    python3 tool/strongs/write_meanings_manifest.py <commit> [../bible-data]

The files live in strongs/ of PopGTN/bible-data (public, like the Bibles the
app downloads). <commit> is the bible-data commit that holds them exactly as
they are in the bible-data checkout (next to this repository by default),
pushed to its main branch. Commit and push the files there first, then run
this with that commit and commit the manifest here. The app downloads from
that fixed commit, so a later change to the files cannot reach apps that
expect the old ones; they are also checked against the size and SHA-256
written here.
"""
import gzip
import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

REPOSITORY = 'PopGTN/bible-data'
FOLDER = 'strongs'
KINDS = {'ubs': 'ubs', 'stepbible-glosses': 'translatedGlosses'}

root = Path(__file__).resolve().parents[2]
out_path = root / 'lib/src/features/strongs/data/strongs_meanings_manifest.dart'

if len(sys.argv) not in (2, 3) or not re.fullmatch(r'[0-9a-f]{40}', sys.argv[1]):
    sys.exit(__doc__)
commit = sys.argv[1]
bible_data = Path(sys.argv[2]) if len(sys.argv) > 2 else root.parent / 'bible-data'

entries = []
for path in sorted((bible_data / FOLDER).glob('meanings_*.json.gz')):
    language = path.name[len('meanings_'):-len('.json.gz')]
    blob = path.read_bytes()
    # The commit must hold this very file, or the download would fail its
    # checksum.
    published = subprocess.run(
        ['git', '-C', str(bible_data), 'show', '%s:%s/%s' % (commit, FOLDER, path.name)],
        capture_output=True, check=False).stdout
    if published != blob:
        sys.exit('%s differs at bible-data %s: commit and push the files first' % (path.name, commit[:7]))
    source = json.loads(gzip.decompress(blob))['source']
    entries.append((language, KINDS[source], len(blob), hashlib.sha256(blob).hexdigest()))
if not entries:
    sys.exit('no meanings files in %s' % (bible_data / FOLDER))

lines = [
    '// Written by tool/strongs/write_meanings_manifest.py: do not edit.',
    '',
    "import 'package:basic_bible/src/features/strongs/data/strongs_meanings.dart';",
    '',
    '/// The repository, commit and folder the meanings files are downloaded',
    '/// from (PopGTN/bible-data, public).',
    "const String kStrongsMeaningsRepository = '%s';" % REPOSITORY,
    "const String kStrongsMeaningsCommit = '%s';" % commit,
    "const String kStrongsMeaningsFolder = '%s';" % FOLDER,
    '',
    "/// Each language's meanings file, by app language.",
    'const Map<String, StrongsMeaningsFile> kStrongsMeaningsFiles = {',
]
for language, kind, size, digest in entries:
    lines += [
        "  '%s': StrongsMeaningsFile(" % language,
        "    language: '%s'," % language,
        '    kind: StrongsMeaningsKind.%s,' % kind,
        '    size: %d,' % size,
        "    sha256: '%s'," % digest,
        '  ),',
    ]
lines += ['};', '']
out_path.write_text('\n'.join(lines))
print('%d files at bible-data %s -> %s' % (len(entries), commit[:7], out_path))
