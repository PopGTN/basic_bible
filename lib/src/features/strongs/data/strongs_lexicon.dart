import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart' show GZipDecoder;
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
  /// Greek skips some numbers, e.g. G2717).
  Future<StrongsEntry?> lookup(StrongsId id);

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
  Future<StrongsEntry?> lookup(StrongsId id) async {
    final row = await _db.read(id.key);
    if (row == null) return null;
    return _entryFromJson(
      id,
      jsonDecode(row.entry),
      row.senses == null ? null : jsonDecode(row.senses!),
    );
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
  Future<StrongsEntry?> lookup(StrongsId id) async =>
      _entryFromJson(id, _raw[id.key], _senses[id.key]);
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

  @override
  int get schemaVersion => 1;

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
    },
  );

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
