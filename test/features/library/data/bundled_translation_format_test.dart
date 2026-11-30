// A row saved by an older version once listed the bundled KJV as USFX. The
// app now ships it as SQLite, and that stale format sent kjv.sqlite.gz to the
// XML parser ("FormatException: Missing extension byte").

import 'package:basic_bible/src/features/library/data/bible_translation_catalog.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final kjv = kBuiltInTranslations.firstWhere((t) => t.id == 'kjv');

  test('the bundled KJV ships as SQLite', () {
    expect(kjv.format, BibleFormat.sqlite);
    expect(kjv.filePath, endsWith('.sqlite.gz'));
  });

  test('a saved row from an older version cannot change its format', () {
    final staleRow = kjv.copyWith(
      format: BibleFormat.usfx,
      filePath: 'assets/bible/eng-kjv2006_usfx.xml.gz',
    );
    final merged = mergeStoredTranslation(
      base: kjv,
      stored: staleRow,
      overrideSourceType: true,
    );
    expect(merged.filePath, kjv.filePath);
    expect(merged.format, BibleFormat.sqlite);
  });

  test('the catalog cannot change its format either', () {
    final remote = kjv.copyWith(format: BibleFormat.usfx);
    expect(
      mergeCatalogTranslation(builtIn: kjv, remote: remote).format,
      BibleFormat.sqlite,
    );
  });

  test('a downloaded translation still takes its saved format', () {
    final asv = kBuiltInTranslations.firstWhere((t) => t.id == 'asv');
    final saved = asv.copyWith(
      format: BibleFormat.sqlite,
      sourceType: BibleSourceType.download,
    );
    final merged = mergeStoredTranslation(base: asv, stored: saved);
    expect(merged.format, BibleFormat.sqlite);
  });
}
