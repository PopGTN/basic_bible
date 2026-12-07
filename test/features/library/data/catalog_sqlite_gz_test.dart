import 'dart:convert';

import 'package:basic_bible/src/features/library/data/remote_translation_catalog_service.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// A `sqlite_gz` artifact (gzipped prebuilt database on a GitHub Release) is
// read as SQLite and preferred on native; the web, which can't download
// SQLite, falls back to the USFX artifact listed next to it.
void main() {
  Future<BibleTranslation> loadEntry() async {
    final body = jsonEncode({
      'version': 2,
      'translations': [
        {
          'id': 'bsb',
          'name': 'Berean Standard Bible',
          'language': 'en',
          'artifacts': [
            {
              'format': 'sqlite_gz',
              'downloadUrl':
                  'https://github.com/PopGTN/bible-data/releases/download/sqlite-v6/bsb.sqlite.gz',
              'fileName': 'bsb.sqlite.gz',
              'isPreferred': true,
            },
            {
              'format': 'usfx',
              'downloadUrl':
                  'https://raw.githubusercontent.com/PopGTN/bible-data/main/bibles/English/bsb/engbsb_usfx.zip',
              'fileName': 'engbsb_usfx.zip',
              'isPreferred': true,
            },
          ],
        },
      ],
    });
    final service = RemoteTranslationCatalogService(
      client: MockClient((_) async => http.Response(body, 200)),
      catalogUrlOverride: 'https://example.invalid/bibles.json',
    );
    return (await service.fetchTranslations(forceRefresh: true)).single;
  }

  test('sqlite_gz is read as a SQLite artifact', () async {
    final entry = await loadEntry();
    expect(entry.artifacts.first.format, BibleFormat.sqlite);
    expect(entry.artifacts.first.fileName, 'bsb.sqlite.gz');
  });

  test('native prefers the database, web falls back to USFX', () async {
    final entry = await loadEntry();
    final native = firstPreferredRemoteArtifact(
      entry,
      supportedFormats: {BibleFormat.sqlite, BibleFormat.usfx},
    );
    final web = firstPreferredRemoteArtifact(
      entry,
      supportedFormats: {BibleFormat.usfx},
    );
    expect(native!.fileName, 'bsb.sqlite.gz');
    expect(web!.fileName, 'engbsb_usfx.zip');
  });
}
