import 'dart:convert';

import 'package:basic_bible/src/features/library/data/bible_translation_catalog.dart';
import 'package:basic_bible/src/features/library/data/remote_translation_catalog_service.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// The language picker shows a language's own name, then its name in the
// app's language in brackets: "Deutsch (German)", or "Deutsch (allemand)"
// in a French app.
void main() {
  const german = BibleTranslation(
    id: 'lut1912',
    name: 'Luther Bible (1912)',
    language: 'deu',
    languageName: 'German',
    nativeLanguageName: 'Deutsch',
    languageNames: {'en': 'German', 'fr': 'allemand', 'de': 'Deutsch'},
    description: '',
  );

  test('native name first, app-language name in brackets', () {
    expect(german.languageLabel('en'), 'Deutsch (German)');
    expect(german.languageLabel('fr'), 'Deutsch (allemand)');
  });

  test('one name when both are the same', () {
    expect(german.languageLabel('de'), 'Deutsch');
  });

  test('falls back to the catalog name for a missing app language', () {
    expect(german.languageLabel('zh'), 'Deutsch (German)');
  });

  test('no native name: just the catalog name', () {
    const imported = BibleTranslation(
      id: 'mine',
      name: 'My Bible',
      language: 'xx',
      languageName: 'Klingon',
      description: '',
    );
    expect(imported.languageLabel('en'), 'Klingon');
  });

  test('bundled English has names offline', () {
    final kjv = kBuiltInTranslations.firstWhere((t) => t.id == 'kjv');
    expect(kjv.languageLabel('en'), 'English');
    expect(kjv.languageLabel('de'), 'English (Englisch)');
  });

  test('catalog names are read and survive the built-in merge', () async {
    final body = jsonEncode({
      'translations': [
        {
          'id': 'kjv',
          'name': 'King James Version',
          'language': 'en',
          'languageName': 'English',
          'nativeLanguageName': 'English',
          'languageNames': {'en': 'English', 'es': 'inglés', 'bad': 3},
        },
      ],
    });
    final service = RemoteTranslationCatalogService(
      client: MockClient(
        (_) async => http.Response(
          body,
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      ),
      catalogUrlOverride: 'https://example.invalid/bibles.json',
    );
    final remote = (await service.fetchTranslations(forceRefresh: true)).single;
    expect(remote.languageNames, {'en': 'English', 'es': 'inglés'});

    final merged = mergeCatalogTranslation(
      builtIn: kBuiltInTranslations.firstWhere((t) => t.id == 'kjv'),
      remote: remote,
    );
    expect(merged.languageLabel('es'), 'English (inglés)');
    final stored = mergeStoredTranslation(
      base: merged,
      stored: merged.copyWith(nativeLanguageName: '', languageNames: {}),
    );
    expect(stored.languageLabel('es'), 'English (inglés)');
  });
}
