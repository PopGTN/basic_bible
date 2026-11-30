// Refuses a web build that would leak credentials or held-back content.
//
//   dart run tool/check_web_build.dart [build/web] [allowed hymnal ids...]
//
// Run by `make deploy` before anything is pushed. Fails (exit 1) when the
// build contains:
// - any value from dart_defines.json except GOOGLE_WEB_CLIENT_ID. A web
//   client id is public by design (every Google sign-in page exposes one);
//   the desktop client secret and other ids must never ship.
// - a Google client secret ("GOCSPX-..."), whatever file it came from;
// - dart_defines.json itself, or a .env / key file;
// - a bundled hymnal not in the allowed ids (when ids are given).
import 'dart:convert';
import 'dart:io';

const _publicKeys = {'GOOGLE_WEB_CLIENT_ID'};

void main(List<String> args) {
  final buildDir = Directory(args.isNotEmpty ? args.first : 'build/web');
  final allowedHymnals = args.skip(1).toSet();
  if (!buildDir.existsSync()) _fail(['${buildDir.path} does not exist.']);

  final secrets = <String, List<int>>{};
  final defines = File('dart_defines.json');
  if (defines.existsSync()) {
    final json = jsonDecode(defines.readAsStringSync()) as Map<String, dynamic>;
    json.forEach((key, value) {
      if (value is String && value.isNotEmpty && !_publicKeys.contains(key)) {
        secrets[key] = utf8.encode(value);
      }
    });
  }

  final problems = <String>[];
  for (final entity in buildDir.listSync(recursive: true)) {
    if (entity is! File) continue;
    final path = entity.path;
    final name = path.split(Platform.pathSeparator).last;
    if (name == 'dart_defines.json' ||
        name == '.env' ||
        name.endsWith('.pem') ||
        name.endsWith('.key')) {
      problems.add('secret file shipped: $path');
    }
    if (allowedHymnals.isNotEmpty &&
        path.contains('assets/hymnals/') &&
        name.endsWith('.json.gz') &&
        !allowedHymnals.contains(name.replaceAll('.json.gz', ''))) {
      problems.add('hymnal not allowed for this deploy: $path');
    }

    final bytes = entity.readAsBytesSync();
    secrets.forEach((key, value) {
      // Names only: never print the secret itself.
      if (_contains(bytes, value)) problems.add('$key found in $path');
    });
    if (_contains(bytes, utf8.encode('GOCSPX-'))) {
      problems.add('a Google client secret (GOCSPX-) found in $path');
    }
  }

  if (problems.isNotEmpty) _fail(problems);
  stdout.writeln(
    'Web build check passed: ${secrets.length} private values not found'
    '${allowedHymnals.isEmpty ? '' : ', hymnals limited to ${allowedHymnals.join(', ')}'}.',
  );
}

bool _contains(List<int> haystack, List<int> needle) {
  if (needle.isEmpty || needle.length > haystack.length) return false;
  final first = needle.first;
  outer:
  for (var i = 0; i <= haystack.length - needle.length; i++) {
    if (haystack[i] != first) continue;
    for (var j = 1; j < needle.length; j++) {
      if (haystack[i + j] != needle[j]) continue outer;
    }
    return true;
  }
  return false;
}

Never _fail(List<String> problems) {
  stderr.writeln('Web build check FAILED - nothing was deployed:');
  for (final problem in problems) {
    stderr.writeln('  - $problem');
  }
  exit(1);
}
