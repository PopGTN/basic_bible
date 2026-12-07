// Compiles Bible source files into gzipped SQLite databases the app can
// download directly (no parsing on the device).
//
// Run from the basic_bible folder (it needs Flutter, so it runs as a test):
//
//   flutter test tool/bibles/build_catalog_sqlite_test.dart \
//       --dart-define=BIBLE_MANIFEST=/path/to/manifest.json
//
// The manifest is a JSON list of jobs:
//   [{"id": "bsb", "source": "/abs/bsb_usfx.zip", "out": "/abs/bsb.sqlite.gz"}]
// Any source the app can import works (USFX/OSIS/Zefania XML or a zip of them).
//
// Writes each `out` file plus `<manifest>.results.json` with, per job: book,
// chapter and verse counts, sizes, sha256 of the gzipped file and the parser
// version, or the error. Jobs whose output already exists and is newer than
// the source are skipped unless --dart-define=FORCE=true.
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:basic_bible/src/features/library/data/bible_parser_worker.dart'
    show kCurrentParserVersion;
import 'package:basic_bible/src/features/library/data/bible_source_parser.dart';
import 'package:basic_bible/src/services/translation_database.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const _manifestPath = String.fromEnvironment('BIBLE_MANIFEST');
const _force = bool.fromEnvironment('FORCE');

void main() {
  test('compile catalog sqlite files', () async {
    expect(_manifestPath, isNotEmpty, reason: 'pass BIBLE_MANIFEST');
    final jobs = (jsonDecode(File(_manifestPath).readAsStringSync()) as List)
        .cast<Map<String, dynamic>>();
    final results = <Map<String, dynamic>>[];
    final tmpDir = Directory.systemTemp.createTempSync('bible_sqlite_');

    for (final job in jobs) {
      final id = job['id'] as String;
      final source = File(job['source'] as String);
      final out = File(job['out'] as String);
      final result = <String, dynamic>{'id': id, 'out': out.path};
      try {
        if (!_force &&
            out.existsSync() &&
            out.lastModifiedSync().isAfter(source.lastModifiedSync())) {
          result['skipped'] = true;
        } else {
          final parsed = await parseBibleSourceBytes(
            await source.readAsBytes(),
            sourceName: source.uri.pathSegments.last,
          );
          final raw = File('${tmpDir.path}/$id.sqlite');
          final db = TranslationDatabase(NativeDatabase(raw));
          await db.insertBible(parsed.books);
          await db.customStatement('VACUUM');
          await db.close();
          final rawBytes = await raw.readAsBytes();
          await raw.delete();
          await out.parent.create(recursive: true);
          await out.writeAsBytes(
            GZipEncoder().encodeBytes(rawBytes, level: 9),
          );
          result.addAll({
            'books': parsed.books.length,
            'chapters': parsed.books.fold<int>(
              0,
              (s, b) => s + b.chapters.length,
            ),
            'verses': parsed.books.fold<int>(
              0,
              (s, b) => s + b.chapters.fold<int>(0, (t, c) => t + c.verses.length),
            ),
            'rawBytes': rawBytes.length,
          });
        }
        final gz = await out.readAsBytes();
        result.addAll({
          'sizeBytes': gz.length,
          'sha256': sha256.convert(gz).toString(),
          'parserVersion': kCurrentParserVersion,
          'ok': true,
        });
      } catch (e) {
        result.addAll({'ok': false, 'error': '$e'});
      }
      results.add(result);
      // ignore: avoid_print
      print(jsonEncode(result));
    }
    tmpDir.deleteSync(recursive: true);
    File('$_manifestPath.results.json').writeAsStringSync(
      const JsonEncoder.withIndent(' ').convert(results),
    );
  }, timeout: const Timeout(Duration(hours: 3)));
}
