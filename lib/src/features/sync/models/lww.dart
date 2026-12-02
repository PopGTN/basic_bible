import 'dart:convert';

// "Last writer wins" documents: the data model, merge rules and wire format
// shared by every keyed-list sync (prayer list, hymn favourites, hymn book
// list). Pure: no I/O. The Drive side is `sync/data/lww_document_sync.dart`.

/// One entry of a "last writer wins" document: the newest change to each
/// [key] wins, and a removal is just a change ([removed] == true) kept for a
/// while as a tombstone so it reaches the user's other devices.
abstract interface class LwwRecord {
  String get key;

  /// Milliseconds since epoch of the last change.
  int get updatedAt;
  bool get removed;

  /// Fixed key order, so equal records always encode to the same text (the
  /// sync compares documents by digest).
  Map<String, Object?> toJson();
}

/// How long a removal is kept. By then every device that syncs at least
/// occasionally has seen it.
const Duration lwwTombstoneRetention = Duration(days: 60);

/// Merges two copies of a document. Pure and deterministic:
///
/// - only on one side → kept;
/// - on both → the newer `updatedAt` wins;
/// - same time, different content → a removal wins (it never resurrects
///   something the user removed), otherwise the canonical JSON decides, so
///   every device converges instead of ping-ponging.
///
/// The result is sorted by key and has expired tombstones dropped, so both
/// sides end up with identical documents.
List<T> mergeLww<T extends LwwRecord>(
  Iterable<T> a,
  Iterable<T> b, {
  required int now,
  Duration keepRemovedFor = lwwTombstoneRetention,
}) {
  final byKey = <String, T>{for (final record in a) record.key: record};
  for (final record in b) {
    final existing = byKey[record.key];
    byKey[record.key] = existing == null ? record : _winner(existing, record);
  }
  return purgeLwwTombstones(byKey.values, now: now, keepFor: keepRemovedFor);
}

/// Drops tombstones older than [keepFor] and sorts by key.
List<T> purgeLwwTombstones<T extends LwwRecord>(
  Iterable<T> records, {
  required int now,
  Duration keepFor = lwwTombstoneRetention,
}) {
  final cutoff = now - keepFor.inMilliseconds;
  return [
    for (final record in records)
      if (!(record.removed && record.updatedAt < cutoff)) record,
  ]..sort((x, y) => x.key.compareTo(y.key));
}

T _winner<T extends LwwRecord>(T a, T b) {
  if (a.updatedAt != b.updatedAt) return a.updatedAt > b.updatedAt ? a : b;
  if (a.removed != b.removed) return a.removed ? a : b;
  return jsonEncode(a.toJson()).compareTo(jsonEncode(b.toJson())) >= 0 ? a : b;
}

String encodeLwwDoc(int schema, Iterable<LwwRecord> records) => jsonEncode({
  'schema': schema,
  'items': [for (final record in records) record.toJson()],
});

/// The outcome of reading an LWW document.
sealed class LwwDoc<T> {
  const LwwDoc();
}

/// A readable document. Unusable entries have been skipped.
class LwwDocItems<T> extends LwwDoc<T> {
  const LwwDocItems(this.items);
  final List<T> items;
}

/// Written by a newer app version in a format this one cannot read.
class LwwDocTooNew<T> extends LwwDoc<T> {
  const LwwDocTooNew();
}

/// Not such a document at all (damaged or truncated).
class LwwDocCorrupt<T> extends LwwDoc<T> {
  const LwwDocCorrupt();
}

LwwDoc<T> decodeLwwDoc<T>(
  String raw, {
  required int schema,
  required T? Function(Object? json) fromJson,
}) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return LwwDocCorrupt<T>();
    final version = decoded['schema'];
    if (version is int && version > schema) return LwwDocTooNew<T>();
    final items = decoded['items'];
    if (items is! List) return LwwDocCorrupt<T>();
    return LwwDocItems<T>([
      for (final entry in items)
        if (fromJson(entry) case final item?) item,
    ]);
  } on FormatException {
    return LwwDocCorrupt<T>();
  }
}
