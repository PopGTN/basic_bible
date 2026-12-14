import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart' show GZipDecoder;
import 'package:basic_bible/src/features/strongs/data/strongs_meanings.dart';
import 'package:basic_bible/src/features/strongs/data/strongs_store_executor.dart';
import 'package:basic_bible/src/features/strongs/models/strongs_models.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show compute, visibleForTesting;
import 'package:flutter/services.dart' show AssetBundle, rootBundle;

/// The bundled dictionary: Strong's Concise Dictionary (8,674 Hebrew and
/// 5,523 Greek entries) as gzipped JSON, built by
/// `tool/strongs/build_strongs_lexicon.py` from the public-domain
/// OpenScriptures e-texts. Bundled so lookups work offline and on the web.
const String kStrongsLexiconAsset = 'assets/strongs/strongs_lexicon.json.gz';

/// STEPBible's brief lexicons (CC BY 4.0, Tyndale House Cambridge): short
/// modern glosses for Hebrew and Greek, and Abbott-Smith's meanings for
/// Greek, keyed by Strong's number. Built by
/// `tool/strongs/build_stepbible_lexicon.py`.
const String kStepBibleLexiconAsset =
    'assets/strongs/stepbible_brief_lexicon.json.gz';

/// The dictionary: Strong's entries, each with STEPBible's senses for the
/// same number, read one entry at a time.
abstract class StrongsLexicon {
  const StrongsLexicon();

  /// The app's dictionary: the bundled files, copied into a SQLite database
  /// on first use ([StrongsDatabaseLexicon]).
  static Future<StrongsLexicon> loadBundled({AssetBundle? bundle}) =>
      StrongsDatabaseLexicon.open(bundle: bundle);

  /// The entry for [id], or null when the dictionary has none (Strong's
  /// Greek skips some numbers, e.g. G2717). With [language], its meanings
  /// are in that language when its meanings file has been imported
  /// ([importMeanings]); otherwise, and for numbers the file lacks, they
  /// are STEPBible's English ones.
  Future<StrongsEntry?> lookup(StrongsId id, {String? language});

  /// The version of [language]'s meanings held ([StrongsMeaningsFile.version]),
  /// or null when there are none.
  Future<String?> meaningsVersion(String language);

  /// Stores a downloaded meanings file for [language] as [version],
  /// replacing what it held for the language. Throws a [FormatException] for
  /// a file it cannot read, keeping what it had.
  Future<void> importMeanings(String language, String version, Uint8List gzip);

  Future<void> close() async {}
}

/// The bundled dictionary in a SQLite database (`strongs.sqlite`; IndexedDB
/// `basic_bible_strongs` on web), one row per number.
///
/// Decoded into Dart maps, the two files take about 18 MB of memory, which
/// stayed in use for the rest of the run after a single lookup. Here a
/// lookup reads one row, so the dictionary is not held in memory (about
/// 6 MB on disk instead). The files are imported on first use, off the UI
/// thread, and again only when the bundled files change.
class StrongsDatabaseLexicon extends StrongsLexicon {
  StrongsDatabaseLexicon._(this._db);

  final _StrongsDatabase _db;

  /// Opens the dictionary database ([executor], the app's file by default)
  /// and imports the bundled files from [bundle] unless the database already
  /// holds this version of them.
  static Future<StrongsDatabaseLexicon> open({
    AssetBundle? bundle,
    QueryExecutor? executor,
  }) async {
    final assets = bundle ?? rootBundle;
    final db = _StrongsDatabase(executor ?? openStrongsStoreExecutor());
    try {
      final strongs = await _assetBytes(assets, kStrongsLexiconAsset);
      final senses = await _assetBytes(assets, kStepBibleLexiconAsset);
      final version = strongsAssetsVersion(strongs, senses);
      if (await db.importedVersion() != version) {
        // Unzipping and parsing about 5 MB of JSON runs off the UI thread
        // (inline on the web, where there are no isolates).
        final rows = await compute(_decodeRows, (strongs, senses));
        await db.replaceEntries(rows, version);
      }
      return StrongsDatabaseLexicon._(db);
    } catch (_) {
      await db.close();
      rethrow;
    }
  }

  /// How many entries the database holds.
  Future<int> count() => _db.count();

  @override
  Future<StrongsEntry?> lookup(StrongsId id, {String? language}) async {
    final row = await _db.read(id.key);
    if (row == null) return null;
    final entry = _entryFromJson(
      id,
      jsonDecode(row.entry),
      row.senses == null ? null : jsonDecode(row.senses!),
    );
    if (entry == null || language == null) return entry;
    final ubs = await _db.readLocalSenses(language, id.key);
    if (ubs != null) {
      return localizeStrongsEntry(
        entry,
        ubsSenses: parseStrongsSenses(jsonDecode(ubs)),
      );
    }
    if (entry.senses.isEmpty) return entry;
    return localizeStrongsEntry(
      entry,
      glossTranslations: await _db.readGlossTranslations(language, {
        for (final sense in entry.senses) sense.gloss,
      }),
    );
  }

  @override
  Future<String?> meaningsVersion(String language) =>
      _db.meaningsVersion(language);

  @override
  Future<void> importMeanings(
    String language,
    String version,
    Uint8List gzip,
  ) async {
    // About 4 MB of JSON for a UBS language: decoded off the UI thread.
    final data = await compute(StrongsMeaningsData.decode, gzip);
    await _db.replaceMeanings(language, version, data);
  }

  @override
  Future<void> close() => _db.close();

  static Future<Uint8List> _assetBytes(AssetBundle bundle, String key) async {
    final data = await bundle.load(key);
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
}

/// Entries decoded from the JSON and all held in memory. The app uses
/// [StrongsDatabaseLexicon]; this is for tests and for checking the bundled
/// data.
class MemoryStrongsLexicon extends StrongsLexicon {
  MemoryStrongsLexicon(this._raw, {Map<String, dynamic> senses = const {}})
    : _senses = senses;

  /// Imported meanings files, by language: their version and contents.
  final Map<String, (String, StrongsMeaningsData)> _meanings = {};

  /// Decodes gzipped JSON on the calling thread: Strong's dictionary and,
  /// when given, STEPBible's senses.
  factory MemoryStrongsLexicon.fromGzipBytes(
    List<int> compressed, {
    List<int>? senses,
  }) => MemoryStrongsLexicon(
    _decode(compressed),
    senses: senses == null ? const {} : _decode(senses),
  );

  final Map<String, dynamic> _raw;
  final Map<String, dynamic> _senses;

  int get length => _raw.length;

  @override
  Future<StrongsEntry?> lookup(StrongsId id, {String? language}) async {
    final entry = _entryFromJson(id, _raw[id.key], _senses[id.key]);
    final meanings = language == null ? null : _meanings[language]?.$2;
    if (entry == null || meanings == null) return entry;
    final ubs = meanings.ubsSenses[id.key];
    return localizeStrongsEntry(
      entry,
      ubsSenses: ubs == null ? null : parseStrongsSenses(jsonDecode(ubs)),
      glossTranslations: meanings.glosses,
    );
  }

  @override
  Future<String?> meaningsVersion(String language) async =>
      _meanings[language]?.$1;

  @override
  Future<void> importMeanings(
    String language,
    String version,
    Uint8List gzip,
  ) async {
    _meanings[language] = (version, StrongsMeaningsData.decode(gzip));
  }
}

/// Identifies the bundled files' contents without hashing them: a gzip file
/// ends with the CRC-32 and length of what it holds. The leading number is
/// the table layout, bumped if it changes.
@visibleForTesting
String strongsAssetsVersion(Uint8List strongs, Uint8List senses) =>
    '1:${_gzipFingerprint(strongs)}:${_gzipFingerprint(senses)}';

String _gzipFingerprint(Uint8List gzip) {
  if (gzip.length < 8) return '${gzip.length}';
  final trailer = ByteData.sublistView(gzip, gzip.length - 8);
  final crc = trailer.getUint32(0, Endian.little);
  final size = trailer.getUint32(4, Endian.little);
  return '${gzip.length}-${crc.toRadixString(16)}-$size';
}

StrongsEntry? _entryFromJson(StrongsId id, Object? entry, Object? senses) {
  if (entry is! Map<String, dynamic>) return null;
  return StrongsEntry.fromJson(
    id,
    entry,
    senses: senses is List
        ? [...senses.map(StrongsSense.fromJson).whereType<StrongsSense>()]
        : const [],
  );
}

Map<String, dynamic> _decode(List<int> compressed) {
  final bytes = const GZipDecoder().decodeBytes(compressed);
  return jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
}

/// One database row per Strong's entry: its number, its JSON and its senses'
/// JSON. Senses without an entry are left out, as lookups never reach them.
List<_EntryRow> _decodeRows((Uint8List, Uint8List) compressed) {
  final strongs = _decode(compressed.$1);
  final senses = _decode(compressed.$2);
  return [
    for (final MapEntry(:key, :value) in strongs.entries)
      if (value is Map<String, dynamic>)
        (
          id: key,
          entry: jsonEncode(value),
          senses: senses[key] == null ? null : jsonEncode(senses[key]),
        ),
  ];
}

typedef _EntryRow = ({String id, String entry, String? senses});

/// Plain SQL on a `GeneratedDatabase` with no generated tables, like the
/// hymnal store, so it needs no build_runner step.
class _StrongsDatabase extends GeneratedDatabase {
  _StrongsDatabase(super.executor);

  @override
  Iterable<TableInfo> get allTables => const [];

  /// 2: the downloaded meanings (`strongs_local_senses`,
  /// `strongs_gloss_translations`).
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await customStatement(
        'CREATE TABLE IF NOT EXISTS strongs_entries ('
        'id TEXT NOT NULL PRIMARY KEY, '
        'entry TEXT NOT NULL, '
        'senses TEXT)',
      );
      await customStatement(
        'CREATE TABLE IF NOT EXISTS strongs_meta ('
        'key TEXT NOT NULL PRIMARY KEY, '
        'value TEXT NOT NULL)',
      );
      await _createMeaningsTables();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) await _createMeaningsTables();
    },
  );

  /// A language's meanings: the UBS dictionaries' senses by Strong's number,
  /// or translations of STEPBible's glosses.
  Future<void> _createMeaningsTables() async {
    await customStatement(
      'CREATE TABLE IF NOT EXISTS strongs_local_senses ('
      'lang TEXT NOT NULL, '
      'id TEXT NOT NULL, '
      'senses TEXT NOT NULL, '
      'PRIMARY KEY (lang, id))',
    );
    await customStatement(
      'CREATE TABLE IF NOT EXISTS strongs_gloss_translations ('
      'lang TEXT NOT NULL, '
      'gloss TEXT NOT NULL, '
      'translation TEXT NOT NULL, '
      'PRIMARY KEY (lang, gloss))',
    );
  }

  static const _versionKey = 'assets_version';

  /// Rows per INSERT: three values each, under SQLite's oldest limit of 999
  /// bound variables per statement.
  static const _rowsPerInsert = 300;

  Future<String?> importedVersion() async {
    final row = await customSelect(
      'SELECT value FROM strongs_meta WHERE key = ?',
      variables: [Variable.withString(_versionKey)],
    ).getSingleOrNull();
    return row?.read<String>('value');
  }

  Future<int> count() async {
    final row = await customSelect(
      'SELECT COUNT(*) AS n FROM strongs_entries',
    ).getSingle();
    return row.read<int>('n');
  }

  Future<({String entry, String? senses})?> read(String id) async {
    final row = await customSelect(
      'SELECT entry, senses FROM strongs_entries WHERE id = ?',
      variables: [Variable.withString(id)],
    ).getSingleOrNull();
    if (row == null) return null;
    return (
      entry: row.read<String>('entry'),
      senses: row.readNullable<String>('senses'),
    );
  }

  static String _meaningsKey(String language) => 'meanings:$language';

  Future<String?> meaningsVersion(String language) async {
    final row = await customSelect(
      'SELECT value FROM strongs_meta WHERE key = ?',
      variables: [Variable.withString(_meaningsKey(language))],
    ).getSingleOrNull();
    return row?.read<String>('value');
  }

  Future<String?> readLocalSenses(String language, String id) async {
    final row = await customSelect(
      'SELECT senses FROM strongs_local_senses WHERE lang = ? AND id = ?',
      variables: [Variable.withString(language), Variable.withString(id)],
    ).getSingleOrNull();
    return row?.read<String>('senses');
  }

  /// The translations [language] has for [glosses].
  Future<Map<String, String>> readGlossTranslations(
    String language,
    Set<String> glosses,
  ) async {
    final rows = await customSelect(
      'SELECT gloss, translation FROM strongs_gloss_translations '
      'WHERE lang = ? AND gloss IN '
      '(${List.filled(glosses.length, '?').join(', ')})',
      variables: [
        Variable.withString(language),
        for (final gloss in glosses) Variable.withString(gloss),
      ],
    ).get();
    return {
      for (final row in rows)
        row.read<String>('gloss'): row.read<String>('translation'),
    };
  }

  /// Replaces [language]'s meanings with [data] and records [version], in
  /// one transaction, like [replaceEntries].
  Future<void> replaceMeanings(
    String language,
    String version,
    StrongsMeaningsData data,
  ) {
    return transaction(() async {
      await customStatement('DELETE FROM strongs_local_senses WHERE lang = ?', [
        language,
      ]);
      await customStatement(
        'DELETE FROM strongs_gloss_translations WHERE lang = ?',
        [language],
      );
      await _insertRows('strongs_local_senses (lang, id, senses)', [
        for (final MapEntry(:key, :value) in data.ubsSenses.entries)
          [language, key, value],
      ]);
      await _insertRows(
        'strongs_gloss_translations (lang, gloss, translation)',
        [
          for (final MapEntry(:key, :value) in data.glosses.entries)
            [language, key, value],
        ],
      );
      await customStatement(
        'INSERT OR REPLACE INTO strongs_meta (key, value) VALUES (?, ?)',
        [_meaningsKey(language), version],
      );
    });
  }

  /// Inserts three-value [rows] into [table], [_rowsPerInsert] at a time.
  Future<void> _insertRows(String table, List<List<String>> rows) async {
    for (var start = 0; start < rows.length; start += _rowsPerInsert) {
      final chunk = rows.sublist(
        start,
        (start + _rowsPerInsert).clamp(0, rows.length),
      );
      await customStatement(
        'INSERT INTO $table VALUES '
        '${List.filled(chunk.length, '(?, ?, ?)').join(', ')}',
        [for (final row in chunk) ...row],
      );
    }
  }

  /// Replaces every entry and records [version], in one transaction: an
  /// import cut short leaves the old version (or none), so it runs again.
  Future<void> replaceEntries(List<_EntryRow> rows, String version) {
    return transaction(() async {
      await customStatement('DELETE FROM strongs_entries');
      for (var start = 0; start < rows.length; start += _rowsPerInsert) {
        final chunk = rows.sublist(
          start,
          (start + _rowsPerInsert).clamp(0, rows.length),
        );
        await customStatement(
          'INSERT INTO strongs_entries (id, entry, senses) VALUES '
          '${List.filled(chunk.length, '(?, ?, ?)').join(', ')}',
          [
            for (final row in chunk) ...[row.id, row.entry, row.senses],
          ],
        );
      }
      await customStatement(
        'INSERT OR REPLACE INTO strongs_meta (key, value) VALUES (?, ?)',
        [_versionKey, version],
      );
    });
  }
}
