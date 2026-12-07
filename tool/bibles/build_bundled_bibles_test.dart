// Builds the prebuilt translation databases bundled in assets/bible/.
//
// Run from the basic_bible folder (it needs Flutter, so it runs as a test):
//
//   flutter test tool/bibles/build_bundled_bibles_test.dart \
//       --dart-define=BIBLE_DATA=../bible-data
//
// For each bundled translation it parses the source file from the bible-data
// repo with the app's own parser, writes a fresh <id>.sqlite with
// TranslationDatabase.insertBible, and writes:
//   - assets/bible/<id>.sqlite.gz   (what the app ships)
//   - build/bibles/<id>.sqlite      (raw copy, for bible-data's download catalog)
//
// Re-run it whenever kCurrentParserVersion is bumped or a source text changes,
// or the bundled databases silently lack the new parser features.
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:basic_bible/src/features/library/data/bible_source_parser.dart';
import 'package:basic_bible/src/features/library/data/bible_parser_worker.dart'
    show kCurrentParserVersion;
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/services/translation_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const _bibleData = String.fromEnvironment(
  'BIBLE_DATA',
  defaultValue: '../bible-data',
);

/// Bundled translation id → source file inside the bible-data repo.
const _bundled = {
  'kjv': 'bibles/English/kjv/eng-kjv2006_usfx.xml',
  'asv': 'bibles/English/asv/eng-asv_usfx.xml',
};

void main() {
  for (final entry in _bundled.entries) {
    test(
      'build ${entry.key}.sqlite.gz',
      () async {
        final id = entry.key;
        final source = File('$_bibleData/${entry.value}');
        expect(source.existsSync(), isTrue, reason: 'missing ${source.path}');

        final parsed = await parseBibleSourceBytes(
          await source.readAsBytes(),
          sourceName: source.uri.pathSegments.last,
        );
        final verseCount = _countVerses(parsed.books);
        expect(parsed.books.length, greaterThanOrEqualTo(66));
        expect(verseCount, greaterThan(31000));

        final rawFile = File('build/bibles/$id.sqlite');
        await rawFile.parent.create(recursive: true);
        if (rawFile.existsSync()) await rawFile.delete();
        final db = TranslationDatabase(NativeDatabase(rawFile));
        await db.insertBible(parsed.books);
        await db.customStatement('VACUUM');
        await db.close();

        final rawBytes = await rawFile.readAsBytes();
        final gz = GZipEncoder().encodeBytes(rawBytes, level: 9);
        await File('assets/bible/$id.sqlite.gz').writeAsBytes(gz);

        // ignore: avoid_print
        print(
          '$id: ${parsed.books.length} books, $verseCount verses, '
          'parser v$kCurrentParserVersion, '
          '${rawBytes.length} B raw → ${gz.length} B gzipped',
        );
      },
      timeout: const Timeout(Duration(minutes: 10)),
    );
  }
}

int _countVerses(List<BibleBook> books) => books.fold(
  0,
  (sum, b) => sum + b.chapters.fold(0, (s, c) => s + c.verses.length),
);
