import 'dart:convert';

import 'package:basic_bible/src/features/sync/data/lww_document_sync.dart';
import 'package:basic_bible/src/features/sync/models/lww.dart';
import 'package:basic_bible/src/services/trusted_clock.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// An LWW document kept on the device in one SharedPreferences entry, one
/// JSON string per record (tombstones included), parsed once and then held
/// in memory. One instance is shared (a provider) by the screens and the
/// Drive sync.
///
/// For keyed lists that sync with [LwwDocumentSync]; the memory game's
/// three documents use it. Records are kept in key order, the canonical
/// order of the synced file.
class PrefsLwwStore<T extends LwwRecord> implements LwwStore<T> {
  PrefsLwwStore(
    this._prefs, {
    required this.prefsKey,
    required T? Function(Object? json) fromJson,
    int Function()? clock,
  }) : _fromJson = fromJson,
       _clock = clock ?? (() => TrustedClock.instance.nowMillis());

  final String prefsKey;
  final SharedPreferences _prefs;
  final T? Function(Object? json) _fromJson;
  final int Function() _clock;
  List<T>? _cache;

  /// Where the records are kept, for subclasses that keep a little more.
  SharedPreferences get preferences => _prefs;

  /// The time to stamp a change with ([TrustedClock] unless a test
  /// injected a clock).
  int now() => _clock();

  @override
  List<T> readAll() => _cache ??= List.unmodifiable(_load());

  /// The record with [key], tombstones included.
  T? byKey(String key) {
    for (final record in readAll()) {
      if (record.key == key) return record;
    }
    return null;
  }

  /// Adds or replaces [records] (by key).
  Future<void> putAll(Iterable<T> records) {
    final replaced = {for (final record in records) record.key: record};
    if (replaced.isEmpty) return Future.value();
    return writeAll([
      for (final record in readAll())
        if (!replaced.containsKey(record.key)) record,
      ...replaced.values,
    ]);
  }

  Future<void> put(T record) => putAll([record]);

  /// Replaces everything. Drops expired tombstones. The new content is
  /// readable at once ([readAll]), before it has been saved.
  Future<void> writeAll(Iterable<T> records) {
    final kept = purgeLwwTombstones(records, now: _clock());
    _cache = List.unmodifiable(kept);
    return _prefs.setStringList(prefsKey, [
      for (final record in kept) jsonEncode(record.toJson()),
    ]);
  }

  @override
  Future<bool> mergeIn(List<T> remote) async {
    final current = readAll();
    final merged = mergeLww(current, remote, now: _clock());
    if (encodeLwwDoc(0, merged) == encodeLwwDoc(0, current)) return false;
    await writeAll(merged);
    return true;
  }

  /// Forgets every record on this device, without tombstones: if the type
  /// still syncs, the next sync brings the account's copy back.
  Future<void> clear() async {
    _cache = const [];
    await _prefs.remove(prefsKey);
  }

  List<T> _load() {
    final records = <T>[];
    final List<String>? raw;
    try {
      raw = _prefs.getStringList(prefsKey);
    } on Object {
      return records; // not a string list: start over
    }
    for (final entry in raw ?? const <String>[]) {
      try {
        if (_fromJson(jsonDecode(entry)) case final record?) {
          records.add(record);
        }
      } on FormatException {
        // One damaged record never costs the rest.
      }
    }
    return purgeLwwTombstones(records, now: _clock());
  }
}
