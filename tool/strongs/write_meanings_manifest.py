#!/usr/bin/env python3
"""Writes lib/src/features/strongs/data/strongs_meanings_manifest.dart: where
the app downloads each language's meanings file and how it checks it.

    python3 tool/strongs/write_meanings_manifest.py <commit>

<commit> is a commit of PopGTN/basic_bible that holds the files in
data/strongs/ exactly as they are now, pushed to a branch that is kept
(Development or Stable). Commit and push data/strongs/ first, then run this
with that commit and commit the manifest. The app downloads from that fixed
commit, so a later change to the files cannot reach apps that expect the old
ones; they are also checked against the size and SHA-256 written here.
"""
import gzip
import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

REPOSITORY = 'PopGTN/basic_bible'
KINDS = {'ubs': 'ubs', 'stepbible-glosses': 'translatedGlosses'}

root = Path(__file__).resolve().parents[2]
data = root / 'data/strongs'
out_path = root / 'lib/src/features/strongs/data/strongs_meanings_manifest.dart'

if len(sys.argv) != 2 or not re.fullmatch(r'[0-9a-f]{40}', sys.argv[1]):
    sys.exit(__doc__)
commit = sys.argv[1]

entries = []
for path in sorted(data.glob('meanings_*.json.gz')):
    language = path.name[len('meanings_'):-len('.json.gz')]
    blob = path.read_bytes()
    # The commit must hold this very file, or the download would fail its
    # checksum.
    published = subprocess.run(['git', '-C', str(root), 'show', '%s:data/strongs/%s' % (commit, path.name)],
                               capture_output=True, check=False).stdout
    if published != blob:
        sys.exit('%s at %s differs from data/strongs/%s: commit the files first' % (path.name, commit[:7], path.name))
    source = json.loads(gzip.decompress(blob))['source']
    entries.append((language, KINDS[source], len(blob), hashlib.sha256(blob).hexdigest()))

lines = [
    '// Written by tool/strongs/write_meanings_manifest.py: do not edit.',
    '',
    "import 'package:basic_bible/src/features/strongs/data/strongs_meanings.dart';",
    '',
    '/// The repository and commit the meanings files are downloaded from.',
    "const String kStrongsMeaningsRepository = '%s';" % REPOSITORY,
    "const String kStrongsMeaningsCommit = '%s';" % commit,
    '',
    '/// Each language\'s meanings file, by app language.',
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
print('%d files at %s -> %s' % (len(entries), commit[:7], out_path))
