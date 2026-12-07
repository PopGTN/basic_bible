import 'dart:convert';

import 'package:basic_bible/src/features/library/data/bible_translation_catalog.dart';
import 'package:basic_bible/src/features/library/data/remote_translation_catalog_service.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  test('a fresh catalog cached by an older build is fetched again', () async {
    const url = 'https://example.invalid/bibles.json';
    const oldBody =
        '{"translations":[{"id":"bsb","name":"BSB","language":"en"}]}';
    SharedPreferences.setMockInitialValues({
      'translation_catalog_cache_body': oldBody,
      'translation_catalog_cache_url': url,
      'translation_catalog_cache_at': DateTime.now().millisecondsSinceEpoch,
      // No 'translation_catalog_cache_format': saved before language names.
    });
    final prefs = await SharedPreferences.getInstance();
    var requests = 0;
    final service = RemoteTranslationCatalogService(
      client: MockClient((_) async {
        requests++;
        return http.Response(
          '{"translations":[{"id":"bsb","name":"BSB","language":"en",'
          '"nativeLanguageName":"English"}]}',
          200,
        );
      }),
      catalogUrlOverride: url,
      prefs: prefs,
    );
    final list = await service.fetchTranslations();
    expect(requests, 1);
    expect(list.single.nativeLanguageName, 'English');
    expect(prefs.getInt('translation_catalog_cache_format'), 2);
  });

  test('offline, an old cached catalog is still used', () async {
    const url = 'https://example.invalid/bibles.json';
    SharedPreferences.setMockInitialValues({
      'translation_catalog_cache_body':
          '{"translations":[{"id":"bsb","name":"BSB","language":"en"}]}',
      'translation_catalog_cache_url': url,
      'translation_catalog_cache_at': DateTime.now().millisecondsSinceEpoch,
    });
    final service = RemoteTranslationCatalogService(
      client: MockClient((_) async => throw Exception('offline')),
      catalogUrlOverride: url,
      prefs: await SharedPreferences.getInstance(),
    );
    expect((await service.fetchTranslations()).single.id, 'bsb');
  });
}
