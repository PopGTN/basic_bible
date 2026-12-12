// Writes <web build>/.well-known/assetlinks.json, which lets Android open
// shared website links (https://<domain>/bible/...) straight in the app
// instead of the browser (Android App Links). Run by `make deploy`.
//
//   dart run tool/write_assetlinks.dart <build/web> <package> <fingerprints>
//
// <fingerprints> is a comma-separated list of SHA-256 signing-certificate
// fingerprints (AA:BB:...:FF, 32 bytes), one per key that signs a build
// people install: e.g. your own release key and Google Play's app-signing
// key. `make android-fingerprint` prints the local debug key's.
//
// An empty list writes nothing (links then open in the browser, which
// offers the app). A malformed fingerprint fails the deploy: Android would
// silently ignore a bad file and the links would never open the app.
import 'dart:convert';
import 'dart:io';

final _fingerprint = RegExp(r'^[0-9A-F]{2}(:[0-9A-F]{2}){31}$');

/// The assetlinks.json content, or null when [fingerprints] is empty.
/// Throws [FormatException] for a malformed fingerprint.
String? assetLinksJson(String packageName, String fingerprints) {
  final list = fingerprints
      .split(',')
      .map((f) => f.trim().toUpperCase())
      .where((f) => f.isNotEmpty)
      .toList();
  if (list.isEmpty) return null;
  for (final f in list) {
    if (!_fingerprint.hasMatch(f)) {
      throw FormatException(
        'Not a SHA-256 fingerprint (expected 32 bytes like AB:CD:...): $f',
      );
    }
  }
  return const JsonEncoder.withIndent('  ').convert([
    {
      'relation': ['delegate_permission/common.handle_all_urls'],
      'target': {
        'namespace': 'android_app',
        'package_name': packageName,
        'sha256_cert_fingerprints': list,
      },
    },
  ]);
}

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln(
      'usage: dart run tool/write_assetlinks.dart <build dir> <package> '
      '[fingerprints]',
    );
    exit(64);
  }
  final String? json;
  try {
    json = assetLinksJson(args[1], args.length > 2 ? args[2] : '');
  } on FormatException catch (e) {
    stderr.writeln(e.message);
    exit(1);
  }
  if (json == null) {
    stdout.writeln(
      'No ANDROID_CERT_SHA256 given: skipping assetlinks.json '
      '(shared links will open in the browser, which offers the app).',
    );
    return;
  }
  final file = File('${args[0]}/.well-known/assetlinks.json')
    ..createSync(recursive: true)
    ..writeAsStringSync('$json\n');
  stdout.writeln('Wrote ${file.path}');
}
