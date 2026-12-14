// Meanings in the reader's language: the UBS dictionaries (Spanish, French,
// Chinese) and STEPBible's glosses translated into German. The files are
// published in strongs/ of the bible-data repository and downloaded on
// first use, checked against
// the manifest; until they arrive, and when they can't, the meanings are
// STEPBible's English ones.

import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart' show GZipDecoder, GZipEncoder;
import 'package:basic_bible/src/features/strongs/application/view_models/strongs_view_models.dart';
import 'package:basic_bible/src/features/strongs/data/strongs_lexicon.dart';
import 'package:basic_bible/src/features/strongs/data/strongs_meanings.dart';
import 'package:basic_bible/src/features/strongs/data/strongs_meanings_manifest.dart';
import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:crypto/crypto.dart' show sha256;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqlite3/sqlite3.dart';

Uint8List _gzipJson(Object json) => Uint8List.fromList(
  GZipEncoder().encodeBytes(utf8.encode(jsonEncode(json))),
);

final _ubsFile = _gzipJson({
  'source': 'ubs',
  'senses': {
    'H7225': [
      ['principio', 'punto en el tiempo en donde un evento empieza'],
      ['mejor'],
    ],
    // Not a Strong's number: left out.
    'X1': [
      ['nada'],
    ],
  },
});

final _glossesFile = _gzipJson({
  'source': 'stepbible-glosses',
  'glosses': {'first: beginning': 'erster: Anfang', 'to love': 'lieben'},
});

const _beginning = StrongsEntry(
  id: StrongsId(true, 7225),
  word: 'רֵאשִׁית',
  transliteration: 'rêʼshîyth',
  pronunciation: '',
  senses: [
    StrongsSense(gloss: 'first: beginning'),
    StrongsSense(gloss: 'first: best'),
  ],
);

MemoryStrongsLexicon _memoryLexicon() => MemoryStrongsLexicon(
  {
    'H7225': {'w': 'רֵאשִׁית', 't': 'rêʼshîyth'},
    'G25': {'w': 'ἀγαπάω', 't': 'agapáō'},
  },
  senses: {
    'H7225': [
      ['first: beginning'],
      ['first: best'],
    ],
    'G25': [
      ['to love', '<b>ἀγαπάω</b>, to love'],
    ],
  },
);

/// Answers each download with the next of [results]: bytes, or an error
/// to throw.
class _ScriptedDownloader extends StrongsMeaningsDownloader {
  _ScriptedDownloader(this.results);

  final List<Object> results;
  int calls = 0;

  @override
  Future<Uint8List> download(StrongsMeaningsFile file) async {
    final result = results[calls++];
    if (result is Uint8List) return result;
    throw result;
  }
}

/// Serves assets straight from the repository.
class _FileBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(File(key).readAsBytesSync());
}

StrongsMeaningsFile _fileFor(String language, Uint8List bytes) =>
    StrongsMeaningsFile(
      language: language,
      kind: StrongsMeaningsKind.ubs,
      size: bytes.length,
      sha256: sha256.convert(bytes).toString(),
    );

/// The published files' folder in a bible-data checkout next to this
/// repository, as when building them. CI checks out only the app, so the
/// tests that read them skip there.
final _publishedFolder = Directory('../bible-data/strongs');
final _noCheckout = _publishedFolder.existsSync()
    ? null
    : 'needs a bible-data checkout next to the app';

File _publishedFile(String language) =>
    File('${_publishedFolder.path}/meanings_$language.json.gz');

Map<String, dynamic> _published(String language) =>
    jsonDecode(
          utf8.decode(
            const GZipDecoder().decodeBytes(
              _publishedFile(language).readAsBytesSync(),
            ),
          ),
        )
        as Map<String, dynamic>;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('meanings files', () {
    test('a UBS file keeps the senses of real Strong\'s numbers', () {
      final data = StrongsMeaningsData.decode(_ubsFile);
      expect(data.kind, StrongsMeaningsKind.ubs);
      expect(data.ubsSenses.keys, ['H7225']);
      expect(parseStrongsSenses(jsonDecode(data.ubsSenses['H7225']!)), [
        const StrongsSense(
          gloss: 'principio',
          meaning: 'punto en el tiempo en donde un evento empieza',
        ),
        const StrongsSense(gloss: 'mejor'),
      ]);
    });

    test('a glosses file maps English glosses to translations', () {
      final data = StrongsMeaningsData.decode(_glossesFile);
      expect(data.kind, StrongsMeaningsKind.translatedGlosses);
      expect(data.glosses['first: beginning'], 'erster: Anfang');
    });

    test('anything else is refused', () {
      expect(
        () => StrongsMeaningsData.decode(_gzipJson({'source': 'v2'})),
        throwsFormatException,
      );
      expect(
        () => StrongsMeaningsData.decode(utf8.encode('not gzip')),
        throwsFormatException,
      );
      expect(
        () => StrongsMeaningsData.decode(
          _gzipJson({'source': 'ubs', 'senses': {}}),
        ),
        throwsFormatException,
      );
    });
  });

  group('localizeStrongsEntry', () {
    test('UBS senses replace STEPBible\'s', () {
      final entry = localizeStrongsEntry(
        _beginning,
        ubsSenses: const [StrongsSense(gloss: 'principio')],
        glossTranslations: const {'first: beginning': 'erster: Anfang'},
      );
      expect(entry.meaningSource, StrongsMeaningSource.ubs);
      expect(entry.senses.single.gloss, 'principio');
      expect(entry.glossesTranslated, isFalse);
      expect(entry.word, _beginning.word);
    });

    test('translated glosses keep their meanings; the rest stay English', () {
      const greek = StrongsEntry(
        id: StrongsId(false, 25),
        word: 'ἀγαπάω',
        transliteration: 'agapáō',
        pronunciation: '',
        senses: [
          StrongsSense(gloss: 'to love', meaning: '<b>ἀγαπάω</b>'),
          StrongsSense(gloss: 'to cherish'),
        ],
      );
      final entry = localizeStrongsEntry(
        greek,
        glossTranslations: const {'to love': 'lieben'},
      );
      expect(entry.meaningSource, StrongsMeaningSource.stepBible);
      expect(entry.glossesTranslated, isTrue);
      expect(entry.senses, const [
        StrongsSense(gloss: 'lieben', meaning: '<b>ἀγαπάω</b>'),
        StrongsSense(gloss: 'to cherish'),
      ]);
    });

    test('nothing for the entry leaves it as it is', () {
      expect(
        localizeStrongsEntry(_beginning, glossTranslations: const {}),
        same(_beginning),
      );
      expect(localizeStrongsEntry(_beginning), same(_beginning));
    });

    test('a short gloss is the first of several', () {
      String? short(String gloss) => _beginning.withMeanings([
        StrongsSense(gloss: gloss),
      ], source: StrongsMeaningSource.ubs).shortGloss;
      expect(short('primer, primero'), 'primer');
      expect(short('首席；最强大的'), '首席');
      expect(short('爱、喜爱'), '爱');
      expect(short('erster: Anfang'), 'erster');
    });
  });

  group('the dictionary database', () {
    late Directory tempDir;
    late File dbFile;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('strongs_meanings_');
      dbFile = File('${tempDir.path}/strongs.sqlite');
    });

    tearDown(() => tempDir.deleteSync(recursive: true));

    Future<StrongsDatabaseLexicon> open() => StrongsDatabaseLexicon.open(
      bundle: _FileBundle(),
      executor: NativeDatabase(dbFile),
    );

    test('imports a language and looks entries up in it', () async {
      final lexicon = await open();
      addTearDown(lexicon.close);
      const beginning = StrongsId(true, 7225);

      expect(await lexicon.meaningsVersion('es'), isNull);
      await lexicon.importMeanings('es', 'v1', _ubsFile);
      await lexicon.importMeanings('de', 'v1', _glossesFile);
      expect(await lexicon.meaningsVersion('es'), 'v1');

      final spanish = (await lexicon.lookup(beginning, language: 'es'))!;
      expect(spanish.meaningSource, StrongsMeaningSource.ubs);
      expect(spanish.senses.first.gloss, 'principio');

      final german = (await lexicon.lookup(beginning, language: 'de'))!;
      expect(german.glossesTranslated, isTrue);
      expect(german.senses.first.gloss, 'erster: Anfang');
      expect(german.senses.last.gloss, 'first: best', reason: 'untranslated');

      // English, and a number the Spanish file lacks, stay as they were.
      final english = (await lexicon.lookup(beginning))!;
      expect(english.senses.first.gloss, 'first: beginning');
      final h1 = await lexicon.lookup(const StrongsId(true, 1));
      expect(
        await lexicon.lookup(const StrongsId(true, 1), language: 'es'),
        h1,
      );
    });

    test('importing a language again replaces it', () async {
      final lexicon = await open();
      addTearDown(lexicon.close);
      await lexicon.importMeanings('es', 'v1', _ubsFile);
      await lexicon.importMeanings(
        'es',
        'v2',
        _gzipJson({
          'source': 'ubs',
          'senses': {
            'G25': [
              ['amar'],
            ],
          },
        }),
      );
      expect(await lexicon.meaningsVersion('es'), 'v2');
      final beginning = await lexicon.lookup(
        const StrongsId(true, 7225),
        language: 'es',
      );
      expect(beginning!.meaningSource, StrongsMeaningSource.stepBible);
      final love = await lexicon.lookup(
        const StrongsId(false, 25),
        language: 'es',
      );
      expect(love!.senses.single.gloss, 'amar');
    });

    test('a file it cannot read keeps what it had', () async {
      final lexicon = await open();
      addTearDown(lexicon.close);
      await lexicon.importMeanings('es', 'v1', _ubsFile);
      await expectLater(
        lexicon.importMeanings('es', 'v2', utf8.encode('broken')),
        throwsFormatException,
      );
      expect(await lexicon.meaningsVersion('es'), 'v1');
    });

    test('a database from before the meanings tables is upgraded', () async {
      // Schema 1: the entries and meta tables only.
      final old = sqlite3.open(dbFile.path);
      old.execute(
        'CREATE TABLE strongs_entries (id TEXT NOT NULL PRIMARY KEY, '
        'entry TEXT NOT NULL, senses TEXT)',
      );
      old.execute(
        'CREATE TABLE strongs_meta (key TEXT NOT NULL PRIMARY KEY, '
        'value TEXT NOT NULL)',
      );
      old.execute('PRAGMA user_version = 1');
      old.dispose();

      final lexicon = await open();
      addTearDown(lexicon.close);
      await lexicon.importMeanings('es', 'v1', _ubsFile);
      final entry = await lexicon.lookup(
        const StrongsId(true, 7225),
        language: 'es',
      );
      expect(entry!.meaningSource, StrongsMeaningSource.ubs);
    });
  });

  group('downloading a language', () {
    ProviderContainer container({
      required http.Client client,
      required StrongsMeaningsFile? file,
    }) {
      final c = ProviderContainer(
        overrides: [
          strongsLexiconProvider.overrideWith((ref) async => _memoryLexicon()),
          strongsLanguageProvider.overrideWithValue('es'),
          strongsMeaningsFileProvider.overrideWith((ref, language) => file),
          strongsMeaningsDownloaderProvider.overrideWithValue(
            StrongsMeaningsDownloader(client: client),
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    const beginning = StrongsId(true, 7225);

    test('the first lookup downloads, checks and imports the file', () async {
      var requests = 0;
      final file = _fileFor('es', _ubsFile);
      final c = container(
        file: file,
        client: MockClient((request) async {
          requests++;
          expect(request.url, file.url);
          return http.Response.bytes(_ubsFile, 200);
        }),
      );
      expect(await c.read(strongsMeaningsReadyProvider('es').future), isTrue);
      final entry = await c.read(strongsEntryProvider(beginning).future);
      expect(entry!.meaningSource, StrongsMeaningSource.ubs);
      expect(entry.senses.first.gloss, 'principio');

      // Already on the device: not downloaded again.
      c.invalidate(strongsMeaningsReadyProvider('es'));
      expect(await c.read(strongsMeaningsReadyProvider('es').future), isTrue);
      expect(requests, 1);
    });

    test('offline: English meanings, no error', () async {
      final c = container(
        file: _fileFor('es', _ubsFile),
        client: MockClient((_) async => throw http.ClientException('offline')),
      );
      expect(await c.read(strongsMeaningsReadyProvider('es').future), isFalse);
      final entry = await c.read(strongsEntryProvider(beginning).future);
      expect(entry!.senses.first.gloss, 'first: beginning');
    });

    test('a file that fails its checksum is not used', () async {
      final c = container(
        file: _fileFor('es', _ubsFile),
        client: MockClient((_) async => http.Response.bytes(_glossesFile, 200)),
      );
      expect(await c.read(strongsMeaningsReadyProvider('es').future), isFalse);
      final lexicon = await c.read(strongsLexiconProvider.future);
      expect(await lexicon.meaningsVersion('es'), isNull);
    });

    testWidgets('offline, then back online: tried again a minute later', (
      tester,
    ) async {
      final downloader = _ScriptedDownloader([
        http.ClientException('offline'),
        _ubsFile,
      ]);
      final c = ProviderContainer(
        overrides: [
          strongsLexiconProvider.overrideWith((ref) async => _memoryLexicon()),
          strongsLanguageProvider.overrideWithValue('es'),
          strongsMeaningsFileProvider.overrideWith(
            (ref, language) => _fileFor('es', _ubsFile),
          ),
          strongsMeaningsDownloaderProvider.overrideWithValue(downloader),
        ],
      );
      addTearDown(c.dispose);
      // Watched, as by an open sheet.
      final entry = c.listen(strongsEntryProvider(beginning), (_, _) {});
      Future<void> settle() async {
        for (var i = 0; i < 5; i++) {
          await tester.pump();
        }
      }

      await settle();
      expect(c.read(strongsMeaningsReadyProvider('es')).value, isFalse);
      expect(entry.read().value!.senses.first.gloss, 'first: beginning');

      await tester.pump(const Duration(seconds: 59));
      await settle();
      expect(downloader.calls, 1, reason: 'not before the minute is up');

      await tester.pump(const Duration(seconds: 1));
      await settle();
      expect(downloader.calls, 2);
      expect(c.read(strongsMeaningsReadyProvider('es')).value, isTrue);
      expect(entry.read().value!.senses.first.gloss, 'principio');
    });

    test('retries back off: a minute, doubling, at most an hour', () {
      final downloader = StrongsMeaningsDownloader();
      expect(
        [
          for (var i = 0; i < 8; i++)
            downloader.retryDelayAfterFailure('es').inMinutes,
        ],
        [1, 2, 4, 8, 16, 32, 60, 60],
      );
      // Each language counts on its own, and a download starts again.
      expect(downloader.retryDelayAfterFailure('fr').inMinutes, 1);
      downloader.downloaded('es');
      expect(downloader.retryDelayAfterFailure('es').inMinutes, 1);
    });

    test('a language without a file needs no download', () async {
      final c = container(
        file: null,
        client: MockClient((_) async => fail('no request expected')),
      );
      expect(await c.read(strongsMeaningsReadyProvider('es').future), isFalse);
    });
  });

  group('the published files', () {
    test('the manifest points at a fixed bible-data commit', () {
      expect(kStrongsMeaningsRepository, 'PopGTN/bible-data');
      expect(kStrongsMeaningsCommit, matches(RegExp(r'^[0-9a-f]{40}$')));
      expect(kStrongsMeaningsFiles.keys.toSet(), {'de', 'es', 'fr', 'zh'});
      for (final MapEntry(key: language, value: file)
          in kStrongsMeaningsFiles.entries) {
        expect(file.language, language);
        expect(
          file.url.toString(),
          'https://raw.githubusercontent.com/PopGTN/bible-data/'
          '$kStrongsMeaningsCommit/strongs/meanings_$language.json.gz',
        );
        expect(file.sha256, matches(RegExp(r'^[0-9a-f]{64}$')));
      }
      // English has none: STEPBible's meanings are English already.
      expect(strongsMeaningsFileFor('en'), isNull);
      expect(
        strongsMeaningsFileFor('de')!.kind,
        StrongsMeaningsKind.translatedGlosses,
      );
      for (final language in ['es', 'fr', 'zh']) {
        expect(strongsMeaningsFileFor(language)!.kind, StrongsMeaningsKind.ubs);
      }
    });

    test('the manifest matches the files in bible-data', () {
      final languages = {
        for (final f in _publishedFolder.listSync().whereType<File>())
          if (f.path.endsWith('.json.gz'))
            f.uri.pathSegments.last
                .replaceFirst('meanings_', '')
                .replaceFirst('.json.gz', ''),
      };
      expect(kStrongsMeaningsFiles.keys.toSet(), languages);
      for (final MapEntry(key: language, value: file)
          in kStrongsMeaningsFiles.entries) {
        final bytes = _publishedFile(language).readAsBytesSync();
        expect(file.size, bytes.length, reason: language);
        expect(file.sha256, sha256.convert(bytes).toString(), reason: language);
        expect(
          file.kind,
          StrongsMeaningsData.decode(bytes).kind,
          reason: language,
        );
      }
    }, skip: _noCheckout);

    test('UBS: real meanings, plain text, in each language', () {
      final expected = {'es': 'principio', 'fr': 'commencement', 'zh': '开始'};
      for (final MapEntry(key: language, value: word) in expected.entries) {
        final json = _published(language);
        expect(json['source'], 'ubs');
        final senses = json['senses'] as Map<String, dynamic>;
        expect(senses.length, greaterThan(13000), reason: language);
        final beginning = parseStrongsSenses(senses['H7225']);
        expect(beginning.map((s) => s.gloss), contains(word), reason: language);
        expect(beginning.first.meaning, isNotEmpty, reason: language);
        for (final MapEntry(:key, :value) in senses.entries) {
          expect(StrongsId.tryParse(key)?.key, key);
          expect(
            jsonEncode(value),
            isNot(matches(RegExp(r'[{}<]'))),
            reason: '$language $key: markup left',
          );
        }
      }
    }, skip: _noCheckout);

    test('German: every STEPBible gloss translated, colons kept', () {
      // The TSV the German file is built from (in this repository).
      final glosses = {
        for (final line in File(
          'tool/strongs/stepbible_glosses_de.tsv',
        ).readAsLinesSync())
          if (line.isNotEmpty && !line.startsWith('#'))
            line.split('\t')[0]: line.split('\t')[1],
      };
      final stepBible =
          jsonDecode(
                utf8.decode(
                  const GZipDecoder().decodeBytes(
                    File(kStepBibleLexiconAsset).readAsBytesSync(),
                  ),
                ),
              )
              as Map<String, dynamic>;
      final english = {
        for (final senses in stepBible.values)
          for (final sense in senses as List) (sense as List).first as String,
      };
      expect(glosses.keys.toSet(), english);
      expect(glosses['first: beginning'], 'erster: Anfang');
      expect(glosses['Hezekiah'], 'Hiskia');
      for (final MapEntry(:key, :value) in glosses.entries) {
        expect(
          value.contains(': '),
          key.contains(': '),
          reason: '"$key" → "$value"',
        );
      }
    });
  });
}
